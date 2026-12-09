import 'package:flutter/foundation.dart';

import '../../utils/result.dart';
import '../local/local_database.dart';
import '../repositories/auth_repository.dart';
import 'overlay.dart';
import 'pending_action.dart';
import 'sections.dart';

/// Єдине джерело даних для екранів: копія сервера з накладеною чергою дій.
/// Екрани нічого не питають у сервера напряму; про зміни дізнаються звідси.
class LocalStore extends ChangeNotifier {
  LocalStore({required this._database, required this._auth});

  final LocalDatabase _database;
  final AuthRepository _auth;

  LocalDatabase get database => _database;

  /// Ключ `meta` з позначкою синхронізації.
  static const cursorKey = 'cursor';
  static const _userKey = 'user';

  /// Задає [SyncService]: перша синхронізація перед першим читанням.
  Future<String?> Function()? loadFirst;

  String? get userId => _auth.user?.id;

  /// Дані цього користувача вже є на телефоні.
  bool get hasData =>
      _database.meta(_userKey) == userId && _database.meta(cursorKey) != null;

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

  /// Ставить дію в чергу. Залежність — попередня невідправлена дія з тим самим
  /// інструментом чи технікою: якщо не пройде вона, не пройде й ця.
  PendingAction add(
    String type,
    Map<String, Object?> data, {
    required String label,
    List<ActionFile> files = const [],
  }) {
    final user = userId!;
    String? dependsOn;
    for (final earlier in actions.reversed) {
      if (earlier.failed) continue;
      final same = [
        'toolId',
        'vehicleId',
      ].any((key) => data[key] != null && earlier.data[key] == data[key]);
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
      occurredAt: DateTime.now().toUtc(),
      data: data,
      label: label,
      dependsOn: dependsOn,
    );
    _database.addAction(action, files);
    notifyListeners();
    return action;
  }

  void dismiss(String actionId) {
    _database.removeAction(actionId);
    notifyListeners();
  }

  /// Дані іншого користувача на цьому телефоні прибираються перед своїми.
  void bindTo(String user) {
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
      for (final name in Sections.all) {
        for (final record in changed[name] as List<Object?>? ?? const []) {
          _database.putRecord(name, record! as Record);
        }
        for (final id in deleted[name] as List<Object?>? ?? const []) {
          _database.deleteRecord(name, id! as String);
        }
      }
      _database.setMeta(cursorKey, '${response['cursor']}');
    });
  }

  /// Повідомляє екранам, що дані змінилися.
  void changed() => notifyListeners();

  /// Вихід: копія даних стирається, черга чекає наступного входу.
  void clearCache() {
    _database.clearCache();
    notifyListeners();
  }

  /// Пристрій вимкнено: стирається все.
  void wipe() {
    _database.wipe();
    notifyListeners();
  }
}
