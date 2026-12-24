import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/geo.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../demo/demo_data.dart';
import '../models/detection_draft.dart';
import '../models/detection_models.dart';
import '../models/tool_models.dart';
import '../services/api_client.dart';
import '../sync/labels.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';
import 'guard.dart';

/// Ланцюжок «фото → розпізнавання → підтвердження → взяти / повернути».
/// Мережа потрібна лише для розпізнавання; решта працює без неї.
class DetectionRepository {
  DetectionRepository({
    required this._api,
    required this._store,
    required this._sync,
  });

  /// Локація вважається «поруч» у такому радіусі — як на сервері.
  static const nearbyMeters = 50.0;

  final ApiClient _api;
  final LocalStore _store;
  final SyncService _sync;

  /// Локації демо-пісочниці.
  Future<List<Location>> demoLocations() async =>
      parseList(_store.section(Sections.locations), Location.fromJson);

  /// Найближча активна локація в радіусі 50 м — з локальної бази.
  Future<Result<Location>> nearestLocation(
    double latitude,
    double longitude,
  ) async {
    final result = await _store.read(
      () => parseList(_store.section(Sections.locations), Location.fromJson),
    );
    switch (result) {
      case Err(:final message):
        return Err(message);
      case Ok(:final value):
        double distance(Location l) => distanceMeters(
          (latitude: latitude, longitude: longitude),
          (latitude: l.latitude, longitude: l.longitude),
        );
        Location? best;
        for (final location in value.where((l) => l.isActive)) {
          if (distance(location) <= nearbyMeters &&
              (best == null || distance(location) < distance(best))) {
            best = location;
          }
        }
        return best == null ? Err(S.noLocationNearby) : Ok(best);
    }
  }

  /// Найближча активна локація будь-де і відстань до неї в метрах — щоб пояснити, чому
  /// «поруч немає локації» (docs/ui-ux.md, В1). `null` — активних локацій немає.
  Future<({Location location, double meters})?> nearestAnywhere(
    double latitude,
    double longitude,
  ) async {
    final result = await _store.read(
      () => parseList(_store.section(Sections.locations), Location.fromJson),
    );
    if (result case Ok(:final value)) {
      ({Location location, double meters})? best;
      for (final location in value.where((l) => l.isActive)) {
        final meters = distanceMeters(
          (latitude: latitude, longitude: longitude),
          (latitude: location.latitude, longitude: location.longitude),
        );
        if (best == null || meters < best.meters) {
          best = (location: location, meters: meters);
        }
      }
      return best;
    }
    return null;
  }

  /// Створює фотосесію для дії [mode] у точці з цими координатами.
  bool get demo => _store.demo;

  Future<Result<PhotoSession>> startSession(
    CaptureMode mode,
    double latitude,
    double longitude,
  ) async {
    if (demo) {
      return Ok(
        PhotoSession(
          id: 'demo-session',
          latitude: latitude,
          longitude: longitude,
          actionTypeId: 'demo-action',
        ),
      );
    }
    return _startOnServer(mode, latitude, longitude);
  }

  Future<Result<PhotoSession>> _startOnServer(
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
      demo ? Future.value(const Ok(null)) : _upload(sessionId, photo);

  Future<Result<void>> _upload(String sessionId, PickedPhoto photo) => guard(
    () => _api.postFile(
      'photos-for-detection',
      fields: {'PhotoSessionId': sessionId},
      fileField: 'File',
      fileName: photo.name,
      bytes: photo.bytes,
      // Сервер приймає лише JPEG і PNG.
      contentType: MediaType.parse(photo.contentType),
    ),
    onApiError: S.photoUploadFailed,
  );

  /// Запускає розпізнавання всіх фото сесії через Gemini (на сервері).
  Future<Result<List<Detection>>> detect(
    String sessionId, {
    CaptureMode mode = CaptureMode.take,
  }) async {
    if (demo) return Ok(DemoData.detections(mode));
    return _detectOnServer(sessionId);
  }

  /// Ставить розпізнавання в чергу й коротко чекає результату (`?wait=`). Сервер повертає
  /// або готовий результат (200), або `jobId` (202) — далі [jobStatus]. Денний ліміт
  /// (429) — [S.detectionLimitReached]: застосунок пропонує ручний вибір.
  Future<Result<DetectionJobStatus>> startDetection(
    String sessionId, {
    CaptureMode mode = CaptureMode.take,
  }) async {
    if (demo) {
      return Ok(
        DetectionJobStatus(
          jobId: null,
          state: DetectionJobState.ready,
          detections: DemoData.detections(mode),
        ),
      );
    }
    try {
      final json = await _api.post(
        'photos-for-detection/detect/$sessionId?wait=$_shortWaitSeconds',
        timeout: ApiClient.longTimeout,
      ) as Map<String, Object?>;
      return Ok(_status(json));
    } on ApiException catch (e) {
      return Err(
        e.statusCode == 429 ? S.detectionLimitReached : S.detectionFailed,
      );
    } on Exception {
      return Err(S.noConnection);
    }
  }

  /// Скільки секунд сервер чекає, перш ніж віддати `jobId` (далі — опитування).
  static const _shortWaitSeconds = 5;

  /// Стан завдання: `GET detection-jobs/{id}`.
  Future<Result<DetectionJobStatus>> jobStatus(String jobId) async {
    try {
      final json =
          await _api.get('detection-jobs/$jobId') as Map<String, Object?>;
      return Ok(_status(json));
    } on ApiException catch (e) {
      // Збій самого сервера минає, а завдання живе далі: питаємо ще, як без мережі.
      return Err(e.statusCode >= 500 ? S.noConnection : S.detectionFailed);
    } on Exception {
      return Err(S.noConnection);
    }
  }

  /// Скасувати завдання на сервері (`PATCH detection-jobs/{id}/cancel`): Gemini не
  /// працюватиме далі, і push «результат готовий» не прийде. Повтор безпечний.
  Future<Result<void>> cancelJob(String jobId) async {
    if (demo) return const Ok(null);
    return guard(() async {
      await _api.patch('detection-jobs/$jobId/cancel');
    }, onApiError: S.detectionFailed);
  }

  static DetectionJobStatus _status(Map<String, Object?> json) {
    final jobId = (json['jobId'] ?? json['id']) as String?;
    final detections = json['detections'];
    final state = switch (json['status'] as String?) {
      'queued' || 'processing' => DetectionJobState.pending,
      'cancelled' => DetectionJobState.cancelled,
      'failed' || 'dead' => DetectionJobState.failed,
      // Старий сервер і відповідь 200 статусу не мають — лише результат.
      _ when detections is List => DetectionJobState.ready,
      'succeeded' => DetectionJobState.ready,
      _ => DetectionJobState.pending,
    };
    return DetectionJobStatus(
      jobId: jobId,
      state: state,
      detections: state == DetectionJobState.ready
          ? parseList(detections, Detection.fromJson)
          : const [],
    );
  }

  Future<Result<List<Detection>>> _detectOnServer(String sessionId) =>
      guard(() async {
        final json = await _api.post(
          'photos-for-detection/detect/$sessionId',
          timeout: ApiClient.longTimeout,
        ) as Map<String, Object?>;
        return parseList(json['detections'], Detection.fromJson);
      }, onApiError: S.detectionFailed);

  /// Вільні інструменти, що підходять під тип / бренд / модель.
  Future<Result<List<Tool>>> searchAvailable({
    required String toolTypeId,
    String? brandId,
    String? modelId,
  }) => _store.read(() {
    // Загублений, списаний, у ремонті чи в клієнта сервер однаково не видасть.
    // Заброньований під оренду теж: видачу працівникові сервер відхилить.
    final takenBack = {
      for (final action in _store.actions)
        if (!action.failed && action.type == ActionType.rentalReturn)
          action.data['rentalItemId'],
    };
    final rented = {
      for (final rental in _store.section(Sections.rentals))
        for (final item
            in (rental['items'] as List<Object?>? ?? const [])
                .cast<Map<String, Object?>>())
          if (item['returnedAt'] == null && !takenBack.contains(item['id']))
            item['toolId'],
    };
    return [
      for (final r in _store.section(Sections.tools))
        if (r['holderId'] == null &&
            r['mark'] == null &&
            !rented.contains(r['id']) &&
            r['toolTypeId'] == toolTypeId &&
            (brandId == null || r['brandId'] == brandId) &&
            (modelId == null || r['modelId'] == modelId))
          Tool.fromJson(r),
    ];
  });

  /// Взяти інструменти. Фото додаємо лише коли немає сесії розпізнавання.
  /// [saved] виконується разом із записом у чергу: або зроблено все, або нічого.
  Future<List<Result<void>>> take(
    List<TakeRequest> items, {
    void Function()? saved,
  }) => _submit([
    for (final item in items)
      () => _store.add(
        ActionType.toolTake,
        item.toData(),
        label: _store.toolLabel(S.actionTake, item.toolId),
        files: [for (final p in item.photos) _file(ActionFile.photo, p)],
      ),
  ], saved);

  /// Повернути інструменти. Для пошкодженого призначення закривається,
  /// а матеріальна відповідальність лишається відкритим боргом.
  Future<List<Result<void>>> returnTools(
    List<ReturnRequest> items, {
    void Function()? saved,
  }) => _submit([
    for (final item in items)
      () => _store.add(
        ActionType.toolReturn,
        item.toData(),
        label: _store.toolLabel(S.actionReturn, item.toolId),
        files: [
          if (item.damagePhoto case final photo?)
            _file(ActionFile.damage, photo),
          for (final p in item.photos) _file(ActionFile.photo, p),
        ],
      ),
  ], saved);

  Future<List<Result<void>>> _submit(
    List<PendingAction Function()> actions,
    void Function()? saved,
  ) => _sync.submitAll(() {
    final added = [for (final add in actions) add()];
    saved?.call();
    return added;
  }, count: actions.length);

  static ActionFile _file(String kind, PickedPhoto photo) => ActionFile(
    kind: kind,
    name: photo.name,
    contentType: photo.contentType,
    bytes: photo.bytes,
  );
}
