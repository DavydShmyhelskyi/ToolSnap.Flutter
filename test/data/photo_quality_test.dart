import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/services/photo_quality.dart';
import 'package:toolsnap_mobile/ui/core/evidence.dart';

import '../fakes.dart';

Uint8List rgba(int width, int height, int Function(int x, int y) gray) {
  final bytes = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final v = gray(x, y);
      bytes.setAll(i, [v, v, v, 255]);
    }
  }
  return bytes;
}

void main() {
  test('темний, розмитий і добрий знімок', () {
    expect(
      PhotoQuality.measure(rgba(64, 64, (x, y) => 10), 64, 64),
      PhotoProblem.dark,
    );
    expect(
      PhotoQuality.measure(rgba(64, 64, (x, y) => 128), 64, 64),
      PhotoProblem.blurry,
    );
    expect(
      PhotoQuality.measure(
        rgba(64, 64, (x, y) => (x ~/ 4 + y ~/ 4).isEven ? 40 : 220),
        64,
        64,
      ),
      isNull,
    );
  });

  test('після трьох невдалих спроб знімок проходить з позначкою', () async {
    final picker = FakePhotoPickerService()
      ..photoProblem = PhotoProblem.blurry;
    final gate = PhotoGate();

    for (var i = 0; i < 3; i++) {
      final shot = await gate.shoot(picker);
      expect(shot.photo, isNull);
      expect(shot.message, isNotNull);
    }
    final accepted = await gate.shoot(picker);

    expect(accepted.photo!.lowQuality, isTrue);
  });
}
