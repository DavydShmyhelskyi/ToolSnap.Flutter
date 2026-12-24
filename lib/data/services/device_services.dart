import 'package:file_selector/file_selector.dart' show XTypeGroup, openFile;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

import '../../config/strings.dart';
import '../../ui/core/outline_camera.dart';
import '../../ui/qr/qr_scan_screen.dart';
import '../models/detection_models.dart';
import 'photo_quality.dart';
import 'photo_resize.dart';
import 'temp_photos.dart';

/// Чому не вдалося отримати координати.
enum LocationFailure {
  serviceDisabled,
  permissionDenied,

  /// Дозволено лише приблизне місце: до локації з ним не дотягнутися, скільки не повторюй.
  approximate,
  unavailable;

  String get text => switch (this) {
    serviceDisabled => S.locationServiceOff,
    permissionDenied => S.locationDenied,
    approximate => S.locationApproximate,
    unavailable => S.locationUnavailable,
  };
}

/// Чи виправляється ця відмова лише в налаштуваннях застосунку.
bool needsAppSettings(String? message) =>
    message == S.qrDenied ||
    message == S.locationDenied ||
    message == S.locationApproximate;

/// Координати пристрою або причина, з якої їх немає.
class LocationReading {
  const LocationReading.ok(
    double this.latitude,
    double this.longitude, {
    this.accuracy,
    this.mocked = false,
  }) : failure = null;
  const LocationReading.failed(LocationFailure this.failure)
    : latitude = null,
      longitude = null,
      accuracy = null,
      mocked = false;

  /// Android: координати підставила стороння програма.
  final bool mocked;

  final double? latitude;
  final double? longitude;

  /// Точність координат у метрах (радіус); `null` — невідомо.
  final double? accuracy;
  final LocationFailure? failure;
}

/// Геолокація пристрою. Потрібна серверу, щоб знайти найближчу локацію.
class GeolocationService {
  Future<LocationReading> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationReading.failed(LocationFailure.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationReading.failed(LocationFailure.permissionDenied);
      }
      if (await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced) {
        return const LocationReading.failed(LocationFailure.approximate);
      }
      final position = await _position();
      return LocationReading.ok(
        position.latitude,
        position.longitude,
        accuracy: position.accuracy > 0 ? position.accuracy : null,
        mocked: position.isMocked,
      );
    } on Exception {
      return const LocationReading.failed(LocationFailure.unavailable);
    }
  }

  static const _timeLimit = Duration(seconds: 15);

  // Користувач уже відмовився вмикати «Точність геолокації» Google:
  // до кінця сеансу не показуємо системне вікно знову, беремо GPS одразу.
  bool _gpsOnly = false;

  Future<Position> _position() async {
    if (_gpsOnly) return _gpsPosition();
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _timeLimit,
        ),
      );
    } on Exception {
      if (defaultTargetPlatform != TargetPlatform.android) rethrow;
      // Сервіси Google вимагають увімкнути «Точність геолокації». Якщо
      // користувач відмовився, беремо координати напряму з GPS.
      final position = await _gpsPosition();
      _gpsOnly = true;
      return position;
    }
  }

  Future<Position> _gpsPosition() => Geolocator.getCurrentPosition(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: _timeLimit,
      forceLocationManager: true,
    ),
  );
}

/// Файл, який сервер не прийме: краще сказати одразу, ніж відхилити всю дію з рештою фото.
class UnsupportedPhoto implements Exception {
  const UnsupportedPhoto();
}

/// Чому не вдалося отримати фото — словами для користувача.
String photoError(Object error) => switch (error) {
  UnsupportedPhoto() => S.photoUnsupported,
  PlatformException(code: 'camera_access_denied') => S.qrDenied,
  _ => S.cameraFailed,
};

/// Камера та галерея. Фото зменшуємо на пристрої: сервер зображень не обробляє, а лише
/// перевіряє формат (JPEG, PNG, WebP) і розмір (до 10 МБ).
class PhotoPickerService {
  PhotoPickerService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  static const _maxSide = photoMaxSide * 1.0;
  static const _quality = photoQuality;

  final ImagePicker _picker;

  /// Чи ввімкнула компанія контури. Без них та сама камера працює без рамки.
  bool Function() showOutlines = () => false;

  Future<PickedPhoto?> fromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return file == null ? null : (await _photos([file])).single;
  }

  /// Знімок системної камери, який не дочекався застосунку: Android закрив його, поки та
  /// була на екрані.
  Future<List<PickedPhoto>> lost() async {
    if (defaultTargetPlatform != TargetPlatform.android) return const [];
    try {
      final response = await _picker.retrieveLostData();
      return await _photos(response.files ?? const []);
    } on Exception {
      return const [];
    }
  }

  /// Камера з контуром-підказкою (або без рамки, якщо контури вимкнено). Якщо власна
  /// камера недоступна — системна.
  Future<PickedPhoto?> withOutline(
    BuildContext context,
    String outline,
    String label, {
    bool vehicle = false,
  }) async {
    var unavailable = false;
    var denied = false;
    final photo = await Navigator.of(context).push<PickedPhoto>(
      MaterialPageRoute(
        builder: (_) => OutlineCameraScreen(
          outline: showOutlines() ? outline : null,
          label: label,
          vehicle: vehicle,
          onUnavailable: () => unavailable = true,
          onDenied: () => denied = true,
        ),
      ),
    );
    if (denied) throw PlatformException(code: 'camera_access_denied');
    // Користувач, що натиснув «Назад», системну камеру не просив.
    return unavailable ? await fromCamera() : photo;
  }

  /// Текст QR-коду з камери; `null` — сканування закрили.
  Future<String?> scanQr(BuildContext context) => Navigator.of(context)
      .push<String>(MaterialPageRoute(builder: (_) => const QrScanScreen()));

  /// Чим знімок не годиться як доказ; `null` — годиться.
  Future<PhotoProblem?> problem(PickedPhoto photo) =>
      PhotoQuality.judge(photo.bytes);

  Future<List<PickedPhoto>> fromGallery() async {
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return _photos(files);
  }

  /// Довільний файл квитанції з пам'яті телефона: фото або PDF.
  Future<PickedPhoto?> document() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'receipt',
          extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'pdf'],
          mimeTypes: [
            'image/jpeg',
            'image/png',
            'image/webp',
            'image/heic',
            'application/pdf',
          ],
        ),
      ],
    );
    return file == null ? null : (await _read([file])).single;
  }

  /// Прибирає тимчасові копії знімків.
  Future<void> sweep() => TempPhotos.sweep();

  Future<List<PickedPhoto>> _photos(List<XFile> files) async {
    final photos = await _read(files);
    if (!photos.every((p) => isServerPhoto(p.bytes))) {
      throw const UnsupportedPhoto();
    }
    return photos;
  }

  /// Спершу читаємо всі, тоді прибираємо: дві копії можуть мати один шлях.
  Future<List<PickedPhoto>> _read(List<XFile> files) async {
    final photos = [
      for (final file in files)
        PickedPhoto(name: file.name, bytes: await file.readAsBytes()),
    ];
    await TempPhotos.discard(files);
    return photos;
  }
}
