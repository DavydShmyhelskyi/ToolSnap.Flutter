import 'package:file_selector/file_selector.dart' show XTypeGroup, openFile;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../ui/core/outline_camera.dart';
import '../../ui/qr/qr_scan_screen.dart';
import '../models/detection_models.dart';
import 'photo_quality.dart';
import 'photo_resize.dart';

/// Чому не вдалося отримати координати.
enum LocationFailure { serviceDisabled, permissionDenied, unavailable }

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

/// Камера та галерея. Фото зменшуємо на пристрої: сервер зображень не обробляє, а лише
/// перевіряє формат (JPEG, PNG, WebP) і розмір (до 10 МБ).
class PhotoPickerService {
  PhotoPickerService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  static const _maxSide = photoMaxSide * 1.0;
  static const _quality = photoQuality;

  final ImagePicker _picker;

  Future<PickedPhoto?> fromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return file == null ? null : _read(file);
  }

  /// Камера з контуром-підказкою. Якщо власна камера недоступна — системна.
  Future<PickedPhoto?> withOutline(
    BuildContext context,
    String outline,
    String label, {
    bool vehicle = false,
  }) async {
    var unavailable = false;
    final photo = await Navigator.of(context).push<PickedPhoto>(
      MaterialPageRoute(
        builder: (_) => OutlineCameraScreen(
          outline: outline,
          label: label,
          vehicle: vehicle,
          onUnavailable: () => unavailable = true,
        ),
      ),
    );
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
    return [for (final file in files) await _read(file)];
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
    return file == null ? null : _read(file);
  }

  Future<PickedPhoto> _read(XFile file) async =>
      PickedPhoto(name: file.name, bytes: await file.readAsBytes());
}
