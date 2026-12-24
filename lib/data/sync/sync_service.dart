import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/off_thread.dart';
import '../../utils/result.dart';
import '../demo/demo_data.dart';
import '../repositories/subscription_repository.dart';
import '../repositories/auth_repository.dart';
import '../services/api_client.dart';
import 'local_store.dart';
import 'pending_action.dart';

/// Відправляє чергу дій і забирає зміни одним запитом `POST sync`.
///
/// Запускається при вході, після дії, коли з'явилася мережа, за push і вручну.
/// Постійного опитування немає.
class SyncService extends ChangeNotifier {
  SyncService({
    required this._api,
    required this._auth,
    required this._store,
    required this._subscription,
  }) {
    _store.loadFirst = () async {
      final done = await sync();
      return done ? null : _error ?? S.noConnection;
    };
  }

  /// Не більше стільки дій і байтів файлів в одному запиті.
  static const _batchActions = 10;
  static const _batchBytes = 8 * 1024 * 1024;

  final ApiClient _api;
  final AuthRepository _auth;
  final LocalStore _store;
  final SubscriptionRepository _subscription;

  Future<bool>? _running;
  bool _again = false;

  /// Відмови демо за номером дії: у пісочниці їх теж видно одразу.
  final Map<String, String> _demoFailures = {};

  bool get syncing => _running != null;

  /// Остання спроба не дісталася сервера.
  bool _offline = false;
  bool get offline => _offline;

  String? _error;

  DateTime? _lastSyncAt;
  DateTime? get lastSyncAt => _lastSyncAt;

  /// Синхронізує. Виклик під час синхронізації запускає ще один прохід після
  /// неї — щойно додана дія не чекатиме наступної нагоди.
  Future<bool> sync() {
    // Розробнику застосунку дані компаній закриті (сервер — 403): синхронізувати нічого.
    if (_auth.user?.isDeveloper ?? false) return Future.value(true);
    if (_running case final running?) {
      _again = true;
      return running;
    }
    final run = _run().whenComplete(() {
      _running = null;
      notifyListeners();
    });
    _running = run;
    // Перше читання даних буває з initState — під час побудови не можна.
    scheduleMicrotask(notifyListeners);
    return run;
  }

  Future<bool> _run() async {
    bool done;
    bool switched;
    do {
      _again = false;
      final (session, database) = (_api.session, _store.database);
      done = await _once();
      // Поки чекали, увійшов інший користувач або ввімкнули чи вимкнули презентацію:
      // запит на синхронізацію, що надійшов тим часом, стосується вже нових даних.
      switched =
          _api.session != session || !identical(_store.database, database);
    } while (_again && (done || switched));
    _scheduleRetry();
    return done;
  }

  // ------------------------------------------------------------- повтори

  /// Паузи між повторами, поки в черзі щось лишається.
  static const _retryPauses = [
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 15),
  ];

  Timer? _retry;
  int _failures = 0;
  bool _paused = false;

  /// Мережа могла не зникати (збій сервера, слабкий зв'язок), тож події «з'явилася мережа»
  /// не буде. Поки застосунок на екрані й черга не порожня, пробуємо ще, щоразу рідше.
  void _scheduleRetry() {
    _retry?.cancel();
    _retry = null;
    if (_store.demo || _auth.user == null || _store.pendingCount == 0) {
      _failures = 0;
      return;
    }
    if (_paused) return;
    final pause = _failures < _retryPauses.length
        ? _retryPauses[_failures]
        : _retryPauses.last;
    _failures++;
    _retry = Timer(pause, () => unawaited(sync()));
  }

  /// Застосунок згорнуто: у фоні повторів немає.
  void pause() {
    _paused = true;
    _retry?.cancel();
    _retry = null;
  }

  /// Застосунок знову на екрані. [stale] — дані давно не оновлювали.
  void resume({required bool stale}) {
    _paused = false;
    _failures = 0;
    if (stale || _store.pendingCount > 0) unawaited(sync());
  }

  @override
  void dispose() {
    pause();
    super.dispose();
  }

  /// Попередній пакет не встиг відправитися: далі по одній дії, доки черга не спорожніє.
  bool _slow = false;

  /// Скільки разів поспіль обірвався пакет із кількох дій.
  int _drops = 0;

  /// На повільному зв'язку великі фото йдуть довго: 25 КБ/с — гірше за поганий 3G.
  static Duration _timeoutFor(int bytes) =>
      ApiClient.longTimeout + Duration(seconds: bytes ~/ 25000);

  Future<bool> _once() async {
    final user = _auth.user;
    if (user == null || user.mustChangePassword || _auth.leaving) return false;
    // Демо живе лише на телефоні: дії виконуються на місці, мережі немає.
    if (_store.demo) {
      final failures = DemoData.run(_store.database, _store.actions);
      for (final entry in failures.entries) {
        _demoFailures[entry.key] = entry.value;
      }
      _store.changed();
      _lastSyncAt = DateTime.now();
      return true;
    }
    final database = _store.database;
    final session = _api.session;
    bool switched() =>
        _auth.user?.id != user.id ||
        _auth.leaving ||
        _api.session != session ||
        !identical(_store.database, database);

    // Сервер відкинув увесь пакет: шлемо по одній, щоб знайти винну дію.
    var single = false;
    // Дії, які в цьому проході більше не шлемо.
    final skipped = <String>{};
    final refused = <PendingAction, String>{};

    try {
      _store.bindTo(user.id);
      while (true) {
        final (batch, bytes) = _nextBatch(
          single || _slow ? 1 : _batchActions,
          skipped,
        );
        final Object? answer;
        try {
          answer = await _api.post(
            'sync',
            body: await _body({'cursor': _store.syncCursor}, batch),
            timeout: _timeoutFor(bytes),
          );
        } on TimeoutException {
          if (switched()) return false;
          if (batch.length < 2) rethrow;
          _slow = true;
          continue;
        } on http.ClientException {
          // Зв'язок обривається посеред великого пакета: удруге шлемо по одній дії.
          if (batch.length > 1 && ++_drops > 1) _slow = true;
          rethrow;
        } on ApiException catch (e) {
          final badRequest = e.statusCode == 400 || e.statusCode == 413;
          if (!badRequest || batch.isEmpty) rethrow;
          if (switched()) return false;
          if (batch.length == 1) {
            skipped.add(batch.single.id);
            refused[batch.single] =
                S.serverErrorBody(e.body) ?? S.requestFailed;
          }
          single = true;
          continue;
        }
        // Поки чекали, користувач міг вийти.
        if (switched()) return false;
        if (answer is! Map<String, Object?>) {
          throw const FormatException('відповідь sync не об\'єкт');
        }
        final response = answer;

        // Інший запит пройшов, отже винна сама дія, а не сервер.
        refused.forEach(_reject);
        refused.clear();
        final retry = _applyResults(response['results'] as List<Object?>);
        _postpone(retry, skipped);
        // Що після відповіді лишилося в черзі, вдруге за прохід не шлемо.
        skipped.addAll(batch.map((a) => a.id));
        _store.applyChanges(response);
        if (response['subscription'] case final Map<String, Object?> status) {
          _subscription.apply(status);
        }
        _store.changed();
        if (batch.isEmpty || _nextBatch(1, skipped).$1.isEmpty) break;
        // Стан підписки у відповіді міг увімкнути демо: справжню чергу туди не шлемо.
        if (switched()) return false;
      }
      _slow = false;
      _drops = 0;
      _offline = false;
      _error = null;
      _lastSyncAt = DateTime.now();
      return true;
    } on ApiException {
      _offline = false;
      _error = S.requestFailed;
      return false;
    } on Object catch (e) {
      // Відповідь не того вигляду (сторінка проксі, порожнє тіло) кидає й помилки типів:
      // вони не повинні зупинити чергу чи екран, що чекає на результат.
      _offline =
          e is http.ClientException ||
          e is TimeoutException ||
          e is IOException;
      _error = _offline ? S.noConnection : S.requestFailed;
      return false;
    }
  }

  /// Відхиляє дію на телефоні. Сервер про неї не знає, тож ті, що від неї
  /// залежать, чекали б вічно: їх відхиляємо разом із нею.
  void _reject(PendingAction action, String error) {
    _store.database.updateAction(
      action.rejected(error: error, resendable: true),
    );
    for (final next in _store.actions) {
      if (next.failed || next.dependsOn != action.id) continue;
      _reject(
        next,
        S.serverError('dependency_failed', null) ?? S.requestFailed,
      );
    }
  }

  /// Наступні дії для відправлення й скільки байтів у їхніх файлах.
  (List<PendingAction>, int) _nextBatch(int limit, Set<String> skipped) {
    final batch = <PendingAction>[];
    var bytes = 0;
    for (final action in _store.actions) {
      if (action.failed || skipped.contains(action.id)) continue;
      // Позначки зміни — по одній у пакеті: якщо сервер відкладе початок, кінець, що
      // їде поруч, він уже відхилив би назавжди.
      final isShift = _shiftActions.contains(action.type);
      if (isShift && batch.any((a) => _shiftActions.contains(a.type))) break;
      final size = _store.database.actionBytes(action.id);
      if (batch.isNotEmpty &&
          (batch.length >= limit || bytes + size > _batchBytes)) {
        break;
      }
      batch.add(action);
      bytes += size;
    }
    return (batch, bytes);
  }

  /// Тіло запиту. Фото в base64 — це мегабайти тексту, тож збираємо його поза потоком
  /// інтерфейсу.
  Future<Uint8List> _body(
    Map<String, Object?> fields,
    List<PendingAction> batch,
  ) => offThread(_encode, {
    ...fields,
    'actions': [for (final a in batch) _toJson(a)],
  });

  static Uint8List _encode(Map<String, Object?> body) => utf8.encode(
    jsonEncode({
      ...body,
      'actions': [
        for (final action
            in (body['actions']! as List<Object?>).cast<Map<String, Object?>>())
          {
            ...action,
            'files': [
              for (final file
                  in (action['files']! as List<Object?>)
                      .cast<Map<String, Object?>>())
                {
                  ...file,
                  'content': base64Encode(file['content']! as Uint8List),
                },
            ],
          },
      ],
    }),
  );

  Map<String, Object?> _toJson(PendingAction action) => {
    'id': action.id,
    'type': action.type,
    'occurredAt': action.occurredAt.toUtc().toIso8601String(),
    'dependsOn': action.dependsOn,
    'data': action.data,
    'files': [
      for (final file in _store.database.actionFiles(action.id))
        {
          'kind': file.kind,
          'name': file.name,
          'contentType': file.contentType,
          'content': file.bytes,
        },
    ],
  };

  static const _shiftActions = {
    ActionType.shiftStart,
    ActionType.shiftEnd,
    ActionType.breakStart,
    ActionType.breakEnd,
  };

  /// Відкладене сервером пробуємо наступного разу, а не по колу. Чекають і ті, що від
  /// нього залежать (позначки зміни — усі наступні: їх сервер приймає лише по порядку),
  /// а решта черги йде далі: одна дія, що не вдається, не повинна її тримати.
  void _postpone(Set<String> retry, Set<String> skipped) {
    if (retry.isEmpty) return;
    var shift = false;
    final waiting = {...retry};
    for (final action in _store.actions) {
      if (action.failed) continue;
      final isShift = _shiftActions.contains(action.type);
      if (waiting.contains(action.dependsOn) || (shift && isShift)) {
        waiting.add(action.id);
      }
      if (waiting.contains(action.id) && isShift) shift = true;
    }
    skipped.addAll(waiting);
  }

  /// Повертає дії, які сервер попросив повторити пізніше.
  Set<String> _applyResults(List<Object?> results) {
    final actions = {for (final a in _store.actions) a.id: a};
    final retry = <String>{};
    for (final entry in results) {
      final result = entry! as Map<String, Object?>;
      final action = actions[result['id']];
      if (action == null) continue;
      switch (result['status']) {
        case 'applied':
          _store.database.removeAction(action.id);
        case 'rejected':
          _store.database.updateAction(
            action.rejected(
              error: S.serverError(
                result['code'] as String?,
                result['error'] as String?,
                result['params'] as Map<String, Object?>?,
              ),
              holderName: result['holderName'] as String?,
              holderSince: DateTime.tryParse(
                result['holderSince'] as String? ?? '',
              ),
            ),
          );
        default:
          retry.add(action.id);
      }
    }
    return retry;
  }

  /// Скільки чекаємо одразу після дії, перш ніж лишити її в черзі.
  static const _submitWait = Duration(seconds: 10);

  /// Записує дію в чергу й пробує відправити. Відхилена одразу — помилка з
  /// причиною; без мережі дія лишається в черзі й це не помилка.
  /// [saved] виконується в тій самій транзакції — наприклад, стирає чернетку форми.
  /// [refused] — дію відхилено одразу: форму можна повернути.
  Future<Result<void>> submit(
    PendingAction Function() add, {
    void Function()? saved,
    void Function()? refused,
  }) async {
    final result = (await submitAll(() {
      final action = add();
      saved?.call();
      return [action];
    })).single;
    if (result is Err) {
      try {
        refused?.call();
      } on SqliteException catch (e) {
        // Чернетка — запасна копія: форма на екрані має лишитися робочою.
        debugPrint('Чернетка форми: код SQLite ${e.resultCode}');
      }
    }
    return result;
  }

  /// Те саме для кількох дій, зроблених одним дотиком: у чергу вони потрапляють разом, до
  /// будь-якого очікування мережі, тож закритий застосунок не загубить жодної. Не
  /// вдалося записати — помилка в кожній, і в черзі немає нічого.
  Future<List<Result<void>>> submitAll(
    List<PendingAction> Function() add, {
    int count = 1,
  }) async {
    // Сесія закінчилась, поки екран був відкритий: дія без власника нікому не належить.
    if (_auth.user == null) return List.filled(count, Err(S.requestFailed));
    final List<PendingAction> added;
    try {
      added = _store.together(add);
    } on SqliteException catch (e) {
      debugPrint('Черга: дію не записано, код SQLite ${e.resultCode}');
      return List.filled(count, Err(S.notSavedOnPhone));
    }
    await sync().timeout(_submitWait, onTimeout: () => false);
    final failed = {
      for (final a in _store.actions)
        if (a.failed) a.id: a,
    };
    return [
      for (final action in added)
        if (_demoFailures.remove(action.id) case final reason?)
          Err(reason)
        else if (failed[action.id] case final rejected?)
          Err(explain(rejected))
        else
          const Ok(null),
    ];
  }

  /// «Інструмент уже взято. Іван Петренко, 12.11.2026 10:15».
  static String explain(PendingAction action) {
    final text = action.error ?? S.requestFailed;
    final name = action.holderName;
    if (name == null) return text;
    final since = action.holderSince;
    return since == null
        ? '$text $name.'
        : '$text $name, ${formatDateTime(since)}.';
  }

  /// Пристрій вимкнено: невідправлене віддаємо адміністратору на перегляд і
  /// стираємо все. Якщо віддати не вдалося, черга лишається на телефоні.
  Future<void> surrender(String refreshToken) async {
    final session = _api.session;
    Future<bool> review(List<PendingAction> batch, int bytes) async {
      await _api.post(
        'sync/review',
        body: await _body({'refreshToken': refreshToken}, batch),
        authorized: false,
        timeout: _timeoutFor(bytes),
      );
      // Поки чекали, людина вийшла: далі на телефоні вже не її черга.
      if (_api.session != session) return false;
      for (final action in batch) {
        _store.database.removeAction(action.id);
      }
      return true;
    }

    var kept = false;
    try {
      // Тими самими порціями, що й синхронізація: більшого запиту сервер не прийме.
      while (true) {
        final (batch, bytes) = _nextBatch(_batchActions, const {});
        if (batch.isEmpty) break;
        if (!await review(batch, bytes)) return;
      }
      // Відкинуті на телефоні сервер ще не бачив. По одній: та, якої він не прийме й тут, не
      // тримає інших і лишається на телефоні.
      for (final action in _store.actions.where((a) => a.resendable)) {
        try {
          final bytes = _store.database.actionBytes(action.id);
          if (!await review([action], bytes)) return;
        } on ApiException catch (e) {
          if (e.statusCode != 400 && e.statusCode != 413) rethrow;
          kept = true;
        }
      }
    } on Exception {
      kept = true;
    }
    if (_api.session != session) return;
    kept ? _store.clearCache() : _store.wipe();
  }
}
