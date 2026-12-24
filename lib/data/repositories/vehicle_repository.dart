import 'dart:typed_data';

import '../../config/strings.dart';
import '../models/evidence.dart';
import '../../utils/json.dart';
import '../../utils/names.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/tool_models.dart';
import '../models/vehicle_models.dart';
import '../services/api_client.dart';
import '../sync/labels.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Довідники транспорту для підписів: моделі, бренди, категорії.
class VehicleCatalog {
  VehicleCatalog({
    required List<VehicleModel> models,
    required List<TitledItem> brands,
    required List<TitledItem> categories,
    this._withoutCounter = const {},
  }) : _models = {for (final m in models) m.id: m},
       _brands = {for (final b in brands) b.id: prettyModel(b.title)},
       _categories = {
         for (final c in categories)
           c.id: prettyTitle(S.dictName(c.id, c.title)),
       };

  final Map<String, VehicleModel> _models;
  final Map<String, String> _brands;
  final Map<String, String> _categories;
  final Set<String> _withoutCounter;

  /// Чи є в техніки пробіг або мотогодини (у причепа немає).
  bool hasCounter(String modelId) =>
      !_withoutCounter.contains(_models[modelId]?.categoryId);

  /// «Caterpillar 320d»; для службової моделі — назва категорії.
  String title(String modelId) {
    final model = _models[modelId];
    if (model == null) return S.unknownVehicle;
    if (model.isGeneric) return category(modelId);
    final brand = _brands[model.brandId];
    final hasBrand =
        brand == null ||
        model.title.toLowerCase().startsWith(brand.toLowerCase());
    return hasBrand ? model.title : '$brand ${model.title}';
  }

  /// Категорія: «Екскаватор», «Причіп»...
  String category(String modelId) {
    final title = _categories[_models[modelId]?.categoryId];
    return title ?? S.unknownVehicle;
  }
}

/// Модуль транспорту: пошук, призначення, передачі, заправки.
/// Окремий від інструментів — спільні лише користувачі й локації.
class VehicleRepository {
  VehicleRepository({
    required this._api,
    required this._store,
    required this._sync,
  });

  final ApiClient _api;
  final LocalStore _store;
  final SyncService _sync;

  Future<Result<VehicleCatalog>> catalog() => _store.read(
    () => VehicleCatalog(
      models: parseList(
        _store.section(Sections.vehicleModels),
        VehicleModel.fromJson,
      ),
      brands: parseList(
        _store.section(Sections.vehicleBrands),
        TitledItem.fromJson,
      ),
      categories: parseList(
        _store.section(Sections.vehicleCategories),
        TitledItem.fromJson,
      ),
      withoutCounter: {
        for (final c in _store.section(Sections.vehicleCategories))
          if (c['usageUnit'] == 'None') c['id']! as String,
      },
    ),
  );

  static String _plain(Object? value) =>
      (value as String? ?? '').replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  /// Пошук за фрагментом номерного знака або VIN — без мережі.
  Future<Result<List<VehicleCard>>> search(String plate) {
    final needle = _plain(plate);
    return _store.read(
      () => [
        for (final v in _store.section(Sections.vehicles))
          if (_plain(v['plateNumber']).contains(needle) ||
              _plain(v['vin']).contains(needle))
            VehicleCard.fromJson(v),
      ],
    );
  }

  Future<Result<Vehicle>> byId(String id) async {
    final result = await _store.read(() => _store.find(Sections.vehicles, id));
    return switch (result) {
      Ok(value: final record?) => Ok(Vehicle.fromJson(record)),
      Ok() => Err(S.unknownVehicle),
      Err(:final message) => Err(message),
    };
  }

  /// Байти фото або `null`. Завантажене лишається на телефоні.
  Future<Uint8List?> photo(String? photoId) async {
    if (photoId == null || _store.demo) return null;
    final key = 'vehicle:$photoId';
    final (known, bytes) = _store.database.photo(key);
    if (known) return bytes;
    try {
      final loaded = await _api.getBytes('vehicle-photos/$photoId/file');
      _store.database.cachePhoto(key, loaded);
      return loaded;
    } on ApiException catch (e) {
      if (e.statusCode == 404) _store.database.cachePhoto(key, null);
      return null;
    } on Exception {
      return null;
    }
  }

  /// Ідентифікатор першого фото транспорту (для «Мого транспорту»).
  Future<String?> firstPhotoId(String vehicleId) async =>
      _store.find(Sections.vehicles, vehicleId)?['photoId'] as String?;

  // ------------------------------------------------------- призначення

  /// Уся історія «взяв / повернув» користувача.
  Future<Result<List<VehicleAssignment>>> assignments(String userId) =>
      _store.read(() {
        final now = DateTime.now().toUtc();
        return [
          for (final r in _store.section(Sections.vehicleAssignments))
            if (r['userId'] == userId)
              // Як і для інструментів: термін минає й без змін на сервері.
              VehicleAssignment.fromJson({
                ...r,
                'isOverdue':
                    r['returnedAt'] == null &&
                    (parseUtcOrNull(r['dueAt'])?.isBefore(now) ?? false),
              }),
        ];
      });

  Future<Result<void>> take({
    required String vehicleId,
    required String userId,
    required String locationId,
    DateTime? dueAt,
    Evidence? evidence,
  }) => _sync.submit(
    () => _store.add(
      ActionType.vehicleTake,
      {
        'vehicleId': vehicleId,
        'locationId': locationId,
        'dueAt': dueAt?.toUtc().toIso8601String(),
        ...?evidence?.toData(),
      },
      label: _store.vehicleLabel(S.vehicleTake, vehicleId),
      files: evidenceFiles(evidence),
    ),
    saved: evidence?.saved,
    refused: evidence?.refused,
  );

  Future<Result<void>> returnVehicle({
    required String assignmentId,
    required String locationId,
    Evidence? evidence,
  }) async {
    final vehicleId = _store.find(
      Sections.vehicleAssignments,
      assignmentId,
    )?['vehicleId'];
    if (vehicleId == null) return Err(S.vehicleReturnFailed);
    return _sync.submit(
      () => _store.add(
        ActionType.vehicleReturn,
        {
          'vehicleId': vehicleId,
          'locationId': locationId,
          ...?evidence?.toData(),
        },
        label: _store.vehicleLabel(S.vehicleReturn, vehicleId),
        files: evidenceFiles(evidence),
      ),
      saved: evidence?.saved,
      refused: evidence?.refused,
    );
  }

  // ------------------------------------------------------------ передачі

  /// Передачі, де користувач — відправник або отримувач.
  Future<Result<List<VehicleTransfer>>> transfers() => _store.read(
    () => parseList(
      _store.section(Sections.vehicleTransfers),
      VehicleTransfer.fromJson,
    ),
  );

  Future<Result<void>> initiateTransfer({
    required String vehicleId,
    required String fromUserId,
    required String toUserId,
  }) => _sync.submit(
    () => _store.add(ActionType.vehicleTransfer, {
      'vehicleId': vehicleId,
      'toUserId': toUserId,
    }, label: _store.vehicleLabel(S.actionTransfer, vehicleId)),
  );

  Future<Result<void>> acceptTransfer(
    String id,
    String userId, {
    Evidence? evidence,
  }) => _respond(ActionType.vehicleTransferAccept, S.accept, id, evidence);

  Future<Result<void>> rejectTransfer(String id, String userId) =>
      _respond(ActionType.vehicleTransferReject, S.reject, id);

  Future<Result<void>> cancelTransfer(String id, String userId) =>
      _respond(ActionType.vehicleTransferCancel, S.cancelTransfer, id);

  Future<Result<void>> _respond(
    String type,
    String title,
    String id, [
    Evidence? evidence,
  ]) => _sync.submit(
    () => _store.add(
      type,
      {'transferId': id, ...?evidence?.toData()},
      files: evidenceFiles(evidence),
      label: _store.vehicleLabel(
        title,
        _store.find(Sections.vehicleTransfers, id)?['vehicleId'],
      ),
    ),
    saved: evidence?.saved,
    refused: evidence?.refused,
  );

  // ------------------------------------------------------------ заправки

  /// Власні заправки користувача — від найновішої.
  Future<Result<List<FuelLog>>> fuelLogs() => _store.read(
    () =>
        parseList(_store.section(Sections.fuelLogs), FuelLog.fromJson)
          ..sort((a, b) => b.fueledAt.compareTo(a.fueledAt)),
  );

  /// Запис про заправку. Фото чека обов'язкове — без нього сервер відмовить.
  Future<Result<void>> addFuelLog({
    required String vehicleId,
    required String userId,
    required FuelKind kind,
    required num liters,
    required num amount,
    required PickedPhoto receipt,
    int? usage,
    String? note,
    void Function()? saved,
  }) => _sync.submit(
    () => _store.add(
      ActionType.fuelAdd,
      {
        'vehicleId': vehicleId,
        'fuelKind': kind.apiName,
        'liters': liters,
        'amount': amount,
        'usage': usage,
        'note': (note?.isEmpty ?? true) ? null : note,
      },
      label: _store.vehicleLabel(S.fuelAdd, vehicleId),
      files: [
        ActionFile(
          kind: ActionFile.receipt,
          name: receipt.name,
          contentType: receipt.contentType,
          bytes: receipt.bytes,
        ),
      ],
    ),
    saved: saved,
  );
}
