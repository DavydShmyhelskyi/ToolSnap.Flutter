import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../services/secure_storage.dart';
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
      create table if not exists edit_drafts(
        user_id text not null, id text not null, json text not null,
        primary key(user_id, id));
    ''');
    // Коли фото збережено: у базах попередніх версій стовпця немає.
    final columns = _db.select('pragma table_info(photos)');
    if (!columns.any((c) => c['name'] == 'saved_at')) {
      _db.execute('alter table photos add column saved_at integer');
    }
  }

  /// База в пам'яті: демо, презентація й тести ([database] — своя, з обмеженнями).
  factory LocalDatabase.inMemory([Database? database]) =>
      LocalDatabase._(database ?? sqlite3.openInMemory());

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

  static Future<String> _appPath() async =>
      '${(await getApplicationSupportDirectory()).path}/toolsnap.db';

  /// Відкриває базу застосунку.
  ///
  /// У ній черга невідправлених дій, якої на сервері ще немає, тому файл ніколи не
  /// стираємо: якщо ключ до нього загублено або вміст пошкоджено, відкладаємо його
  /// вбік і починаємо з порожнього. Решта помилок (файл зайнятий, немає місця, збій
  /// Keystore) минають самі — їх віддаємо тому, хто відкриває, щоб спробувати ще раз.
  static Future<LocalDatabase> openForApp([
    FlutterSecureStorage storage = secureStorage,
  ]) async {
    final path = await _appPath();
    var key = await storage.read(key: _keyName);
    if (key == null) {
      _setAside(path);
      final random = Random.secure();
      key = [
        for (var i = 0; i < 32; i++)
          random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
      await storage.write(key: _keyName, value: key);
    }
    try {
      return LocalDatabase.open(path, key);
    } on SqliteException catch (e) {
      final unreadable =
          e.resultCode == SqlError.SQLITE_NOTADB ||
          e.resultCode == SqlError.SQLITE_CORRUPT;
      if (!unreadable) rethrow;
      _setAside(path);
      return LocalDatabase.open(path, key);
    }
  }

  /// «Почати заново», коли база чи сховище ключів не відкриваються й після повторів.
  static Future<void> startOver() async {
    _setAside(await _appPath());
    // Зі стиранням після помилки: інакше зіпсоване сховище не дало б себе очистити.
    await const FlutterSecureStorage().deleteAll();
  }

  /// Прибирає файл бази вбік разом із журналом; відкладених раніше копій не чіпає.
  static void _setAside(String path) {
    var target = '$path.unreadable';
    for (var n = 2; File(target).existsSync(); n++) {
      target = '$path.unreadable$n';
    }
    for (final suffix in ['', '-journal', '-wal']) {
      final file = File('$path$suffix');
      if (file.existsSync()) file.renameSync('$target$suffix');
    }
  }

  final Database _db;

  void close() => _db.close();

  bool _inTransaction = false;

  /// Усе або нічого: синхронізація не лишає базу наполовину оновленою. Виклик
  /// усередині іншої транзакції стає її частиною.
  T transaction<T>(T Function() body) {
    if (_inTransaction) return body();
    _db.execute('begin');
    _inTransaction = true;
    try {
      final result = body();
      _db.execute('commit');
      return result;
    } on Object {
      _records.clear();
      _actions.clear();
      // Після деяких помилок (немає місця) SQLite скасовує транзакцію сам.
      if (!_db.autocommit) _db.execute('rollback');
      rethrow;
    } finally {
      _inTransaction = false;
    }
  }

  // ------------------------------------------------------------- записи

  /// Розібрані записи: їх читають кілька екранів на кожну зміну даних, а розбір усієї
  /// компанії щоразу помітно гальмував би. Кожен запис у базу свій розділ забуває.
  final Map<String, List<Map<String, Object?>>> _records = {};

  /// Записи розділу. Лише для читання: список спільний.
  List<Map<String, Object?>> records(String section) =>
      _records[section] ??= List.unmodifiable([
        for (final row in _db.select(
          'select json from records where section = ? order by rowid',
          [section],
        ))
          jsonDecode(row['json'] as String) as Map<String, Object?>,
      ]);

  void putRecord(String section, Map<String, Object?> record) {
    _records.remove(section);
    _db.execute(
      'insert into records(section, id, json) values(?, ?, ?) '
      'on conflict(section, id) do update set json = excluded.json',
      [section, record['id'], jsonEncode(record)],
    );
  }

  void deleteRecord(String section, String id) {
    _records.remove(section);
    _db.execute('delete from records where section = ? and id = ?', [
      section,
      id,
    ]);
  }

  void clearRecords() {
    _records.clear();
    _db.execute('delete from records');
  }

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
  List<PendingAction> actions(String userId) =>
      _actions[userId] ??= List.unmodifiable([
        for (final row in _db.select(
          'select json from outbox where user_id = ? order by seq',
          [userId],
        ))
          PendingAction.fromJson(
            jsonDecode(row['json'] as String) as Map<String, Object?>,
          ),
      ]);

  final Map<String, List<PendingAction>> _actions = {};

  void addAction(PendingAction action, [List<ActionFile> files = const []]) {
    transaction(() {
      _actions.remove(action.userId);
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

  void updateAction(PendingAction action) {
    _actions.remove(action.userId);
    _db.execute('update outbox set json = ? where id = ?', [
      jsonEncode(action.toJson()),
      action.id,
    ]);
  }

  void removeAction(String id) => transaction(() {
    _actions.clear();
    _db.execute('delete from outbox where id = ?', [id]);
    _db.execute('delete from outbox_files where action_id = ?', [id]);
  });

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

  /// Скільки байтів у файлах дії — без читання самих файлів.
  int actionBytes(String actionId) =>
      _db.select(
            'select coalesce(sum(length(bytes)), 0) as size from outbox_files '
            'where action_id = ?',
            [actionId],
          ).first['size']
          as int;

  // ----------------------------------------------------- чернетки правок

  /// Правки, які чекають підтвердження. Як і черга, переживають вихід і чекають свого
  /// користувача.
  List<Map<String, Object?>> editDrafts(String userId) => [
    for (final row in _db.select(
      'select json from edit_drafts where user_id = ? order by rowid',
      [userId],
    ))
      jsonDecode(row['json'] as String) as Map<String, Object?>,
  ];

  int editDraftCount(String userId) =>
      _db.select('select count(*) as n from edit_drafts where user_id = ?', [
            userId,
          ]).first['n']
          as int;

  void putEditDraft(String userId, Map<String, Object?> draft) => _db.execute(
    'insert into edit_drafts(user_id, id, json) values(?, ?, ?) '
    'on conflict(user_id, id) do update set json = excluded.json',
    [userId, draft['id'], jsonEncode(draft)],
  );

  void deleteEditDraft(String userId, String id) => _db.execute(
    'delete from edit_drafts where user_id = ? and id = ?',
    [userId, id],
  );

  // --------------------------------------------------------------- фото

  /// `(false, null)` — ще не запитували; `(true, null)` — фото немає.
  (bool, Uint8List?) photo(String key) {
    // Той самий об'єкт, поки його хтось показує: інакше кожне перечитування екрана
    // декодувало б зображення заново.
    if (_photos[key]?.target case final shown?) return (true, shown);
    final rows = _db.select('select bytes from photos where key = ?', [key]);
    if (rows.isEmpty) return (false, null);
    final bytes = rows.first['bytes'] as Uint8List?;
    if (bytes != null) _photos[key] = WeakReference(bytes);
    return (true, bytes);
  }

  final Map<String, WeakReference<Uint8List>> _photos = {};

  void putPhoto(String key, Uint8List? bytes) {
    _photos.remove(key);
    _db.execute(
      'insert into photos(key, bytes, saved_at) values(?, ?, ?) '
      'on conflict(key) do update set bytes = excluded.bytes, '
      'saved_at = excluded.saved_at',
      [key, bytes, DateTime.now().millisecondsSinceEpoch],
    );
  }

  void deletePhoto(String key) {
    _photos.remove(key);
    _db.execute('delete from photos where key = ?', [key]);
  }

  /// Коли фото завантажено; `null` — невідомо (попередня версія застосунку).
  DateTime? photoSavedAt(String key) {
    final rows = _db.select('select saved_at from photos where key = ?', [key]);
    final at = rows.isEmpty ? null : rows.first['saved_at'] as int?;
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Скільки місця дозволено фото, які завжди можна завантажити ще раз.
  static const cacheLimit = 60 * 1024 * 1024;

  /// Лише завантажене із сервера. Фото зйомок і форм лежать у тій самій таблиці під
  /// іншими ключами (`capture:`, `confirm:`, `damage_report:`, `form:`), їх не чіпаємо.
  static const _cached =
      "(key like 'tool:%' or key like 'vehicle:%' or key like 'damage:%')";

  /// Завантажене фото: зберігає й, коли кеш завеликий, прибирає найдавніші.
  void cachePhoto(String key, Uint8List? bytes, {int limit = cacheLimit}) {
    putPhoto(key, bytes);
    var size =
        _db
                .select(
                  'select coalesce(sum(length(bytes)), 0) as size from photos '
                  'where $_cached',
                )
                .first['size']
            as int;
    if (size <= limit) return;
    // Із запасом, щоб не прибирати на кожне нове фото.
    for (final row in _db.select(
      'select key, length(bytes) as size from photos where $_cached '
      'and bytes is not null and key <> ? order by saved_at, rowid',
      [key],
    )) {
      if (size <= limit * 3 ~/ 4) break;
      deletePhoto(row['key'] as String);
      size -= row['size'] as int;
    }
  }

  /// Повертає телефону місце від стертих фото. SQLite сам файл не зменшує.
  void compact({int threshold = 20 * 1024 * 1024}) {
    int pragma(String name) =>
        _db.select('pragma $name').first.values.first! as int;
    if (_inTransaction) return;
    if (pragma('freelist_count') * pragma('page_size') < threshold) return;
    _db.execute('vacuum');
  }

  /// Усе, крім черги: вона переживає вихід і чекає свого користувача.
  void clearCache() => transaction(() {
    _records.clear();
    _photos.clear();
    _db.execute('delete from records');
    _db.execute('delete from photos');
    _db.execute('delete from meta');
  });

  /// Повне стирання даних користувача на вимкненому пристрої. Черга інших людей із цього
  /// телефона чекає свого входу, як і раніше.
  void wipe(String userId) => transaction(() {
    _actions.clear();
    clearCache();
    _db.execute(
      'delete from outbox_files where action_id in '
      '(select id from outbox where user_id = ?)',
      [userId],
    );
    _db.execute('delete from outbox where user_id = ?', [userId]);
    _db.execute('delete from edit_drafts where user_id = ?', [userId]);
  });
}
