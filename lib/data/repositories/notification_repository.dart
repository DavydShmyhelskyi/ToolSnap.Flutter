import 'dart:async';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import 'user_repository.dart';

/// Зводить докупи локальні нагадування та push: реєструє токен пристрою
/// на сервері після входу й прибирає все після виходу.
class NotificationRepository {
  NotificationRepository({
    required this._local,
    required this._push,
    required this._users,
  });

  final NotificationService _local;
  final PushService _push;
  final UserRepository _users;

  StreamSubscription<String>? _registrations;

  /// Викликається один раз при старті застосунку.
  Future<void> init() async {
    await _local.init();
    await _push.init(
      onForeground: (message) => _local.show(
        title: message.title,
        body: message.body,
        route: message.route,
      ),
      onOpen: _local.open,
    );
  }

  /// Після входу: дозвіл на сповіщення та реєстрація пристрою
  /// (`PATCH users/{id}/fcm-token`), щоб сервер міг надсилати нагадування.
  Future<void> onSignedIn(String userId) async {
    await _local.requestPermission();
    // Скасування не чекаємо: воно нічого не повертає, а очікування
    // лише затримало б вхід чи вихід.
    unawaited(_registrations?.cancel());
    _registrations = _push.registrations.listen(
      (deviceId) => _users.setFcmToken(userId, deviceId),
    );
    await _push.register();
  }

  /// Перед виходом, поки сесія ще дійсна: пристрій більше не має
  /// отримувати нагадування цього користувача.
  Future<void> onSigningOut(String userId) async {
    unawaited(_registrations?.cancel());
    _registrations = null;
    if (_push.ready) await _users.setFcmToken(userId, null);
    await _local.clear();
  }

  /// Нагадати за тиждень до кінця сесії.
  Future<void> remindSessionEnd(DateTime endsAt, Duration warning) =>
      _local.scheduleSessionReminder(
        endsAt.subtract(warning),
        title: S.sessionReminderTitle,
        body: S.sessionReminderBody(formatDateTime(endsAt)),
      );

  /// Планує локальні нагадування за годину до кожного терміну.
  /// Працює і без Firebase, і без серверної розсилки.
  Future<void> syncDeadlines(List<DeadlineReminder> reminders) =>
      _local.syncDeadlineReminders(
        reminders,
        route: Routes.myTools,
        title: S.reminderTitle,
        body: (r) => S.reminderBody(r.toolTitle, formatDateTime(r.dueAt)),
      );
}
