import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Найбільша сторона й якість фото: однакові для власної й системної камери.
const photoMaxSide = 1600;
const photoQuality = 85;

/// Чи прийме таке фото сервер: він дивиться на вміст, а не на назву файлу.
bool isServerPhoto(Uint8List bytes) {
  bool starts(List<int> signature, [int at = 0]) =>
      bytes.length >= at + signature.length &&
      listEquals(bytes.sublist(at, at + signature.length), signature);
  return bytes.length <= 10 * 1024 * 1024 &&
      (starts([0xFF, 0xD8, 0xFF]) ||
          starts([0x89, 0x50, 0x4E, 0x47]) ||
          (starts([0x52, 0x49, 0x46, 0x46]) &&
              starts([0x57, 0x45, 0x42, 0x50], 8)));
}

/// Зменшує знімок власної камери так само, як системна. Поворот із EXIF
/// застосовується до пікселів. Не вдалося прочитати — лишається оригінал.
Future<Uint8List> shrinkPhoto(Uint8List bytes) => compute(_shrink, bytes);

Uint8List _shrink(Uint8List bytes) {
  try {
    final decoded = img.decodeJpg(bytes);
    if (decoded == null) return bytes;
    if (decoded.width <= photoMaxSide && decoded.height <= photoMaxSide) {
      return bytes;
    }
    final upright = img.bakeOrientation(decoded);
    final wide = upright.width >= upright.height;
    final small = img.copyResize(
      upright,
      width: wide ? photoMaxSide : null,
      height: wide ? null : photoMaxSide,
      interpolation: img.Interpolation.average,
    );
    return img.encodeJpg(small, quality: photoQuality);
  } on Object {
    return bytes;
  }
}
