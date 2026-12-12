import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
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
    if (_auth.user?.role == 'appdeveloper') return Future.value(true);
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
    var done = true;
    do {
      _again = false;
      done = await _once();
    } while (done && _again);
    return done;
  }

  Future<bool> _once() async {
    final user = _auth.user;
    if (user == null || user.mustChangePassword) return false;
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
    _store.bindTo(user.id);

    try {
      while (true) {
        final batch = _nextBatch();
        final cursor = _store.database.meta(LocalStore.cursorKey);
        final response = await _api.post(
          'sync',
          body: {
            'cursor': cursor == null ? null : int.parse(cursor),
            'actions': [for (final a in batch) _toJson(a)],
          },
          timeout: ApiClient.longTimeout,
        ) as Map<String, Object?>;
        // Поки чекали, користувач міг вийти.
        if (_auth.user?.id != user.id) return false;

        final retry = _applyResults(response['results'] as List<Object?>);
        _store.applyChanges(response);
        if (response['subscription'] case final Map<String, Object?> status) {
          _subscription.apply(status);
        }
        _store.changed();
        // Відкладену сервером дію пробуємо наступного разу, а не по колу.
        if (retry || batch.isEmpty || _nextBatch().isEmpty) break;
      }
      _offline = false;
      _error = null;
      _lastSyncAt = DateTime.now();
      return true;
    } on ApiException {
      _offline = false;
      _error = S.requestFailed;
      return false;
    } on Exception {
      _offline = true;
      _error = S.noConnection;
      return false;
    }
  }

  List<PendingAction> _nextBatch() {
    final batch = <PendingAction>[];
    var bytes = 0;
    for (final action in _store.actions.where((a) => !a.failed)) {
      final size = _store.database
          .actionFiles(action.id)
          .fold<int>(0, (sum, f) => sum + f.bytes.length);
      if (batch.isNotEmpty &&
          (batch.length >= _batchActions || bytes + size > _batchBytes)) {
        break;
      }
      batch.add(action);
      bytes += size;
    }
    return batch;
  }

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
          'content': base64Encode(file.bytes),
        },
    ],
  };

  /// Повертає `true`, якщо сервер попросив повторити пізніше.
  bool _applyResults(List<Object?> results) {
    final actions = {for (final a in _store.actions) a.id: a};
    var retry = false;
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
          retry = true;
      }
    }
    return retry;
  }

  /// Скільки чекаємо одразу після дії, перш ніж лишити її в черзі.
  static const _submitWait = Duration(seconds: 10);

  /// Пробує відправити щойно додану дію. Відхилена одразу — помилка з
  /// причиною; без мережі дія лишається в черзі й це не помилка.
  Future<Result<void>> submit(PendingAction action) async {
    await sync().timeout(_submitWait, onTimeout: () => false);
    if (_demoFailures.remove(action.id) case final reason?) return Err(reason);
    final rejected = _store.actions
        .where((a) => a.id == action.id && a.failed)
        .firstOrNull;
    return rejected == null ? const Ok(null) : Err(explain(rejected));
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
    final pending = _store.actions.where((a) => !a.failed).toList();
    if (pending.isNotEmpty) {
      try {
        await _api.post(
          'sync/review',
          body: {
            'refreshToken': refreshToken,
            'actions': [for (final a in pending) _toJson(a)],
          },
          authorized: false,
          timeout: ApiClient.longTimeout,
        );
      } on Exception {
        _store.clearCache();
        return;
      }
    }
    _store.wipe();
  }
}
