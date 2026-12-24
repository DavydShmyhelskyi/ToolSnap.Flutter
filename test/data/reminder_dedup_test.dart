import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/services/notification_service.dart';

/// Про один термін нагадують і телефон, і сервер: лишатися має щось одне.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final calls = <MethodCall>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  int idOf(MethodCall call) =>
      (call.arguments as Map<Object?, Object?>)['id']! as int;

  Iterable<MethodCall> of(String method) =>
      calls.where((c) => c.method == method);

  Future<void> plan(NotificationService service) =>
      service.syncDeadlineReminders(
        [
          for (final id in ['as-1', 'as-2'])
            DeadlineReminder(
              assignmentId: id,
              toolTitle: 'Перфоратор',
              dueAt: DateTime.now().add(const Duration(hours: 5)),
            ),
        ],
        route: '/return',
        title: 'Час повернути',
        body: (r) => r.toolTitle,
      );

  test(
    'push про термін прибирає своє нагадування й не планує його знову',
    () async {
      final service = NotificationService();
      await plan(service);
      final first = idOf(of('zonedSchedule').first);
      expect(of('zonedSchedule'), hasLength(2));

      await service.dropReminder('as-1');
      expect(of('cancel').map(idOf), [first]);

      // Наступна синхронізація перепланує нагадування — але не це.
      calls.clear();
      await plan(service);
      expect(of('zonedSchedule'), hasLength(1));
      expect(idOf(of('zonedSchedule').single), isNot(first));
    },
  );
}
