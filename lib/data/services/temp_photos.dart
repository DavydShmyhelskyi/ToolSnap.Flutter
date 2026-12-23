import 'dart:io';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Тимчасові копії, які камера, галерея й вибір файлів лишають у кеші. Самі вони їх не
/// прибирають: знімки лежали б там незашифрованими навіть після виходу з облікового запису.
abstract final class TempPhotos {
  static const _uuid =
      r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}';

  /// Лише імена, які дають плагіни: `CAP…jpg`, `scaled_…`, `<uuid>…jpg` і теки `<uuid>`.
  static final _ours = RegExp('^(CAP.*\\.jpg|scaled_.*|$_uuid(.*\\.jpg)?)\$');

  /// Знімок прочитано — файл більше не потрібен.
  static Future<void> discard(Iterable<XFile> files) async {
    for (final file in files) {
      try {
        await File(file.path).delete();
      } on Exception {
        // Файлу вже немає або він не наш: знімок однаково прочитано.
      }
    }
  }

  /// Прибирає все, що лишилося від попередніх запусків.
  static Future<void> sweep([Directory? cache]) async {
    try {
      final directory = cache ?? await getTemporaryDirectory();
      await for (final entry in directory.list(followLinks: false)) {
        final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
        if (_ours.hasMatch(name)) await entry.delete(recursive: true);
      }
    } on Exception catch (e) {
      debugPrint('Кеш фото не прибрано: ${e.runtimeType}');
    }
  }
}
