import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/detection_repository.dart';
import '../../data/services/device_services.dart';
import '../../utils/result.dart';

class CaptureViewModel extends ChangeNotifier {
  CaptureViewModel({
    required this.mode,
    required this._geolocation,
    required this._picker,
    required this._detection,
  });

  final CaptureMode mode;
  final GeolocationService _geolocation;
  final PhotoPickerService _picker;
  final DetectionRepository _detection;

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

  /// Проходить увесь ланцюжок до результату розпізнавання.
  /// Повертає `null` і заповнює [error], якщо якийсь крок не вдався.
  Future<DetectionResult?> recognize() async {
    error = null;
    final result = await _run();
    stage = null;
    notifyListeners();
    return result;
  }

  Future<DetectionResult?> _run() async {
    // Місце й локацію перевіряємо до завантаження фото: без локації
    // взяти чи повернути інструмент однаково не вийде.
    _setStage(S.stageLocation);
    final reading = await _geolocation.current();
    final latitude = reading.latitude;
    final longitude = reading.longitude;
    if (latitude == null || longitude == null) {
      return _fail(switch (reading.failure) {
        LocationFailure.serviceDisabled => S.locationServiceOff,
        LocationFailure.permissionDenied => S.locationDenied,
        _ => S.locationUnavailable,
      });
    }

    final Location location;
    switch (await _detection.nearestLocation(latitude, longitude)) {
      case Ok(:final value):
        location = value;
      case Err(:final message):
        return _fail(message);
    }

    _setStage(S.stageSession);
    final PhotoSession session;
    switch (await _detection.startSession(mode, latitude, longitude)) {
      case Ok(:final value):
        session = value;
      case Err(:final message):
        return _fail(message);
    }

    for (final (index, photo) in photos.indexed) {
      _setStage(S.stageUpload(index + 1, photos.length));
      if (await _detection.uploadPhoto(session.id, photo) case Err(
        :final message,
      )) {
        return _fail(message);
      }
    }

    _setStage(S.stageDetect);
    switch (await _detection.detect(session.id)) {
      case Ok(value: final detections) when detections.isEmpty:
        return _fail(S.nothingDetected);
      case Ok(value: final detections):
        photos.clear();
        return DetectionResult(
          mode: mode,
          session: session,
          location: location,
          detections: detections,
        );
      case Err(:final message):
        return _fail(message);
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
