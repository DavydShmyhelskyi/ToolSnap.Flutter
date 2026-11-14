import 'dart:typed_data';

import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/tool_models.dart';
import '../models/vehicle_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Довідники транспорту для підписів: моделі, бренди, категорії.
class VehicleCatalog {
  VehicleCatalog({
    required List<VehicleModel> models,
    required List<TitledItem> brands,
    required List<TitledItem> categories,
  }) : _models = {for (final m in models) m.id: m},
       _brands = {for (final b in brands) b.id: b.title},
       _categories = {for (final c in categories) c.id: c.title};

  final Map<String, VehicleModel> _models;
  final Map<String, String> _brands;
  final Map<String, String> _categories;

  // Сервер зберігає назви довідників малими літерами.
  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// «Caterpillar 320d»; для службової моделі — назва категорії.
  String title(String modelId) {
    final model = _models[modelId];
    if (model == null) return S.unknownVehicle;
    if (model.isGeneric) return category(modelId);
    final brand = _brands[model.brandId];
    final hasBrand =
        brand == null ||
        model.title.toLowerCase().startsWith(brand.toLowerCase());
    return _capitalize(hasBrand ? model.title : '$brand ${model.title}');
  }

  /// Категорія: «Екскаватор», «Причіп»...
  String category(String modelId) {
    final title = _categories[_models[modelId]?.categoryId];
    return title == null ? S.unknownVehicle : _capitalize(title);
  }
}

/// Модуль транспорту: пошук, призначення, передачі, заправки.
/// Окремий від інструментів — спільні лише користувачі й локації.
class VehicleRepository {
  VehicleRepository({required this._api});

  final ApiClient _api;

  VehicleCatalog? _catalog;
  final Map<String, Uint8List?> _photoCache = {};

  /// Скидає кеші після виходу з акаунта.
  void clear() {
    _catalog = null;
    _photoCache.clear();
  }

  Future<Result<VehicleCatalog>> catalog() async {
    if (_catalog case final cached?) return Ok(cached);
    return guard(() async {
      final (models, brands, categories) = await (
        _api.get('vehicle-models'),
        _api.get('vehicle-brands'),
        _api.get('vehicle-categories'),
      ).wait;
      return _catalog = VehicleCatalog(
        models: parseList(models, VehicleModel.fromJson),
        brands: parseList(brands, TitledItem.fromJson),
        categories: parseList(categories, TitledItem.fromJson),
      );
    });
  }

  /// Пошук за фрагментом номерного знака або VIN.
  Future<Result<List<VehicleCard>>> search(String plate) => guard(
    () async => parseList(
      await _api.get(
        'vehicles/search?plate=${Uri.encodeQueryComponent(plate)}',
      ),
      VehicleCard.fromJson,
    ),
  );

  Future<Result<Vehicle>> byId(String id) => guard(
    () async => Vehicle.fromJson(
      await _api.get('vehicles/$id') as Map<String, Object?>,
    ),
  );

  /// Байти фото або `null`, якщо його немає чи воно не завантажилось.
  Future<Uint8List?> photo(String? photoId) async {
    if (photoId == null) return null;
    if (_photoCache.containsKey(photoId)) return _photoCache[photoId];
    try {
      return _photoCache[photoId] = await _api.getBytes(
        'vehicle-photos/$photoId/file',
      );
    } on ApiException {
      return _photoCache[photoId] = null;
    } on Exception {
      return null;
    }
  }

  /// Ідентифікатор першого фото транспорту (для «Мого транспорту»).
  Future<String?> firstPhotoId(String vehicleId) async {
    try {
      final photos =
          await _api.get('vehicle-photos/vehicle/$vehicleId') as List<Object?>;
      if (photos.isEmpty) return null;
      return (photos.first! as Map<String, Object?>)['id'] as String?;
    } on Exception {
      return null;
    }
  }

  // ------------------------------------------------------- призначення

  /// Уся історія «взяв / повернув» користувача.
  Future<Result<List<VehicleAssignment>>> assignments(String userId) => guard(
    () async => parseList(
      await _api.get('vehicle-assignments/user/$userId'),
      VehicleAssignment.fromJson,
    ),
  );

  Future<Result<void>> take({
    required String vehicleId,
    required String userId,
    required String locationId,
    DateTime? dueAt,
  }) => guard(
    () => _api.post(
      'vehicle-assignments',
      body: {
        'vehicleId': vehicleId,
        'userId': userId,
        'takenLocationId': locationId,
        'dueAt': dueAt?.toUtc().toIso8601String(),
      },
    ),
    onApiError: S.vehicleTakeFailed,
  );

  Future<Result<void>> returnVehicle({
    required String assignmentId,
    required String locationId,
  }) => guard(
    () => _api.patch(
      'vehicle-assignments/$assignmentId/return',
      body: {'returnedLocationId': locationId},
    ),
    onApiError: S.vehicleReturnFailed,
  );

  // ------------------------------------------------------------ передачі

  /// Передачі, де користувач — відправник або отримувач.
  /// Сервер віддає всі передачі компанії, тому відбираємо на клієнті.
  Future<Result<List<VehicleTransfer>>> transfers(String userId) =>
      guard(() async {
        final all = parseList(
          await _api.get('vehicle-transfers'),
          VehicleTransfer.fromJson,
        );
        return [
          for (final t in all)
            if (t.fromUserId == userId || t.toUserId == userId) t,
        ];
      });

  Future<Result<void>> initiateTransfer({
    required String vehicleId,
    required String fromUserId,
    required String toUserId,
  }) => guard(
    () => _api.post(
      'vehicle-transfers',
      body: {
        'vehicleId': vehicleId,
        'fromUserId': fromUserId,
        'toUserId': toUserId,
      },
    ),
    onApiError: S.transferCreateFailed,
  );

  Future<Result<void>> acceptTransfer(String id, String userId) =>
      _respond(id, 'accept', {'responderUserId': userId});

  Future<Result<void>> rejectTransfer(String id, String userId) =>
      _respond(id, 'reject', {'responderUserId': userId});

  Future<Result<void>> cancelTransfer(String id, String userId) =>
      _respond(id, 'cancel', {'initiatorUserId': userId});

  Future<Result<void>> _respond(
    String id,
    String action,
    Map<String, Object?> body,
  ) => guard(
    () => _api.patch('vehicle-transfers/$id/$action', body: body),
    onApiError: S.transferActionFailed,
  );

  // ------------------------------------------------------------ заправки

  /// Заправки користувача — від найновішої.
  Future<Result<List<FuelLog>>> fuelLogs(String userId) => guard(() async {
    final all = parseList(await _api.get('fuel-logs'), FuelLog.fromJson);
    return [
      for (final log in all)
        if (log.userId == userId) log,
    ]..sort((a, b) => b.fueledAt.compareTo(a.fueledAt));
  });

  /// Запис про заправку. Фото чека обов'язкове — без нього сервер відмовить.
  ///
  /// Сервер розбирає числа форми за локаллю своєї ОС: українська чекає
  /// кому («45,5»), англійська — крапку. Клієнт цього знати не може, тому
  /// спершу шле крапку, а на відмову 400 повторює з комою.
  Future<Result<void>> addFuelLog({
    required String vehicleId,
    required String userId,
    required FuelKind kind,
    required num liters,
    required num amount,
    required PickedPhoto receipt,
    int? usage,
    String? note,
  }) => guard(() async {
    Future<Object?> send(String separator) => _api.postFile(
      'fuel-logs',
      fields: {
        'VehicleId': vehicleId,
        'UserId': userId,
        'FuelKind': kind.apiName,
        'Liters': '$liters'.replaceAll('.', separator),
        'Amount': '$amount'.replaceAll('.', separator),
        'UsageAtEvent': ?usage?.toString(),
        if (note != null && note.isNotEmpty) 'Note': note,
      },
      fileField: 'File',
      fileName: receipt.name,
      bytes: receipt.bytes,
      contentType: receipt.name.toLowerCase().endsWith('.png')
          ? MediaType('image', 'png')
          : MediaType('image', 'jpeg'),
    );

    try {
      await send('.');
    } on ApiException catch (e) {
      final hasFraction = '$liters$amount'.contains('.');
      if (e.statusCode != 400 || !hasFraction) rethrow;
      await send(',');
    }
  }, onApiError: S.fuelLogFailed);
}
