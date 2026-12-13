import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

import 'notification_service.dart';

/// Push, що прийшов, коли застосунок у фоні чи закритий. Саме повідомлення показує
/// система; тут лише прибираємо своє локальне нагадування про той самий термін.
@pragma('vm:entry-point')
Future<void> _onBackgroundPush(RemoteMessage message) async {
  if (message.data['reminder'] case final String assignmentId) {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    await NotificationService().dropReminder(assignmentId);
  }
}

/// Push-повідомлення, готове до показу.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    required this.route,
    this.reminderId,
  });

  /// Видача, про термін якої нагадує сервер.
  final String? reminderId;

  final String title;
  final String body;

  /// Екран, який відкрити при натисканні.
  final String route;
}

/// Firebase Cloud Messaging (на iOS — через APNs).
///
/// Працює лише коли у збірку додано конфігурацію Firebase
/// (`google-services.json` / `GoogleService-Info.plist`). Без неї
/// [init] тихо завершується, і застосунок обходиться локальними
/// нагадуваннями.
class PushService {
  PushService({required this.defaultRoute});

  /// Куди вести, якщо повідомлення не містить `data.route`.
  final String defaultRoute;

  bool _ready = false;
  bool get ready => _ready;

  /// [onForeground] — повідомлення надійшло при відкритому застосунку
  /// (система його сама не показує). [onOpen] — користувач натиснув
  /// повідомлення, показане системою.
  Future<void> init({
    required void Function(PushMessage message) onForeground,
    required void Function(String route) onOpen,
  }) async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      // Конфігурації Firebase немає: плагін кидає і винятки, і помилки
      // платформи, тому ловимо все. Причину пишемо в журнал, щоб збій
      // не лишався непомітним.
      debugPrint('Push: Firebase не ініціалізовано: $e');
      return;
    }

    FirebaseMessaging.onBackgroundMessage(_onBackgroundPush);

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      onForeground(
        PushMessage(
          title: notification.title ?? '',
          body: notification.body ?? '',
          route: _route(message),
          reminderId: message.data['reminder'] as String?,
        ),
      );
    });
    FirebaseMessaging.onMessageOpenedApp.listen((m) => onOpen(_route(m)));

    // Застосунок був закритий і відкрився натисканням на повідомлення.
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) onOpen(_route(initial));
  }

  /// Ідентифікатори пристрою, які треба передати серверу. Нове значення
  /// з'являється після [register] і щоразу, коли Firebase його оновлює.
  ///
  /// Починаючи з firebase_messaging 17 це Firebase Installation ID —
  /// адресат прямих повідомлень (раніше цю роль виконував FCM-токен).
  Stream<String> get registrations =>
      _ready ? FirebaseMessaging.instance.onRegistered : const Stream.empty();

  /// Просить дозвіл на сповіщення й реєструє пристрій у FCM.
  Future<void> register() async {
    if (!_ready) {
      debugPrint('Push: Firebase не готовий, пристрій не реєструємо.');
      return;
    }
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      debugPrint('Push: дозвіл на сповіщення: ${settings.authorizationStatus}');
      await FirebaseMessaging.instance.register();
      debugPrint('Push: запит реєстрації у FCM виконано.');
    } catch (e) {
      // Немає мережі чи сервісів Google — спробуємо при наступному вході.
      debugPrint('Push: реєстрація в FCM не вдалася: $e');
    }
  }

  String _route(RemoteMessage message) =>
      message.data['route'] as String? ?? defaultRoute;
}
