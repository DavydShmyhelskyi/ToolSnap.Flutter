import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Найбільша сторона й якість фото: однакові для власної й системної камери.
const photoMaxSide = 1600;
const photoQuality = 85;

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
