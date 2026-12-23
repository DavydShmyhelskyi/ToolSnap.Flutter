import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/evidence.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/models/vehicle_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/result.dart';
import '../../utils/sorting.dart';
import '../../utils/geo.dart';

/// Транспорт на руках разом з усім, що потрібно для показу.
class MyVehicleItem {
  MyVehicleItem({
    required this.assignment,
    required this.vehicle,
    required this.title,
    required this.category,
    this.counter = true,
  });

  /// Є пробіг чи мотогодини.
  final bool counter;

  final VehicleAssignment assignment;
  final Vehicle vehicle;

  /// «Caterpillar 320d».
  final String title;
  final String category;

  Uint8List? photo;

  String get plate => vehicle.plateNumber ?? S.noPlate;
}

/// Передача транспорту з підписами.
class VehicleTransferItem {
  const VehicleTransferItem({
    required this.transfer,
    required this.vehicleLabel,
    required this.otherUserName,
    this.counter = true,
  });

  final bool counter;

  final VehicleTransfer transfer;
  final String vehicleLabel;
  final String otherUserName;
}

/// Заправка з підписом транспорту.
class FuelLogItem {
  const FuelLogItem({required this.log, required this.vehicleLabel});

  final FuelLog log;
  final String vehicleLabel;
}

/// Локації на вибір: від найближчої, якщо місце користувача відоме.
class LocationChoice {
  const LocationChoice({required this.locations, this.nearest});

  final List<Location> locations;

  /// Найближча локація — її пропонуємо за замовчуванням.
  final Location? nearest;
}

/// Активні локації, впорядковані за відстанню від користувача.
/// Без геолокації — за назвою, і тоді вибір лишається за користувачем.
Future<Result<LocationChoice>> loadLocationChoice(
  LocationRepository locations,
  GeolocationService geolocation,
) async {
  final (result, reading) = await (locations.all(), geolocation.current()).wait;
  switch (result) {
    case Err(:final message):
      return Err(message);
    case Ok(:final value):
      final active = [
        for (final l in value)
          if (l.isActive) l,
      ];
      final latitude = reading.latitude;
      final longitude = reading.longitude;
      if (latitude == null || longitude == null) {
        active.sort((a, b) => compareNames(a.name, b.name));
        return Ok(LocationChoice(locations: active));
      }
      double distance(Location l) => distanceMeters(
        (latitude: latitude, longitude: longitude),
        (latitude: l.latitude, longitude: l.longitude),
      );
      active.sort((a, b) => distance(a).compareTo(distance(b)));
      return Ok(LocationChoice(locations: active, nearest: active.firstOrNull));
  }
}

class VehiclesViewModel extends ChangeNotifier {
  VehiclesViewModel({
    required this._auth,
    required this._vehicles,
    required this._users,
    required this._locations,
    required this._geolocation,
  });

  final AuthRepository _auth;
  final VehicleRepository _vehicles;
  final UserRepository _users;
  final LocationRepository _locations;
  final GeolocationService _geolocation;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<MyVehicleItem> mine = const [];

  /// Запити, що чекають на відповідь користувача.
  List<VehicleTransferItem> incoming = const [];

  /// Запити, які користувач надіслав сам.
  List<VehicleTransferItem> outgoing = const [];

  List<FuelLogItem> fuelLogs = const [];

  /// Колеги, яким можна передати транспорт.
  List<AppUser> recipients = const [];

  /// Чи виконується зараз дія (кнопки вимкнені).
  bool busy = false;

  bool _disposed = false;

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (catalogResult, assignments, transfers, logs, users) = await (
      _vehicles.catalog(),
      _vehicles.assignments(userId),
      _vehicles.transfers(),
      _vehicles.fuelLogs(),
      _users.all(),
    ).wait;

    switch ((catalogResult, assignments)) {
      case (Ok(value: final catalog), Ok(value: final assignments)):
        final active = [
          for (final a in assignments)
            if (a.isActive) a,
        ];
        final transferList = switch (transfers) {
          Ok(:final value) => value,
          Err() => const <VehicleTransfer>[],
        };
        final logList = switch (logs) {
          Ok(:final value) => value,
          Err() => const <FuelLog>[],
        };

        // Кожен транспорт запитуємо один раз, навіть якщо він і на руках,
        // і в передачі, і в заправках.
        final ids = {
          for (final a in active) a.vehicleId,
          for (final t in transferList) ?t.vehicleId,
          for (final l in logList) l.vehicleId,
        };
        final loaded = await Future.wait(ids.map(_vehicles.byId));
        final byId = <String, Vehicle>{
          for (final result in loaded)
            if (result case Ok(:final value)) value.id: value,
        };

        String label(String? vehicleId) {
          final vehicle = byId[vehicleId];
          if (vehicle == null) return S.unknownVehicle;
          final plate = vehicle.plateNumber;
          final title = catalog.title(vehicle.modelId);
          return plate == null ? title : '$title · $plate';
        }

        final names = <String, String>{
          if (users case Ok(:final value))
            for (final u in value) u.id: u.fullName,
        };
        recipients = switch (users) {
          Ok(:final value) => [
            for (final u in value)
              if (u.isActive && u.id != userId) u,
          ]..sort((a, b) => compareNames(a.fullName, b.fullName)),
          Err() => const [],
        };

        mine = [
          for (final a in active)
            if (byId[a.vehicleId] case final vehicle?)
              MyVehicleItem(
                assignment: a,
                vehicle: vehicle,
                title: catalog.title(vehicle.modelId),
                category: catalog.category(vehicle.modelId),
                counter: catalog.hasCounter(vehicle.modelId),
              ),
        ];
        VehicleTransferItem transferItem(VehicleTransfer t, String other) =>
            VehicleTransferItem(
              transfer: t,
              vehicleLabel: label(t.vehicleId),
              otherUserName: names[other] ?? S.unknownUser,
              counter: switch (byId[t.vehicleId]) {
                final vehicle? => catalog.hasCounter(vehicle.modelId),
                null => true,
              },
            );
        incoming = [
          for (final t in transferList)
            if (t.toUserId == userId && t.status == TransferStatus.pending)
              transferItem(t, t.fromUserId),
        ];
        outgoing =
            [
              for (final t in transferList)
                if (t.fromUserId == userId) transferItem(t, t.toUserId),
            ]..sort(
              (a, b) =>
                  b.transfer.initiatedAt.compareTo(a.transfer.initiatedAt),
            );
        fuelLogs = [
          for (final log in logList)
            FuelLogItem(log: log, vehicleLabel: label(log.vehicleId)),
        ];
        _error = null;
      case (Err(:final message), _) || (_, Err(:final message)):
        _error = message;
    }
    _loading = false;
    _notify();

    // Фото довантажуємо після показу списку.
    await Future.wait([
      for (final item in mine)
        _vehicles.firstPhotoId(item.vehicle.id).then(_vehicles.photo).then((
          photo,
        ) {
          if (photo == null) return;
          item.photo = photo;
          _notify();
        }),
    ]);
  }

  /// Локації для повернення — від найближчої.
  Future<Result<LocationChoice>> locationChoice() =>
      loadLocationChoice(_locations, _geolocation);

  /// Кожна дія повертає текст для повідомлення користувачу.
  Future<String> returnVehicle(
    MyVehicleItem item,
    Location location, [
    Evidence? evidence,
  ]) => _act(
    (_) => _vehicles.returnVehicle(
      assignmentId: item.assignment.id,
      locationId: location.id,
      evidence: evidence,
    ),
    S.vehicleReturned,
  );

  Future<String> transfer(MyVehicleItem item, AppUser recipient) => _act(
    (userId) => _vehicles.initiateTransfer(
      vehicleId: item.vehicle.id,
      fromUserId: userId,
      toUserId: recipient.id,
    ),
    S.transferSent(recipient.fullName),
  );

  Future<String> accept(VehicleTransferItem item, [Evidence? evidence]) => _act(
    (userId) => _vehicles.acceptTransfer(
      item.transfer.id,
      userId,
      evidence: evidence,
    ),
    S.vehicleTransferAccepted,
  );

  Future<String> reject(VehicleTransferItem item) => _act(
    (userId) => _vehicles.rejectTransfer(item.transfer.id, userId),
    S.transferRejected,
  );

  Future<String> cancel(VehicleTransferItem item) => _act(
    (userId) => _vehicles.cancelTransfer(item.transfer.id, userId),
    S.transferCancelled,
  );

  Future<String> _act(
    Future<Result<void>> Function(String userId) action,
    String success,
  ) async {
    final userId = _auth.user?.id;
    if (userId == null) return S.requestFailed;

    busy = true;
    _notify();
    final result = await action(userId);
    busy = false;
    await load();
    return switch (result) {
      Ok() => success,
      Err(:final message) => message,
    };
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
