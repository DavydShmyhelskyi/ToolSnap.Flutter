import 'dart:typed_data';
import 'dart:ui' as ui;

/// Чому знімок не годиться як доказ.
enum PhotoProblem { small, dark, blurry }

/// Перевірка на телефоні: чи не замалий, не темний і не розмитий знімок.
/// Не вдалося прочитати зображення — судити нема про що, пропускаємо.
class PhotoQuality {
  static const minSide = 600;
  static const minBrightness = 40.0;

  /// Дисперсія лапласіана на зменшеній сірій копії: нижче — знімок розмитий.
  static const minSharpness = 40.0;

  static const _sample = 256;

  static Future<PhotoProblem?> judge(Uint8List bytes) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final width = descriptor.width;
      final height = descriptor.height;
      if (width < minSide && height < minSide) return PhotoProblem.small;

      final codec = await descriptor.instantiateCodec(
        targetWidth: width >= height ? _sample : null,
        targetHeight: width >= height ? null : _sample,
      );
      final image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      return measure(data.buffer.asUint8List(), image.width, image.height);
    } on Exception {
      return null;
    }
  }

  /// Яскравість і різкість за пікселями RGBA.
  static PhotoProblem? measure(Uint8List rgba, int width, int height) {
    final gray = Float64List(width * height);
    var sum = 0.0;
    for (var i = 0; i < gray.length; i++) {
      final p = i * 4;
      gray[i] = 0.299 * rgba[p] + 0.587 * rgba[p + 1] + 0.114 * rgba[p + 2];
      sum += gray[i];
    }
    if (sum / gray.length < minBrightness) return PhotoProblem.dark;

    var total = 0.0;
    var squares = 0.0;
    var count = 0;
    for (var y = 1; y < height - 1; y++) {
      for (var x = 1; x < width - 1; x++) {
        final i = y * width + x;
        final value =
            4 * gray[i] -
            gray[i - 1] -
            gray[i + 1] -
            gray[i - width] -
            gray[i + width];
        total += value;
        squares += value * value;
        count++;
      }
    }
    if (count == 0) return null;
    final mean = total / count;
    return squares / count - mean * mean < minSharpness
        ? PhotoProblem.blurry
        : null;
  }
}
