import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../local/local_database.dart';
import '../models/detection_models.dart';
import '../sync/pending_action.dart' show newUuid;

/// Знімок форми: [slot] — для чого він («front», «receipt»).
typedef DraftPhoto = ({String slot, PickedPhoto photo});

/// Незавершені форми з фото. Лежать у зашифрованій базі, тож переживають блокування PIN,
/// закриття застосунку й випадковий вихід з екрана; стираються, коли дія вже в черзі або
/// людина сама натиснула «Скасувати». Вихід з облікового запису стирає їх з іншими даними.
class FormDraftStore {
  FormDraftStore({required this._database, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final LocalDatabase Function() _database;
  final DateTime Function() _clock;

  /// Звіт чи чек дописують і наступного дня.
  static const lifetime = Duration(days: 3);

  /// Докази стану техніки старшими не бувають — як і фото інструмента.
  static const evidenceLifetime = Duration(minutes: 30);

  static const _activeKey = 'form:active';

  Map<String, Object?>? _read(String key) {
    final raw = _database().meta(key);
    return raw == null ? null : jsonDecode(raw) as Map<String, Object?>;
  }

  bool _fresh(Map<String, Object?> saved, Duration limit) =>
      _clock().difference(DateTime.parse(saved['savedAt']! as String)) <= limit;

  String get _now => _clock().toUtc().toIso8601String();

  /// Екран із незавершеною формою, на який повернутися після PIN чи нового запуску.
  String? get activeRoute {
    final active = _read(_activeKey);
    return active != null && _fresh(active, evidenceLifetime)
        ? active['route']! as String
        : null;
  }

  /// Форма чекає на знімок системної камери: його просили, а відповіді не було.
  bool get expecting {
    final active = _read(_activeKey);
    return active?['slot'] != null && _fresh(active!, evidenceLifetime);
  }

  /// Шукає знімок, зроблений, поки Android закрив застосунок. Система віддає його вже
  /// після запуску, тому питаємо кілька разів.
  Future<void> recover(
    Future<List<PickedPhoto>> Function() lost, {
    Future<void> Function(Duration)? delay,
  }) async {
    for (final pause in const [0, 1, 2, 4]) {
      if (!expecting) return;
      await (delay ?? Future<void>.delayed)(Duration(seconds: pause));
      final photos = await lost();
      if (photos.isEmpty) continue;
      addLost(photos);
      return;
    }
  }

  /// Форми, які зараз на екрані.
  final Map<String, FormDraft> _open = {};

  /// Знімки системної камери, що зробили, поки Android закрив застосунок: кладемо їх у
  /// форму, яка просила фото. [single] у формі — новий знімок замінює попередній.
  void addLost(List<PickedPhoto> photos) {
    final active = _read(_activeKey);
    if (active == null || photos.isEmpty) return;
    final slot = active['slot'] as String?;
    if (slot == null) return;
    final key = active['key']! as String;
    final draft =
        _open[key] ??
        FormDraft._(
          this,
          key,
          route: active['route']! as String,
          lifetime: lifetime,
        );
    final single = active['single']! as bool;
    draft.setPhotos([
      if (!single) ...draft.photos,
      for (final photo in single ? photos.take(1) : photos)
        (slot: slot, photo: photo),
    ]);
    draft.onRecovered?.call();
  }

  /// Форма [key]; [route] — екран, з якого її відкривають. [fields] — теперішні значення
  /// полів: їх записуємо разом із фото, при згортанні й закритті екрана.
  FormDraft open(
    String key, {
    required String route,
    required Map<String, Object?> Function() fields,
    Duration lifetime = lifetime,
  }) =>
      _open[key] = FormDraft._(this, key, route: route, lifetime: lifetime)
        .._watch(fields);
}

class FormDraft {
  FormDraft._(
    this._store,
    this.key, {
    required this.route,
    required Duration lifetime,
  }) : _base = _store._database() {
    final saved = _store._read('form:$key');
    if (saved == null) return;
    final entries = (saved['photos']! as List<Object?>)
        .cast<Map<String, Object?>>();
    if (!_store._fresh(saved, lifetime)) {
      _erase([for (final entry in entries) entry['key']! as String]);
      return;
    }
    restored = saved['fields']! as Map<String, Object?>;
    for (final entry in entries) {
      final bytes = _base.photo(entry['key']! as String).$2;
      if (bytes == null) continue;
      final photo = PickedPhoto(
        name: entry['name']! as String,
        bytes: bytes,
        lowQuality: entry['lowQuality']! as bool,
      );
      photos.add((slot: entry['slot']! as String, photo: photo));
      _keys[photo] = entry['key']! as String;
    }
  }

  final FormDraftStore _store;
  final String key;
  final String route;

  /// База, у якій форму відкрито: після виходу з презентації туди вже не пишемо.
  final LocalDatabase _base;

  /// Поля незавершеної форми; `null` — починаємо з чистої.
  Map<String, Object?>? restored;

  List<DraftPhoto> photos = [];
  Map<PickedPhoto, String> _keys = Map.identity();

  Map<String, Object?> Function()? _fields;
  String? _initial;
  AppLifecycleListener? _lifecycle;

  /// До відкритої форми додався знімок, зроблений перед перезапуском застосунку.
  void Function()? onRecovered;
  bool _finished = false;

  void _watch(Map<String, Object?> Function() fields) {
    _fields = fields;
    void save() => this.save(passing: true);
    _lifecycle = AppLifecycleListener(onInactive: save, onPause: save);
  }

  /// Викликати, коли поля вже заповнено: від цього стану рахуємо, чи є що зберігати.
  void ready() => _initial = jsonEncode(_fields!());

  bool get _empty =>
      photos.isEmpty && (_fields == null || jsonEncode(_fields!()) == _initial);

  void setPhotos(List<DraftPhoto> value) {
    photos = value;
    _expected = null;
    save();
  }

  /// Перед системною камерою чи галереєю: якщо Android тим часом закриє застосунок,
  /// знімок знайде цю форму.
  void expectPhoto(String slot, {bool single = false}) {
    _expected = (slot, single);
    save(force: true);
  }

  /// Чого чекаємо від системної камери. Пишемо щоразу: коли вона відкривається,
  /// застосунок згортається й чернетка зберігається ще раз.
  (String slot, bool single)? _expected;

  void _activate() => _base.setMeta(
    FormDraftStore._activeKey,
    jsonEncode({
      'key': key,
      'route': route,
      'slot': _expected?.$1,
      'single': _expected?.$2 ?? false,
      'savedAt': _store._now,
    }),
  );

  /// [passing] — застосунок лише згортається: форма, що чекає на системну камеру, лишається
  /// головною, навіть якщо відкрито ще одну.
  void save({bool force = false, bool passing = false}) {
    if (_finished || (!force && _empty && restored == null)) return;
    _guard(() {
      // Своя копія: якщо запис не вміститься, у базі лишиться попереднє, і ключі теж.
      final keys = Map<PickedPhoto, String>.identity()..addAll(_keys);
      _base.transaction(() {
        final kept = Set<PickedPhoto>.identity()
          ..addAll([for (final p in photos) p.photo]);
        for (final gone in [...keys.keys.where((p) => !kept.contains(p))]) {
          _base.deletePhoto(keys.remove(gone)!);
        }
        for (final (slot: _, :photo) in photos) {
          keys.putIfAbsent(photo, () {
            final id = 'form:$key:${newUuid()}';
            _base.putPhoto(id, photo.bytes);
            return id;
          });
        }
        _base.setMeta(
          'form:$key',
          jsonEncode({
            'savedAt': _store._now,
            'fields': _fields?.call() ?? restored ?? const {},
            'photos': [
              for (final (:slot, :photo) in photos)
                {
                  'slot': slot,
                  'key': keys[photo],
                  'name': photo.name,
                  'lowQuality': photo.lowQuality,
                },
            ],
          }),
        );
        final active = _store._read(FormDraftStore._activeKey);
        final otherWaits =
            passing && active?['slot'] != null && active?['key'] != key;
        if (!otherWaits) _activate();
      });
      _keys = keys;
    });
  }

  /// Чернетка — запасна копія: не вдалося записати, форма на екрані лишається робочою.
  void _guard(void Function() write) {
    if (!identical(_base, _store._database())) return;
    try {
      write();
    } on SqliteException catch (e) {
      debugPrint('Чернетка форми: код SQLite ${e.resultCode}');
    }
  }

  void _erase(Iterable<String> photoKeys) => _base.transaction(() {
    photoKeys.forEach(_base.deletePhoto);
    _base.setMeta('form:$key', null);
    _deactivate();
  });

  void _deactivate() {
    if (_store._read(FormDraftStore._activeKey)?['key'] == key) {
      _base.setMeta(FormDraftStore._activeKey, null);
    }
  }

  /// Дію записано в чергу або форму скасовано: чернетка більше не потрібна.
  void finish() {
    if (!identical(_base, _store._database())) return;
    _erase(_keys.values);
    _keys.clear();
    _finished = true;
    // Форму закрило блокування посеред відправлення, а людина встигла відкрити її знову.
    final again = _store._open[key];
    if (again != null && !identical(again, this)) again._forget();
  }

  /// Те, що у формі зараз, уже відправлено: зберігати є що лише після нових змін.
  void _forget() {
    restored = null;
    _keys.clear();
    if (_fields != null) ready();
  }

  /// Дію одразу відхилено, форма лишилася на екрані.
  void reopen() {
    _finished = false;
    save();
  }

  /// Екран закрито. [locked] — застосунок заблоковано: після PIN повернемося сюди ж.
  void dispose({required bool locked}) {
    _lifecycle?.dispose();
    onRecovered = null;
    if (identical(_store._open[key], this)) _store._open.remove(key);
    save();
    if (!locked && !_finished) _guard(_deactivate);
    // Знімок із камери може прийти вже після закриття екрана: тоді беремо останні поля.
    final last = _fields?.call();
    if (last != null) _fields = () => last;
  }
}
