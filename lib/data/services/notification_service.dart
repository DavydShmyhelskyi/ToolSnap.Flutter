import '../../config/strings.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Нагадування про термін повернення одного інструмента.
class DeadlineReminder {
  const DeadlineReminder({
    required this.assignmentId,
    required this.toolTitle,
    required this.dueAt,
  });

  final String assignmentId;
  final String toolTitle;
  final DateTime dueAt;
}

/// Локальні сповіщення пристрою: нагадування про дедлайни та показ
/// push-повідомлень, що надійшли при відкритому застосунку.
///
/// `payload` сповіщення — шлях екрана, який треба відкрити при натисканні.
class NotificationService {
  /// За скільки до терміну нагадувати — як серверне нагадування.
  static const remindBefore = Duration(hours: 1);

  /// Коли працює push, своє нагадування — запасне: сервер ставить нагадування за
  /// 60–55 хвилин до терміну, і телефон чекає довше, щоб push встиг його скасувати.
  static const fallbackBefore = Duration(minutes: 50);

  static final _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadlines',
      S.deadlineChannel,
      channelDescription: S.deadlineChannelHint,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  late final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  void Function(String route)? _onOpen;
  String? _pendingRoute;

  /// Обробник натискання. Якщо сповіщення натиснули раніше, ніж обробник
  /// з'явився (застосунок був закритий), шлях доставляється одразу.
  set onOpen(void Function(String route) handler) {
    _onOpen = handler;
    final pending = _pendingRoute;
    if (pending != null) {
      _pendingRoute = null;
      handler(pending);
    }
  }

  Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Дозвіл на iOS просимо пізніше, після входу.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) => open(response.payload),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        open(launch?.notificationResponse?.payload);
      }
    } on Exception {
      // Без сповіщень застосунок лишається робочим.
    }
  }

  /// Відкриває екран [route] або запам'ятовує його до появи обробника.
  void open(String? route) {
    if (route == null || route.isEmpty) return;
    final handler = _onOpen;
    if (handler == null) {
      _pendingRoute = route;
    } else {
      handler(route);
    }
  }

  Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } on Exception {
      // Відмова чи помилка — просто не буде сповіщень.
    }
  }

  /// Нагадування про кінець сесії: переживає перепланування термінів.
  (DateTime, String, String)? _session;
  static const _sessionId = 1;

  Future<void> scheduleSessionReminder(
    DateTime at, {
    required String title,
    required String body,
  }) async {
    _session = (at.toUtc(), title, body);
    await _scheduleSession();
  }

  Future<void> _scheduleSession() async {
    final session = _session;
    if (session == null || !session.$1.isAfter(DateTime.now().toUtc())) return;
    try {
      await _plugin.zonedSchedule(
        id: _sessionId,
        title: session.$2,
        body: session.$3,
        scheduledDate: tz.TZDateTime.from(session.$1, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/',
      );
    } on Exception {
      // Без нагадування лишається смужка в застосунку.
    }
  }

  /// Видачі, про термін яких уже прийшов push із сервера (останні 50).
  static const _pushedKey = 'pushed_reminders';

  /// Прийшов push про термін: прибираємо своє нагадування про нього ж (заплановане
  /// чи вже показане) й більше не плануємо. Інакше працівник бачив би його двічі.
  Future<void> dropReminder(String assignmentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Запис міг зробити фоновий ізолят.
      await prefs.reload();
      final pushed = [...?prefs.getStringList(_pushedKey), assignmentId];
      await prefs.setStringList(
        _pushedKey,
        pushed.length > 50 ? pushed.sublist(pushed.length - 50) : pushed,
      );
      await _plugin.cancel(id: _idFor(assignmentId));
    } on Exception {
      // У гіршому разі лишиться два нагадування.
    }
  }

  /// Що заплановано востаннє: той самий набір удруге не переплановуємо.
  String? _planned;

  /// Замінює всі заплановані нагадування на актуальний набір.
  Future<void> syncDeadlineReminders(
    List<DeadlineReminder> reminders, {
    required String route,
    required String title,
    required String Function(DeadlineReminder) body,
    Duration before = remindBefore,
  }) async {
    final plan = [
      title,
      before.inMinutes,
      for (final r in reminders) '${r.assignmentId}|${r.dueAt}|${body(r)}',
    ].join('\n');
    if (plan == _planned) return;
    try {
      _planned = plan;
      await _plugin.cancelAllPendingNotifications();
      await _scheduleSession();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final pushed = {...?prefs.getStringList(_pushedKey)};
      final now = DateTime.now();
      for (final reminder in reminders) {
        if (pushed.contains(reminder.assignmentId)) continue;
        final at = reminderTime(reminder.dueAt, now, before);
        if (at == null) continue;
        await _plugin.zonedSchedule(
          id: _idFor(reminder.assignmentId),
          title: title,
          body: body(reminder),
          // Момент заданий в UTC, тому база часових поясів не потрібна.
          scheduledDate: tz.TZDateTime.from(at, tz.UTC),
          notificationDetails: _details,
          // Неточний будильник не потребує окремого системного дозволу.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: route,
        );
      }
    } on Exception {
      _planned = null;
      // Нагадування — допоміжна функція; список інструментів важливіший.
    }
  }

  /// Показує сповіщення негайно (push у відкритому застосунку).
  Future<void> show({
    required String title,
    required String body,
    required String route,
  }) async {
    try {
      await _plugin.show(
        id: _idFor('$title$body'),
        title: title,
        body: body,
        notificationDetails: _details,
        payload: route,
      );
    } on Exception {
      // Див. вище.
    }
  }

  /// Прибирає всі сповіщення після виходу з акаунта.
  Future<void> clear() async {
    _session = null;
    _planned = null;
    try {
      await _plugin.cancelAll();
    } on Exception {
      // Див. вище.
    }
  }

  /// Коли нагадати про термін [dueAt]; `null`, якщо цей момент уже минув
  /// (про прострочене нагадувати запізно — його видно у списку).
  static DateTime? reminderTime(
    DateTime dueAt,
    DateTime now, [
    Duration before = remindBefore,
  ]) {
    final at = dueAt.toUtc().subtract(before);
    return at.isAfter(now.toUtc()) ? at : null;
  }

  // Ідентифікатор сповіщення має бути 32-бітним цілим.
  static int _idFor(String key) => key.hashCode & 0x7fffffff;
}
