import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/tool_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Ланцюжок «фото → розпізнавання → підтвердження → взяти / повернути».
/// Ті самі ендпоінти й той самий порядок, що в MAUI-версії.
class DetectionRepository {
  DetectionRepository({required this._api});

  final ApiClient _api;

  /// Найближча локація в радіусі 50 м. Сервер відповідає 404, якщо її немає.
  Future<Result<Location>> nearestLocation(
    double latitude,
    double longitude,
  ) async {
    try {
      final json = await _api.get(
        'locations/nearest?latitude=$latitude&longitude=$longitude',
      );
      return Ok(Location.fromJson(json as Map<String, Object?>));
    } on ApiException catch (e) {
      return Err(e.statusCode == 404 ? S.noLocationNearby : S.requestFailed);
    } on Exception {
      return const Err(S.noConnection);
    }
  }

  /// Створює фотосесію для дії [mode] у точці з цими координатами.
  Future<Result<PhotoSession>> startSession(
    CaptureMode mode,
    double latitude,
    double longitude,
  ) => guard(() async {
    final actionType = await _api.get(
      'action-types/by-title/${mode.actionTitle}',
    ) as Map<String, Object?>;
    final json = await _api.post(
      'photo-sessions',
      body: {
        'latitude': latitude,
        'longitude': longitude,
        'actionTypeId': actionType['id'],
      },
    );
    return PhotoSession.fromJson(json as Map<String, Object?>);
  });

  Future<Result<void>> uploadPhoto(String sessionId, PickedPhoto photo) =>
      guard(
        () => _api.postFile(
          'photos-for-detection',
          fields: {'PhotoSessionId': sessionId},
          fileField: 'File',
          fileName: photo.name,
          bytes: photo.bytes,
          // Сервер приймає лише JPEG і PNG.
          contentType: photo.name.toLowerCase().endsWith('.png')
              ? MediaType('image', 'png')
              : MediaType('image', 'jpeg'),
        ),
        onApiError: S.photoUploadFailed,
      );

  /// Запускає розпізнавання всіх фото сесії через Gemini (на сервері).
  Future<Result<List<Detection>>> detect(String sessionId) => guard(() async {
    final json = await _api.post(
      'photos-for-detection/detect/$sessionId',
      timeout: ApiClient.longTimeout,
    ) as Map<String, Object?>;
    return parseList(json['detections'], Detection.fromJson);
  }, onApiError: S.detectionFailed);

  /// Зберігає підтверджені розпізнавання; повертає їх id у порядку запиту.
  Future<Result<List<String>>> saveDetectedTools(
    List<DetectedToolRequest> items,
  ) => guard(() async {
    final ids = detectedToolIds(
      await _api.post(
        'detected-tools/batch',
        body: {
          'items': [for (final item in items) item.toJson()],
        },
      ),
    );
    // Відповідність «запит ↔ відповідь» тримається на порядку елементів.
    if (ids.length != items.length) {
      throw const ApiException(500, 'detected-tools/batch: count mismatch');
    }
    return ids;
  }, onApiError: S.confirmFailed);

  /// Вільні інструменти, що підходять під тип / бренд / модель.
  Future<Result<List<Tool>>> searchAvailable({
    required String toolTypeId,
    String? brandId,
    String? modelId,
  }) => guard(() async {
    final query = [
      'toolTypeId=$toolTypeId',
      if (brandId != null) 'brandId=$brandId',
      if (modelId != null) 'modelId=$modelId',
    ].join('&');
    return parseList(
      await _api.get('tools/search-available?$query'),
      Tool.fromJson,
    );
  });

  Future<Result<void>> take(List<TakeRequest> items) => guard(
    () => _api.post(
      'tool-assignments/batch',
      body: {
        'items': [for (final item in items) item.toJson()],
      },
    ),
    onApiError: S.confirmFailed,
  );

  /// Додає фото до повернення, оформленого як пошкоджене.
  Future<Result<void>> uploadDamagePhoto(
    String toolAssignmentId,
    PickedPhoto photo,
  ) => guard(
    () => _api.postFile(
      'tool-assignments/$toolAssignmentId/damage-photo',
      fields: const {},
      fileField: 'File',
      fileName: photo.name,
      bytes: photo.bytes,
      contentType: photo.name.toLowerCase().endsWith('.png')
          ? MediaType('image', 'png')
          : MediaType('image', 'jpeg'),
    ),
    onApiError: S.damagePhotoFailed,
  );

  /// Повертає інструменти одним пакетом. Для пошкодженого призначення
  /// закривається, а матеріальна відповідальність лишається відкритим боргом.
  Future<Result<void>> returnTools(List<ReturnRequest> items) => guard(
    () => _api.post(
      'tool-assignments/batch/return',
      body: {
        'items': [for (final item in items) item.toJson()],
      },
    ),
    onApiError: S.confirmFailed,
  );
}
