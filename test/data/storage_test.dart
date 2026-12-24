import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/tool_repository.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';

import '../fakes.dart';
import 'sync_rig.dart';

/// Місце на телефоні: кеш фото обмежено, а чергу й незавершені зйомки не зачеплено.
void main() {
  Uint8List photo(int kilobytes) => Uint8List(kilobytes * 1024)..[0] = 1;

  test('завеликий кеш прибирає найдавніше завантажене, чужого не чіпає', () {
    final database = LocalDatabase.inMemory();
    const drafts = ['capture:take:0', 'confirm:take:photos:0', 'form:fuel:v:1'];
    for (final key in drafts) {
      database.putPhoto(key, photo(500));
    }
    database.addAction(
      PendingAction(
        id: 'a',
        userId: meId,
        type: ActionType.toolReturn,
        occurredAt: DateTime.now(),
        data: const {},
        label: 'a',
      ),
      [
        ActionFile(
          kind: ActionFile.photo,
          name: 'p.jpg',
          contentType: 'image/jpeg',
          bytes: photo(500),
        ),
      ],
    );

    for (var i = 0; i < 12; i++) {
      database.cachePhoto('tool:$i', photo(100), limit: 1000 * 1024);
    }

    final kept = [
      for (var i = 0; i < 12; i++)
        if (database.photo('tool:$i').$2 != null) i,
    ];
    expect(kept.length, inInclusiveRange(7, 10));
    expect(kept.last, 11);
    expect(kept, isNot(contains(0)));
    for (final key in drafts) {
      expect(database.photo(key).$2, isNotNull, reason: key);
    }
    expect(database.actionFiles('a').single.bytes, hasLength(500 * 1024));
  });

  test('база попередньої версії відкривається з чергою й фото', () {
    final directory = Directory.systemTemp.createTempSync('toolsnap_old');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/toolsnap.db';
    final key = 'a1' * 32;
    // Схема версії f57c061.
    sqlite3.open(path)
      ..execute("pragma key = \"x'$key'\"")
      ..execute('''
        create table records(section text not null, id text not null,
          json text not null, primary key(section, id));
        create table meta(key text primary key, value text);
        create table outbox(seq integer primary key autoincrement,
          id text not null unique, user_id text not null, json text not null);
        create table outbox_files(action_id text not null, kind text not null,
          name text not null, content_type text not null, bytes blob not null);
        create table photos(key text primary key, bytes blob);
        insert into photos values('capture:take:0', x'0102');
        insert into outbox(id, user_id, json) values('a', 'me',
          '{"id":"a","userId":"me","type":"tool.return",' ||
          '"occurredAt":"2026-12-01T10:00:00Z","data":{},"label":"x"}');
        insert into outbox_files values('a', 'photo', 'p.jpg', 'image/jpeg',
          x'0304');
      ''')
      ..close();

    final database = LocalDatabase.open(path, key);

    expect(database.actions('me').single.id, 'a');
    expect(database.actionFiles('a').single.bytes, [3, 4]);
    expect(database.photo('capture:take:0').$2, [1, 2]);
    database
      ..cachePhoto('tool:1', photo(1))
      ..close();
  });

  test('після стирання фото файл бази меншає', () {
    final directory = Directory.systemTemp.createTempSync('toolsnap_size');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/toolsnap.db';
    final database = LocalDatabase.open(path, 'a1' * 32)
      ..putPhoto('tool:1', photo(3000))
      ..putRecord('tools', {'id': 't'});
    final before = File(path).lengthSync();

    database
      ..deletePhoto('tool:1')
      ..compact(threshold: 1024 * 1024);

    expect(File(path).lengthSync(), lessThan(before ~/ 10));
    expect(database.records('tools').single['id'], 't');
    database.close();
  });

  test('скасована транзакція не лишає розібраних записів', () {
    final database = LocalDatabase.inMemory()..putRecord('tools', {'id': 'a'});
    expect(
      () => database.transaction(() {
        database.putRecord('tools', {'id': 'b'});
        expect(database.records('tools'), hasLength(2));
        throw StateError('збій');
      }),
      throwsStateError,
    );
    expect(database.records('tools').single['id'], 'a');
  });

  test(
    'замінене на сервері фото оновлюється, без зв\'язку лишається старе',
    () async {
      var offline = false;
      var calls = 0;
      final raw = sqlite3.openInMemory();
      final rig = await syncRig(
        raw: raw,
        MockClient((_) async {
          calls++;
          if (offline) throw http.ClientException('немає мережі');
          return jsonResponse({'fileName': 'f.jpg', 'content': 'AgI='});
        }),
      );
      final tools = ToolRepository(api: rig.api, store: rig.store);
      // Збережено попередньою версією: коли саме — невідомо.
      rig.db.putPhoto('tool:t', Uint8List.fromList([1]));
      raw.execute('update photos set saved_at = null');

      offline = true;
      expect(await tools.frontPhoto('t'), [1]);
      offline = false;
      expect(await tools.frontPhoto('t'), [2, 2]);
      final settled = calls;
      expect(await tools.frontPhoto('t'), [2, 2]);
      expect(calls, settled);
    },
  );
}
