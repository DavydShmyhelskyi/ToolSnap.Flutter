import 'package:flutter/foundation.dart';

import '../../data/models/detection_models.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/work_time_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/result.dart';

/// Стан екрана «Робочий час»: відкрита зміна, мої зміни й позначки.
class WorkTimeViewModel extends ChangeNotifier {
  WorkTimeViewModel({
    required this._workTime,
    required this._locations,
    required this._geolocation,
  });

  final WorkTimeRepository _workTime;
  final LocationRepository _locations;
  final GeolocationService _geolocation;

  bool loading = true;
  bool busy = false;
  String? error;
  List<WorkShift> shifts = const [];
  List<Location> locations = const [];
  String? selectedLocationId;

  WorkShift? get open => shifts.where((s) => s.isOpen).firstOrNull;

  Map<String, String> get locationNames => {
    for (final location in locations) location.id: location.name,
  };

  String locationName(String id) =>
      locations.where((l) => l.id == id).firstOrNull?.name ?? '—';

  Future<void> load() async {
    final shiftsResult = await _workTime.shifts();
    final locationsResult = await _locations.all();
    loading = false;
    switch ((shiftsResult, locationsResult)) {
      case (Ok(value: final s), Ok(value: final l)):
        shifts = s;
        locations = l.where((x) => x.isActive).toList();
        error = null;
        selectedLocationId ??= _lastLocation() ?? locations.firstOrNull?.id;
      case (Err(message: final m), _) || (_, Err(message: final m)):
        error = m;
    }
    notifyListeners();
  }

  // Зручно почати там, де працював минулого разу.
  String? _lastLocation() {
    final last = shifts.firstOrNull?.locationId;
    return locations.any((l) => l.id == last) ? last : null;
  }

  void selectLocation(String? id) {
    selectedLocationId = id;
    notifyListeners();
  }

  /// Хвилин за поточний місяць (місцевий час).
  Duration monthTotal(DateTime now) {
    final local = now.toLocal();
    final from = DateTime(local.year, local.month);
    return shifts
        .where((s) => !s.startedAt.toLocal().isBefore(from))
        .fold(Duration.zero, (sum, s) => sum + s.worked(now));
  }

  /// Позначка з координатами в мить натискання. Без дозволу — без координат.
  Future<String?> _mark(
    Future<Result<void>> Function(double? lat, double? lng, DateTime at)
    action, {
    bool withLocation = false,
  }) async {
    // Координати шукаються до пів хвилини, а рахується мить натискання.
    final at = DateTime.now().toUtc();
    busy = true;
    notifyListeners();
    double? lat;
    double? lng;
    if (withLocation) {
      final reading = await _geolocation.current();
      lat = reading.latitude;
      lng = reading.longitude;
    }
    final result = await action(lat, lng, at);
    busy = false;
    await load();
    return result is Err<void> ? result.message : null;
  }

  Future<String?> start() async {
    final id = selectedLocationId;
    if (id == null) return null;
    return _mark(
      (lat, lng, at) => _workTime.start(
        at: at,
        locationId: id,
        locationName: locationName(id),
        latitude: lat,
        longitude: lng,
      ),
      withLocation: true,
    );
  }

  Future<String?> end() => _mark(
    (lat, lng, at) => _workTime.end(latitude: lat, longitude: lng, at: at),
    withLocation: true,
  );

  Future<String?> toggleBreak() => _mark(
    (_, _, _) =>
        open?.onBreak ?? false ? _workTime.endBreak() : _workTime.startBreak(),
  );
}
