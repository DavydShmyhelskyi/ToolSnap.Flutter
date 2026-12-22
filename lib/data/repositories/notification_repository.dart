import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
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
    required this._prefs,
  });

  final NotificationService _local;
  final PushService _push;
  final UserRepository _users;
  final SharedPreferences _prefs;

  /// Ідентифікатор пристрою, який сервер ще не отримав (не було мережі).
  static const _pendingKey = 'fcm_pending';

  StreamSubscription<String>? _registrations;

  /// `true` — маршрут push веде на екран, відкритий зараз: такий push не показуємо.
  bool Function(String route)? hideWhileShowing;

  /// Режим презентації: терміни вигадані, тож нагадувань про них не плануємо.
  bool Function()? paused;

  /// Викликається один раз при старті застосунку. [onPush] — надійшов push: у
  /// ньому сказано, що на сервері є щось нове, тож застосунок синхронізується.
  Future<void> init({void Function()? onPush}) async {
    await _local.init();
    await _push.init(
      onForeground: (message) {
        if (message.reminderId case final id?) {
          unawaited(_local.dropReminder(id));
        }
        onPush?.call();
        // Push про екран, який користувач уже бачить (наприклад, «результат
        // готовий», поки екран розпізнавання відкритий), не показуємо.
        if (hideWhileShowing?.call(message.route) ?? false) return;
        _local.show(
          title: message.title,
          body: message.body,
          route: message.route,
        );
      },
      onOpen: (route) {
        onPush?.call();
        _local.open(route);
      },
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
      (deviceId) {
        debugPrint('Push: FCM видав ідентифікатор пристрою.');
        unawaited(_register(userId, deviceId));
      },
      onError: (Object e) => debugPrint('Push: помилка реєстрації FCM: $e'),
    );
    await _push.register();
  }

  Future<void> _register(String userId, String deviceId) async {
    await _prefs.setString(_pendingKey, deviceId);
    await flush(userId);
  }

  Future<void>? _flushing;

  /// Передає серверу ідентифікатор пристрою, якщо він ще не дійшов.
  Future<void> flush(String userId) =>
      _flushing ??= _flushNow(userId).whenComplete(() => _flushing = null);

  Future<void> _flushNow(String userId) async {
    final deviceId = _prefs.getString(_pendingKey);
    if (deviceId == null) return;
    final result = await _users.setFcmToken(userId, deviceId);
    if (result is Ok) {
      await _prefs.remove(_pendingKey);
    } else if (result is Err<void>) {
      // Ідентифікатор лишається в черзі й піде при наступній спробі.
      debugPrint('Push: сервер не прийняв пристрій: ${result.message}');
    }
  }

  /// Перед виходом, поки сесія ще дійсна: пристрій більше не має
  /// отримувати нагадування цього користувача.
  Future<void> onSigningOut(String userId) async {
    unawaited(_registrations?.cancel());
    _registrations = null;
    await _prefs.remove(_pendingKey);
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

  /// Планує локальні нагадування перед кожним терміном: без push — за годину, з push —
  /// пізніше, як запасні. Працює і без Firebase, і без серверної розсилки.
  Future<void> syncDeadlines(List<DeadlineReminder> reminders) =>
      (paused?.call() ?? false)
      ? Future.value()
      : _local.syncDeadlineReminders(
        reminders,
        route: Routes.returnTool,
        title: S.reminderTitle,
        body: (r) => S.reminderBody(r.toolTitle, formatDateTime(r.dueAt)),
        before: _push.ready
            ? NotificationService.fallbackBefore
            : NotificationService.remindBefore,
      );
}
