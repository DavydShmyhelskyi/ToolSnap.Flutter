import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../utils/result.dart';
import '../demo/demo_data.dart';
import '../local/local_database.dart';
import '../repositories/auth_repository.dart';
import 'overlay.dart';
import 'pending_action.dart';
import 'sections.dart';

/// Єдине джерело даних для екранів: копія сервера з накладеною чергою дій.
/// Екрани нічого не питають у сервера напряму; про зміни дізнаються звідси.
class LocalStore extends ChangeNotifier {
  LocalStore({required this._real, required this._auth});

  final LocalDatabase _real;
  final AuthRepository _auth;

  /// Демо-пісочниця: окрема база в пам'яті, з якої справжні дані не видно, а
  /// демо-дані ніколи не потрапляють у справжню базу чи на сервер.
  LocalDatabase? _demo;

  bool get demo => _showcase == null && _demo != null;

  /// Режим презентації: приклади з сервера в окремій базі в пам'яті. Справжня копія й черга
  /// невідправлених дій тим часом чекають недоторканими.
  LocalDatabase? _showcase;

  void enterShowcase() {
    _showcase?.close();
    _showcase = LocalDatabase.inMemory();
  }

  void leaveShowcase() {
    _showcase?.close();
    _showcase = null;
  }

  LocalDatabase get _database => _showcase ?? _demo ?? _real;

  LocalDatabase get database => _database;

  /// Вмикає демо для поточного користувача.
  void enterDemo() {
    final user = _auth.user;
    if (user == null || _demo != null) return;
    _demo = LocalDatabase.inMemory();
    DemoData.seed(_demo!, me: user.id, name: user.fullName);
    notifyListeners();
  }

  /// Після оплати демо зникає, і застосунок працює зі справжніми даними.
  void leaveDemo() {
    if (_demo == null) return;
    _demo!.close();
    _demo = null;
    notifyListeners();
  }

  /// Ключ `meta` з позначкою синхронізації.
  static const cursorKey = 'cursor';

  /// Набір полів у записах. Коли його розширено, телефон один раз забирає все заново:
  /// інакше старі записи лишилися б без нових полів, доки не зміняться на сервері.
  static const _format = '4';
  static const _formatKey = 'format';

  /// Позначка для наступного запиту; `null` — потрібен повний набір.
  int? get syncCursor => _database.meta(_formatKey) == _format
      ? int.tryParse(_database.meta(cursorKey) ?? '')
      : null;

  /// Ключ `meta` з бібліотекою контурів і вибором компанії.
  static const contoursKey = 'contours';

  /// Ключ `meta` з правилом редагування компанії.
  static const editPolicyKey = 'editPolicy';
  static const _userKey = 'user';

  /// Задає [SyncService]: перша синхронізація перед першим читанням.
  Future<String?> Function()? loadFirst;

  String? get userId => _auth.user?.id;

  /// Дані цього користувача вже є на телефоні.
  bool get hasData =>
      demo ||
      (_database.meta(_userKey) == userId && _database.meta(cursorKey) != null);

  /// Записи розділу з урахуванням невідправлених дій.
  List<Record> section(String name) =>
      applyPending(name, _database.records(name), actions, _database.records);

  /// Читає з бази; якщо вона ще порожня, спершу синхронізується.
  Future<Result<T>> read<T>(T Function() build) async {
    if (!hasData) {
      final error = await loadFirst?.call();
      if (error != null) return Err(error);
    }
    return Ok(build());
  }

  /// Черга поточного користувача: невідправлені та відхилені.
  List<PendingAction> get actions {
    final user = userId;
    return user == null ? const [] : _database.actions(user);
  }

  int get pendingCount => actions.where((a) => !a.failed).length;

  int get failedCount => actions.where((a) => a.failed).length;

  /// Дії, після яких інструмент чи техніка в іншої людини або на іншому місці.
  static const _moves = {
    ActionType.toolTake,
    ActionType.toolReturn,
    ActionType.transferAccept,
    ActionType.vehicleTake,
    ActionType.vehicleReturn,
    ActionType.vehicleTransferAccept,
    ActionType.rentalHandover,
    ActionType.rentalReturn,
  };

  /// Дії, які сервер прийме, лише якщо попереднє переміщення вже виконано. Заправки тут
  /// немає: вона не залежить від того, хто тримає техніку. І ні вона, ні репорт про
  /// пошкодження не тримають наступних: через відмову їм не повинно зникнути повернення.
  static const _afterMove = {
    ..._moves,
    ActionType.toolTransfer,
    ActionType.vehicleTransfer,
    ActionType.damageReport,
  };

  /// Чого стосується дія [type]: інструмент чи техніка з її даних або з передачі.
  Object? _subject(String type, Map<String, Object?> data) {
    final section = switch (type) {
      ActionType.transferAccept => Sections.transfers,
      ActionType.vehicleTransferAccept => Sections.vehicleTransfers,
      _ => null,
    };
    if (section == null) return data['toolId'] ?? data['vehicleId'];
    for (final transfer in _database.records(section)) {
      if (transfer['id'] == data['transferId']) {
        return transfer['toolId'] ?? transfer['vehicleId'];
      }
    }
    return null;
  }

  /// Ставить дію в чергу. Залежність — попередня невідправлена дія, що перемістила той
  /// самий інструмент чи техніку: якщо не пройде вона, не пройде й ця.
  PendingAction add(
    String type,
    Map<String, Object?> data, {
    required String label,
    List<ActionFile> files = const [],
    DateTime? at,
  }) {
    final user = userId!;
    String? dependsOn;
    final subject = _afterMove.contains(type) ? _subject(type, data) : null;
    for (final earlier in actions.reversed) {
      if (earlier.failed) continue;
      final same =
          subject != null &&
          _moves.contains(earlier.type) &&
          _subject(earlier.type, earlier.data) == subject;
      // Передача, створена на телефоні, відома лише за своєю дією.
      final ownTransfer =
          data['transferId'] != null && earlier.id == data['transferId'];
      if (same || ownTransfer) {
        dependsOn = earlier.id;
        if (ownTransfer) data = {...data}..remove('transferId');
        break;
      }
    }

    final action = PendingAction(
      id: newUuid(),
      userId: user,
      type: type,
      occurredAt: at ?? DateTime.now().toUtc(),
      data: data,
      label: label,
      dependsOn: dependsOn,
    );
    _database.addAction(action, files);
    notifyListeners();
    return action;
  }

  /// Кілька дій одним записом у базу: або в черзі всі, або жодної.
  T together<T>(T Function() body) => _database.transaction(body);

  /// Повертає відкинуту дію в чергу разом із тими, що чекали на неї, і тими, на які чекає
  /// вона: без них сервер просив би повторити її вічно.
  void requeue(String actionId) {
    together(() {
      final again = {actionId};
      for (final action in actions.reversed) {
        if (action.resendable &&
            again.contains(action.id) &&
            action.dependsOn != null) {
          again.add(action.dependsOn!);
        }
      }
      for (final action in actions) {
        if (!action.resendable) continue;
        if (again.contains(action.id) || again.contains(action.dependsOn)) {
          again.add(action.id);
          _database.updateAction(action.requeued());
        }
      }
    });
    notifyListeners();
  }

  void dismiss(String actionId) {
    together(() {
      for (final action in actions) {
        // Про відкинуту на телефоні дію сервер не знає: залежність від неї не здійсниться.
        if (action.resendable && action.dependsOn == actionId) {
          _database.updateAction(action.detached());
        }
      }
      _database.removeAction(actionId);
    });
    notifyListeners();
  }

  /// Де зараз колеги, бачить лише адміністрація.
  bool get _seesPlaces => _auth.user?.isManager ?? false;

  /// Запис без того, що бачить лише адміністрація: координат чужої людини й подробиць оренди.
  /// Працівникові їх не зберігаємо, навіть якщо їх надіслав старіший сервер.
  Record _visible(String section, Record record) {
    if (_seesPlaces) return record;
    return switch (section) {
      Sections.users when record['id'] != userId =>
        {...record}
          ..remove('latitude')
          ..remove('longitude'),
      // Для «Де інструмент» досить знати, що видано й до якого часу.
      Sections.rentals => {
        for (final key in const ['id', 'dueAt', 'isOverdue']) key: record[key],
        'items': [
          for (final item in record['items'] as List<Object?>? ?? const [])
            {
              for (final key in const [
                'id',
                'toolId',
                'handedOverAt',
                'returnedAt',
              ])
                key: (item! as Record)[key],
            },
        ],
      },
      _ => record,
    };
  }

  /// Дані іншого користувача на цьому телефоні прибираються перед своїми.
  void bindTo(String user) {
    // Координати колег і подробиці оренд, які лишилися від попередніх версій застосунку.
    for (final section in const [Sections.users, Sections.rentals]) {
      for (final record in _database.records(section)) {
        final clean = _visible(section, record);
        if (clean.length != record.length) _database.putRecord(section, clean);
      }
    }
    if (_database.meta(_userKey) == user) return;
    _database.clearCache();
    _database.setMeta(_userKey, user);
  }

  /// Застосовує відповідь `POST sync`: нові, змінені та зниклі записи.
  void applyChanges(Map<String, Object?> response) {
    final full = response['full'] as bool? ?? false;
    final changed = response['changed'] as Map<String, Object?>;
    final deleted = response['deleted'] as Map<String, Object?>? ?? const {};

    _database.transaction(() {
      if (full) _database.clearRecords();
      for (final name in Sections.replaced) {
        if (changed[name] == null) continue;
        for (final record in _database.records(name)) {
          _database.deleteRecord(name, record['id']! as String);
        }
      }
      if (response['contours'] case final Map<String, Object?> contours) {
        _database.setMeta(contoursKey, jsonEncode(contours));
      }
      if (response['editPolicy'] case final Map<String, Object?> policy) {
        _database.setMeta(editPolicyKey, jsonEncode(policy));
      }
      for (final name in Sections.all) {
        for (final record in changed[name] as List<Object?>? ?? const []) {
          _database.putRecord(name, _visible(name, record! as Record));
        }
        for (final id in deleted[name] as List<Object?>? ?? const []) {
          _database.deleteRecord(name, id! as String);
        }
      }
      _database.setMeta(cursorKey, '${response['cursor']}');
      if (full) _database.setMeta(_formatKey, _format);
    });
  }

  /// Роль змінилася: наступна синхронізація забере повний набір. Черга лишається.
  void needsFull() => _real.setMeta(_formatKey, null);

  /// Застосунок згорнуто: зручна мить повернути телефону місце.
  void compact() {
    try {
      _real.compact();
    } on SqliteException {
      // Місця бракує й на саме стискання: спробуємо наступного разу.
    }
  }

  /// Повідомляє екранам, що дані змінилися.
  void changed() => notifyListeners();

  /// Вихід: копія даних стирається, черга чекає наступного входу.
  void clearCache() {
    leaveDemo();
    _real.clearCache();
    notifyListeners();
  }

  /// Пристрій вимкнено: стирається все.
  void wipe() {
    final user = userId;
    leaveDemo();
    if (user != null) _real.wipe(user);
    notifyListeners();
  }
}
