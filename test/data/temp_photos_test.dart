import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/services/photo_resize.dart';
import 'package:toolsnap_mobile/data/services/temp_photos.dart';

void main() {
  test('прибирає лише копії знімків, решту кешу не чіпає', () async {
    final cache = Directory.systemTemp.createTempSync('toolsnap_cache');
    addTearDown(() => cache.deleteSync(recursive: true));
    const uuid = '0f8fad5b-d9cb-469f-a165-70867728950e';
    for (final name in [
      'CAP123.jpg',
      'scaled_photo.png',
      '$uuid.jpg',
      '${uuid}4567.jpg',
      '$uuid/original.jpg',
      'fm_cache/tile.png',
      'notes.jpg',
    ]) {
      File('${cache.path}/$name')
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
    }

    await TempPhotos.sweep(cache);

    expect(
      {
        for (final e in cache.listSync())
          e.uri.pathSegments.lastWhere((s) => s.isNotEmpty),
      },
      {'fm_cache', 'notes.jpg'},
    );
  });

  test('фото для сервера впізнаємо за вмістом', () {
    Uint8List bytes(List<int> start) => Uint8List.fromList([...start, 0, 0, 0]);
    expect(isServerPhoto(bytes([0xFF, 0xD8, 0xFF])), isTrue);
    expect(isServerPhoto(bytes([0x89, 0x50, 0x4E, 0x47])), isTrue);
    expect(isServerPhoto(bytes('RIFF0000WEBP'.codeUnits)), isTrue);
    expect(isServerPhoto(bytes('0000ftypheic'.codeUnits)), isFalse);
    expect(isServerPhoto(Uint8List(0)), isFalse);
  });
}
