import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/detection_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/result.dart';

class CaptureViewModel extends ChangeNotifier {
  CaptureViewModel({
    required this.mode,
    required this._geolocation,
    required this._picker,
    required this._detection,
    required this._subscription,
  });

  final CaptureMode mode;
  final GeolocationService _geolocation;
  final PhotoPickerService _picker;
  final DetectionRepository _detection;
  final SubscriptionRepository _subscription;

  final List<PickedPhoto> photos = [];

  /// Текст поточного кроку; `null` — нічого не виконується.
  String? stage;

  String? error;

  bool get busy => stage != null;
  bool get canRecognize => photos.isNotEmpty && !busy;

  Future<void> addFromCamera() => _pick(() async {
    final photo = await _picker.fromCamera();
    return [?photo];
  });

  Future<void> addFromGallery() => _pick(_picker.fromGallery);

  void remove(PickedPhoto photo) {
    photos.remove(photo);
    notifyListeners();
  }

  Future<void> _pick(Future<List<PickedPhoto>> Function() pick) async {
    try {
      photos.addAll(await pick());
      error = null;
    } on Exception {
      error = S.cameraFailed;
    }
    notifyListeners();
  }

  /// Проходить увесь ланцюжок до результату розпізнавання. Без мережі
  /// повертає результат для ручного вибору. `null` і [error] — крок не вдався.
  Future<DetectionResult?> recognize() => _guarded(_recognize);

  /// Без розпізнавання: лише місце, а інструмент обирають зі списку.
  Future<DetectionResult?> chooseManually() => _guarded(() async {
    final place = await _place();
    return place == null ? null : _manual(place);
  });

  Future<DetectionResult?> _guarded(
    Future<DetectionResult?> Function() run,
  ) async {
    error = null;
    final result = await run();
    stage = null;
    notifyListeners();
    return result;
  }

  /// Місце й локацію перевіряємо до завантаження фото: без локації
  /// взяти чи повернути інструмент однаково не вийде.
  Future<({double latitude, double longitude, Location location})?>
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
        return (latitude: latitude, longitude: longitude, location: value);
      case Err(:final message):
        _fail(message);
        return null;
    }
  }

  DetectionResult _manual(
    ({double latitude, double longitude, Location location}) place,
  ) => DetectionResult(
    mode: mode,
    location: place.location,
    detections: const [],
    photos: [...photos],
    latitude: place.latitude,
    longitude: place.longitude,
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
    switch (await _detection.detect(session.id, mode: mode)) {
      case Ok(value: final detections) when detections.isEmpty:
        return _fail(S.nothingDetected);
      case Ok(value: final detections):
        photos.clear();
        return DetectionResult(
          mode: mode,
          session: session,
          location: place.location,
          detections: detections,
          latitude: place.latitude,
          longitude: place.longitude,
        );
      case Err(:final message):
        return offline(message);
    }
  }

  void _setStage(String value) {
    stage = value;
    notifyListeners();
  }

  DetectionResult? _fail(String message) {
    error = message;
    return null;
  }
}
