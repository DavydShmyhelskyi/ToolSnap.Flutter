import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_draft.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/repositories/detection_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/result.dart';
import '../core/evidence.dart';

class CaptureViewModel extends ChangeNotifier {
  CaptureViewModel({
    required this.mode,
    required this._geolocation,
    required this._picker,
    required this._detection,
    required this._subscription,
    required this._drafts,
    Future<void> Function(Duration)? delay,
  }) : _delay = delay ?? Future<void>.delayed {
    scanned = _drafts.scanned(mode);
    // Повернення після PIN: фото беремо зі сховища. Якщо їх уже відправлено й
    // чекаємо результат, на екран вони повернуться лише після «Скасувати».
    final saved = _drafts.loadPhotos(mode);
    if (_drafts.load()?.mode == mode) {
      _sent = saved;
    } else {
      photos.addAll(saved);
    }
  }

  final CaptureMode mode;
  final GeolocationService _geolocation;
  final PhotoPickerService _picker;
  final DetectionRepository _detection;
  final SubscriptionRepository _subscription;
  final DetectionDraftStore _drafts;
  final Future<void> Function(Duration) _delay;

  /// Паузи між перевірками статусу: 2, 3, 5, 8 с, далі по 8 с.
  static const pollPauses = [
    Duration(seconds: 2),
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 8),
  ];

  /// Скільки чекаємо на екрані; далі результат прийде сповіщенням.
  static const pollLimit = Duration(minutes: 3);

  /// Поточне завдання, яке очікуємо на цьому екрані.
  String? _waitingJob;
  bool _disposed = false;

  /// Фото, відправлені на розпізнавання: після «Скасувати» повертаємо їх на екран.
  List<PickedPhoto> _sent = const [];

  /// Номер запуску: скасований запуск, що ще добігає, не чіпає стан нового.
  int _run = 0;

  /// Можна скасувати очікування розпізнавання.
  bool get canCancel => _waitingJob != null;

  final List<PickedPhoto> photos = [];

  /// Інструмент з QR-наліпки; `null` — його ще треба розпізнати чи обрати.
  ScannedTool? scanned;

  /// Наліпку відсканували не ту: далі звичайна зйомка.
  void forgetScanned() {
    scanned = null;
    _drafts.saveScanned(mode, null);
    notifyListeners();
  }

  /// Текст поточного кроку; `null` — нічого не виконується.
  String? stage;

  String? error;

  /// Чому «поруч немає локації»: найближча локація, відстань і точність GPS (В1).
  /// `null` — проблеми з відстанню немає.
  FarFromLocation? far;

  /// Повідомлення після «Оновити геопозицію», коли локація знайшлась поруч.
  String? info;

  bool get busy => stage != null;
  bool get canRecognize => photos.isNotEmpty && !busy;

  /// Для взяття й повернення — лише камера. Розмитий чи темний знімок просимо перезняти.
  /// [camera] — камера з контуром; без неї системна.
  Future<void> addFromCamera({Future<PickedPhoto?> Function()? camera}) async {
    try {
      final result = await _gate.shoot(_picker, camera: camera);
      if (result.photo case final photo?) {
        photos.add(photo);
        // Навіть якщо екран уже закрило блокування, знімок не губиться.
        _drafts.savePhotos(mode, photos);
      }
      error = result.message;
    } on Exception catch (e) {
      error = photoError(e);
    }
    if (!_disposed) notifyListeners();
  }

  final _gate = PhotoGate();

  bool get _lowQuality => photos.any((p) => p.lowQuality);

  void remove(PickedPhoto photo) {
    photos.remove(photo);
    _drafts.savePhotos(mode, photos);
    notifyListeners();
  }

  /// Проходить увесь ланцюжок до результату розпізнавання. Без мережі
  /// повертає результат для ручного вибору. `null` і [error] — крок не вдався.
  Future<DetectionResult?> recognize() {
    _drafts.clearConfirms();
    return _guarded(_recognize);
  }

  /// Без розпізнавання: лише місце, а інструмент обирають зі списку.
  Future<DetectionResult?> chooseManually() => _guarded(() async {
    _drafts.clearConfirms();
    if (photos.isEmpty) return _fail(S.takePhotoFirst);
    final place = await _place();
    return place == null ? null : _manual(place);
  });

  Future<DetectionResult?> _guarded(
    Future<DetectionResult?> Function() run,
  ) async {
    error = null;
    far = null;
    info = null;
    final number = ++_run;
    final result = await run();
    if (_disposed || number != _run) return null;
    stage = null;
    notifyListeners();
    return result;
  }

  /// Місце й локацію перевіряємо до завантаження фото: без локації
  /// взяти чи повернути інструмент однаково не вийде.
  Future<({double latitude, double longitude, Location location, bool mocked})?>
  _place() async {
    _setStage(S.stageLocation);
    // У демо користувач не стоїть на «складі» — беремо перший зі зразків.
    if (_detection.demo) {
      final locations = await _detection.demoLocations();
      if (locations.isEmpty) return null;
      final first = locations.first;
      return (
        latitude: first.latitude,
        longitude: first.longitude,
        location: first,
        mocked: false,
      );
    }
    final reading = await _geolocation.current();
    final latitude = reading.latitude;
    final longitude = reading.longitude;
    if (latitude == null || longitude == null) {
      _fail(switch (reading.failure) {
        LocationFailure.serviceDisabled => S.locationServiceOff,
        LocationFailure.permissionDenied => S.locationDenied,
        _ => S.locationUnavailable,
      });
      return null;
    }

    switch (await _detection.nearestLocation(latitude, longitude)) {
      case Ok(:final value):
        return (
          latitude: latitude,
          longitude: longitude,
          location: value,
          mocked: reading.mocked,
        );
      case Err(:final message):
        if (message == S.noLocationNearby) {
          far = await _farState(latitude, longitude, reading.accuracy);
        }
        _fail(message);
        return null;
    }
  }

  Future<FarFromLocation> _farState(
    double latitude,
    double longitude,
    double? accuracy,
  ) async {
    final nearest = await _detection.nearestAnywhere(latitude, longitude);
    return FarFromLocation(
      nearestName: nearest?.location.name,
      meters: nearest?.meters,
      accuracy: accuracy,
    );
  }

  /// «Оновити геопозицію»: нове вимірювання й перерахунок. Вибору локації без GPS немає —
  /// лише нові координати: поруч — можна продовжувати, ні — оновлені відстань і точність.
  Future<void> refreshLocation() async {
    if (busy) return;
    _setStage(S.stageLocation);
    final reading = await _geolocation.current();
    final latitude = reading.latitude;
    final longitude = reading.longitude;
    info = null;
    if (latitude == null || longitude == null) {
      far = null;
      error = switch (reading.failure) {
        LocationFailure.serviceDisabled => S.locationServiceOff,
        LocationFailure.permissionDenied => S.locationDenied,
        _ => S.locationUnavailable,
      };
    } else {
      switch (await _detection.nearestLocation(latitude, longitude)) {
        case Ok(:final value):
          far = null;
          error = null;
          info = S.locationFoundNearby(value.name);
        case Err(:final message):
          error = message;
          far = message == S.noLocationNearby
              ? await _farState(latitude, longitude, reading.accuracy)
              : null;
      }
    }
    if (_disposed) return;
    stage = null;
    notifyListeners();
  }

  DetectionResult _manual(
    ({double latitude, double longitude, Location location, bool mocked}) place,
  ) => DetectionResult(
    mode: mode,
    location: place.location,
    detections: const [],
    photos: [...photos],
    latitude: place.latitude,
    longitude: place.longitude,
    mocked: place.mocked,
    lowQuality: _lowQuality,
    toolId: scanned?.toolId,
    viaQr: scanned?.viaQr ?? false,
  );

  Future<DetectionResult?> _recognize() async {
    final place = await _place();
    if (place == null) return null;

    // Після обмеження доступу розпізнавання (Gemini) вимкнене: повернення
    // з фото йде вибором зі списку виданого.
    if (_subscription.isRestricted) return _manual(place);

    // Немає зв'язку на будь-якому кроці — фото лишаються для ручного вибору.
    DetectionResult? offline(String message) =>
        message == S.noConnection ? _manual(place) : _fail(message);

    _setStage(S.stageSession);
    final PhotoSession session;
    switch (await _detection.startSession(
      mode,
      place.latitude,
      place.longitude,
    )) {
      case Ok(:final value):
        session = value;
      case Err(:final message):
        return offline(message);
    }

    for (final (index, photo) in photos.indexed) {
      _setStage(S.stageUpload(index + 1, photos.length));
      if (await _detection.uploadPhoto(session.id, photo) case Err(
        :final message,
      )) {
        return offline(message);
      }
    }

    _setStage(S.stageDetect);
    final DetectionJobStatus started;
    switch (await _detection.startDetection(session.id, mode: mode)) {
      case Ok(:final value):
        started = value;
      case Err(:final message) when message == S.detectionLimitReached:
        // Ліміт вичерпано — як без мережі: ручний вибір, але з поясненням.
        error = message;
        return _manual(place);
      case Err(:final message):
        return offline(message);
    }

    return _complete(place, session, started);
  }

  /// Окремим методом: з цим кодом усередині `_recognize` компілятор Dart (AOT)
  /// падає з «unreachable code», і релізний APK не збирається.
  Future<DetectionResult?> _complete(
    ({double latitude, double longitude, Location location, bool mocked}) place,
    PhotoSession session,
    DetectionJobStatus started,
  ) async {
    final jobId = started.jobId;
    final low = _lowQuality;
    if (jobId == null) {
      // Старий сервер чи демо: результат одразу, без черги й чернетки.
      return _finish(
        started,
        (detections) => DetectionResult(
          mode: mode,
          session: session,
          location: place.location,
          detections: detections,
          latitude: place.latitude,
          longitude: place.longitude,
          mocked: place.mocked,
          lowQuality: low,
        ),
      );
    }

    final draft = DetectionDraft(
      jobId: jobId,
      mode: mode,
      session: session,
      location: place.location,
      latitude: place.latitude,
      longitude: place.longitude,
      createdAt: DateTime.now(),
      mocked: place.mocked,
      lowQuality: low,
    );
    await _drafts.save(draft);
    _sent = [...photos];
    photos.clear();
    return _wait(draft, started);
  }

  /// Продовжує чекати чернетку, яку не дочекалися (блокування PIN, вихід з екрана).
  /// Готова чернетка одразу дає результат.
  Future<DetectionResult?> resumeDraft() async {
    final draft = _drafts.load();
    // Відсканували інший інструмент: попереднє розпізнавання почекає.
    if (draft == null || draft.mode != mode || scanned != null) return null;
    if (draft.ready) return draft.toResult();
    // Через _guarded: екран могли вже закрити або почати нову зйомку.
    return _guarded(
      () => _wait(
        draft,
        DetectionJobStatus(
          jobId: draft.jobId,
          state: DetectionJobState.pending,
        ),
      ),
    );
  }

  /// Перестає чекати, забуває чернетку й скасовує завдання на сервері (тоді Gemini не працює
  /// далі, а push «результат готовий» не прийде). Без мережі екран закривається одразу, а
  /// скасування піде на сервер після наступної вдалої синхронізації.
  Future<void> cancel() async {
    final jobId = _waitingJob;
    if (jobId == null) return;
    _waitingJob = null;
    _drafts.activeJobId = null;
    await _drafts.clear();
    photos
      ..clear()
      ..addAll(_sent);
    error = S.detectionCancelled;
    stage = null;
    notifyListeners();
    if (await _detection.cancelJob(jobId) case Err(:final message)
        when message == S.noConnection) {
      await _drafts.queueCancel(jobId);
    }
  }

  Future<DetectionResult?> _wait(
    DetectionDraft draft,
    DetectionJobStatus first,
  ) async {
    _waitingJob = draft.jobId;
    _drafts.activeJobId = draft.jobId;
    _setStage(S.stageDetectWaiting);
    try {
      var status = first;
      final started = DateTime.now();
      var attempt = 0;
      while (status.state == DetectionJobState.pending) {
        if (DateTime.now().difference(started) > pollLimit) {
          // Чернетка лишається: результат відкриє push або повторний вхід на екран.
          return _fail(S.detectionTakesLong);
        }
        await _delay(
          pollPauses[attempt < pollPauses.length
              ? attempt
              : pollPauses.length - 1],
        );
        attempt++;
        if (_waitingJob != draft.jobId || _disposed) return null;
        switch (await _detection.jobStatus(draft.jobId)) {
          case Ok(:final value):
            status = value;
          case Err(:final message) when message == S.noConnection:
            // Зв'язок зник — пробуємо далі, чернетка збережена.
            continue;
          case Err(:final message):
            return await _giveBack(message);
        }
      }
      if (_waitingJob != draft.jobId || _disposed) return null;
      if (status.state == DetectionJobState.failed ||
          status.state == DetectionJobState.cancelled) {
        return await _giveBack(S.detectionFailed);
      }
      if (status.detections.isEmpty) return await _giveBack(S.nothingDetected);
      final ready = draft.withDetections(status.detections);
      await _drafts.save(ready);
      return ready.toResult();
    } finally {
      if (_waitingJob == draft.jobId) _waitingJob = null;
      if (_disposed && _drafts.activeJobId == draft.jobId) {
        _drafts.activeJobId = null;
      }
    }
  }

  /// Розпізнавання не вдалося, але знімки лишаються: щоб повторити або обрати вручну.
  Future<DetectionResult?> _giveBack(String message) async {
    await _drafts.clear();
    photos
      ..clear()
      ..addAll(_sent);
    return _fail(message);
  }

  DetectionResult? _finish(
    DetectionJobStatus status,
    DetectionResult Function(List<Detection> detections) build,
  ) {
    if (status.state == DetectionJobState.failed ||
        status.state == DetectionJobState.cancelled) {
      return _fail(S.detectionFailed);
    }
    if (status.detections.isEmpty) return _fail(S.nothingDetected);
    photos.clear();
    return build(status.detections);
  }

  @override
  void dispose() {
    _disposed = true;
    // Екран закрито (вихід чи блокування): чернетка лишається, push покажемо.
    if (_waitingJob != null && _drafts.activeJobId == _waitingJob) {
      _drafts.activeJobId = null;
    }
    super.dispose();
  }

  void _setStage(String value) {
    if (_disposed) return;
    stage = value;
    notifyListeners();
  }

  DetectionResult? _fail(String message) {
    error = message;
    return null;
  }
}

/// Найближча локація далі за 50 м: що показати користувачу (docs/ui-ux.md, В1).
class FarFromLocation {
  const FarFromLocation({this.nearestName, this.meters, this.accuracy});

  /// `null` — активних локацій у компанії немає.
  final String? nearestName;
  final double? meters;

  /// Точність GPS у метрах; `null` — невідома.
  final double? accuracy;

  String get text {
    final name = nearestName;
    final distance = meters;
    final place = name == null || distance == null
        ? S.noActiveLocations
        : S.nearestLocationDistance(name, distance.round());
    final gps = switch (accuracy) {
      final value? => S.gpsAccuracy(value.round()),
      null => S.gpsAccuracyUnknown,
    };
    return '$place $gps';
  }
}
