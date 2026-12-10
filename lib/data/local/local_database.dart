import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../sync/pending_action.dart';

/// Локальна база телефона: копія даних із сервера, черга дій і фото.
///
/// Файл зашифрований (SQLite3 Multiple Ciphers); ключ — 32 випадкові байти,
/// що лежать у захищеному сховищі пристрою (Keystore / Keychain).
class LocalDatabase {
  LocalDatabase._(this._db) {
    _db.execute('''
      create table if not exists records(
        section text not null, id text not null, json text not null,
        primary key(section, id));
      create table if not exists meta(key text primary key, value text);
      create table if not exists outbox(
        seq integer primary key autoincrement,
        id text not null unique, user_id text not null, json text not null);
      create table if not exists outbox_files(
        action_id text not null, kind text not null, name text not null,
        content_type text not null, bytes blob not null);
      create table if not exists photos(key text primary key, bytes blob);
    ''');
  }

  /// База в пам'яті — для тестів.
  factory LocalDatabase.inMemory() => LocalDatabase._(sqlite3.openInMemory());

  /// Відкриває зашифрований файл [path] ключем [key].
  factory LocalDatabase.open(String path, String key) {
    final db = sqlite3.open(path);
    try {
      db.execute("pragma key = \"x'$key'\"");
      // Без шифрувального збирання SQLite ключ мовчки ігнорувався б.
      if (db.select('pragma cipher').isEmpty) {
        throw StateError('SQLite без шифрування');
      }
      db.select('select count(*) from sqlite_master');
    } on Object {
      db.close();
      rethrow;
    }
    return LocalDatabase._(db);
  }

  static const _keyName = 'local_db_key';

  /// Відкриває базу застосунку. Якщо файл не відкривається наявним ключем
  /// (ключ загублено), починаємо з порожньої: дані є на сервері.
  static Future<LocalDatabase> openForApp([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) async {
    var key = await storage.read(key: _keyName);
    if (key == null) {
      final random = Random.secure();
      key = [
        for (var i = 0; i < 32; i++)
          random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
      await storage.write(key: _keyName, value: key);
    }
    final directory = await getApplicationSupportDirectory();
    final path = '${directory.path}/toolsnap.db';
    try {
      return LocalDatabase.open(path, key);
    } on SqliteException {
      await File(path).delete();
      return LocalDatabase.open(path, key);
    }
  }

  final Database _db;

  void close() => _db.close();

  /// Усе або нічого: синхронізація не лишає базу наполовину оновленою.
  void transaction(void Function() body) {
    _db.execute('begin');
    try {
      body();
      _db.execute('commit');
    } on Object {
      _db.execute('rollback');
      rethrow;
    }
  }

  // ------------------------------------------------------------- записи

  List<Map<String, Object?>> records(String section) => [
    for (final row in _db.select(
      'select json from records where section = ? order by rowid',
      [section],
    ))
      jsonDecode(row['json'] as String) as Map<String, Object?>,
  ];

  void putRecord(String section, Map<String, Object?> record) => _db.execute(
    'insert into records(section, id, json) values(?, ?, ?) '
    'on conflict(section, id) do update set json = excluded.json',
    [section, record['id'], jsonEncode(record)],
  );

  void deleteRecord(String section, String id) => _db.execute(
    'delete from records where section = ? and id = ?',
    [section, id],
  );

  void clearRecords() => _db.execute('delete from records');

  // -------------------------------------------------------------- мітки

  String? meta(String key) {
    final rows = _db.select('select value from meta where key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  void setMeta(String key, String? value) {
    if (value == null) {
      _db.execute('delete from meta where key = ?', [key]);
    } else {
      _db.execute(
        'insert into meta(key, value) values(?, ?) '
        'on conflict(key) do update set value = excluded.value',
        [key, value],
      );
    }
  }

  // -------------------------------------------------------------- черга

  /// Дії користувача в порядку виконання (без вмісту файлів).
  List<PendingAction> actions(String userId) => [
    for (final row in _db.select(
      'select json from outbox where user_id = ? order by seq',
      [userId],
    ))
      PendingAction.fromJson(
        jsonDecode(row['json'] as String) as Map<String, Object?>,
      ),
  ];

  void addAction(PendingAction action, [List<ActionFile> files = const []]) {
    transaction(() {
      _db.execute('insert into outbox(id, user_id, json) values(?, ?, ?)', [
        action.id,
        action.userId,
        jsonEncode(action.toJson()),
      ]);
      for (final file in files) {
        _db.execute(
          'insert into outbox_files(action_id, kind, name, content_type, bytes)'
          ' values(?, ?, ?, ?, ?)',
          [action.id, file.kind, file.name, file.contentType, file.bytes],
        );
      }
    });
  }

  void updateAction(PendingAction action) => _db.execute(
    'update outbox set json = ? where id = ?',
    [jsonEncode(action.toJson()), action.id],
  );

  void removeAction(String id) {
    _db.execute('delete from outbox where id = ?', [id]);
    _db.execute('delete from outbox_files where action_id = ?', [id]);
  }

  List<ActionFile> actionFiles(String actionId) => [
    for (final row in _db.select(
      'select kind, name, content_type, bytes from outbox_files '
      'where action_id = ? order by rowid',
      [actionId],
    ))
      ActionFile(
        kind: row['kind'] as String,
        name: row['name'] as String,
        contentType: row['content_type'] as String,
        bytes: row['bytes'] as Uint8List,
      ),
  ];

  // --------------------------------------------------------------- фото

  /// `(false, null)` — ще не запитували; `(true, null)` — фото немає.
  (bool, Uint8List?) photo(String key) {
    final rows = _db.select('select bytes from photos where key = ?', [key]);
    if (rows.isEmpty) return (false, null);
    return (true, rows.first['bytes'] as Uint8List?);
  }

  void putPhoto(String key, Uint8List? bytes) => _db.execute(
    'insert into photos(key, bytes) values(?, ?) '
    'on conflict(key) do update set bytes = excluded.bytes',
    [key, bytes],
  );

  /// Усе, крім черги: вона переживає вихід і чекає свого користувача.
  void clearCache() => transaction(() {
    _db.execute('delete from records');
    _db.execute('delete from photos');
    _db.execute('delete from meta');
  });

  /// Повне стирання вимкненого пристрою.
  void wipe() => transaction(() {
    for (final table in [
      'records',
      'photos',
      'meta',
      'outbox',
      'outbox_files',
    ]) {
      _db.execute('delete from $table');
    }
  });
}
