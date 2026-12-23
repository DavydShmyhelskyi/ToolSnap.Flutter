import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';

void main() {
  late Directory directory;
  late String path;
  final key = 'a1' * 32;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('toolsnap_db');
    path = '${directory.path}/toolsnap.db';
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('файл на диску зашифрований і читається лише своїм ключем', () {
    LocalDatabase.open(path, key)
      ..putRecord('users', {'id': 'u1', 'fullName': 'Секретне Прізвище'})
      ..close();

    final raw = String.fromCharCodes(File(path).readAsBytesSync());
    expect(raw.startsWith('SQLite format 3'), isFalse);
    expect(raw.contains('fullName'), isFalse);
    expect(
      () => LocalDatabase.open(path, 'b2' * 32),
      throwsA(isA<SqliteException>()),
    );

    final again = LocalDatabase.open(path, key);
    expect(again.records('users').single['id'], 'u1');
    again.close();
  });

  test(
    'черга з файлами переживає перевідкриття; стирання кешу її не чіпає',
    () {
      final action = PendingAction(
        id: newUuid(),
        userId: 'me',
        type: ActionType.fuelAdd,
        occurredAt: DateTime.utc(2026, 12, 1, 10),
        data: const {'liters': 4.5},
        label: 'Заправка',
      );
      LocalDatabase.open(path, key)
        ..addAction(action, [
          ActionFile(
            kind: ActionFile.receipt,
            name: 'r.jpg',
            contentType: 'image/jpeg',
            bytes: File(Platform.resolvedExecutable)
                .readAsBytesSync()
                .sublist(0, 1024),
          ),
        ])
        ..putRecord('tools', {'id': 't1'})
        ..close();

      final database = LocalDatabase.open(path, key)..clearCache();

      expect(database.records('tools'), isEmpty);
      final stored = database.actions('me').single;
      expect(stored.id, action.id);
      expect(stored.data, {'liters': 4.5});
      expect(database.actionFiles(action.id).single.bytes, hasLength(1024));
      expect(database.actions('someone else'), isEmpty);

      database.wipe('someone else');
      expect(database.actionFiles(action.id), hasLength(1));

      database.wipe('me');
      expect(database.actions('me'), isEmpty);
      expect(database.actionFiles(action.id), isEmpty);
      database.close();
    },
  );

  test('ідентифікатор дії — UUID версії 4', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final ids = {for (var i = 0; i < 100; i++) newUuid()};
    expect(ids, hasLength(100));
    expect(ids.every(pattern.hasMatch), isTrue);
  });
}
