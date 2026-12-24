import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/notification_service.dart';
import 'package:toolsnap_mobile/data/services/push_service.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;
  late FakeNotificationService notifications;

  Future<void> start(WidgetTester tester, {PushService? push}) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    notifications: notifications,
    push: push,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    notifications = FakeNotificationService();
  });

  test('нагадування — за годину до терміну; про минуле не нагадуємо', () {
    final now = DateTime.utc(2026, 11, 14, 12);

    expect(
      NotificationService.reminderTime(DateTime.utc(2026, 11, 14, 18), now),
      DateTime.utc(2026, 11, 14, 17),
    );
    // До терміну менше години — момент нагадування вже позаду.
    expect(
      NotificationService.reminderTime(DateTime.utc(2026, 11, 14, 12, 30), now),
      isNull,
    );
    expect(
      NotificationService.reminderTime(DateTime.utc(2026, 11, 13), now),
      isNull,
    );
  });

  testWidgets('список інструментів планує нагадування про дедлайни', (
    tester,
  ) async {
    server.drillDueAt = '2030-01-15T10:00:00Z';
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    final reminder = notifications.scheduled.single;
    expect(reminder.assignmentId, 'as-1');
    expect(reminder.toolTitle, 'Перфоратор');
    expect(reminder.dueAt, DateTime.utc(2030, 1, 15, 10));
  });

  testWidgets(
    'з push своє нагадування пізніше за серверне, без push — за годину',
    (tester) async {
      server.drillDueAt = '2030-01-15T10:00:00Z';
      await start(tester, push: FakePushService(configured: true));
      await openFromDrawer(tester, S.menuMyTools);

      expect(notifications.scheduledBefore, NotificationService.fallbackBefore);
      // Сервер надсилає не пізніше ніж за 55 хвилин (перевірка раз на 5 хвилин).
      expect(
        NotificationService.fallbackBefore,
        lessThan(const Duration(minutes: 55)),
      );
    },
  );

  testWidgets('без push нагадування за годину', (tester) async {
    server.drillDueAt = '2030-01-15T10:00:00Z';
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    expect(notifications.scheduledBefore, NotificationService.remindBefore);
  });

  testWidgets('інструмент без терміну нагадувань не створює', (tester) async {
    server.drillDueAt = null;
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    expect(notifications.scheduled, isEmpty);
  });

  testWidgets('натискання на сповіщення відкриває «Мої інструменти»', (
    tester,
  ) async {
    await start(tester);
    expect(find.text(S.homeHello), findsOneWidget);

    notifications.open('/tools');
    await tester.pumpAndSettle();

    expect(find.text(S.totalLiability), findsOneWidget);
  });

  testWidgets('застосунок, відкритий сповіщенням, одразу веде на екран', (
    tester,
  ) async {
    // Натискання сталося до запуску інтерфейсу.
    notifications.open('/tools');

    await start(tester);

    expect(find.text(S.totalLiability), findsOneWidget);
  });

  testWidgets('без сесії сповіщення веде на вхід, а не в застосунок', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await start(tester);

    notifications.open('/tools');
    await tester.pumpAndSettle();

    expect(find.text(S.signIn), findsOneWidget);
    expect(find.text(S.totalLiability), findsNothing);
  });

  testWidgets('з Firebase: пристрій реєструється, а при виході відписується', (
    tester,
  ) async {
    await start(tester, push: FakePushService(configured: true));

    expect(server.bodies['/users/$meId/fcm-token'], {'fcmToken': 'device-1'});

    await openFromDrawer(tester, S.menuProfile);
    await tapVisible(tester, find.text(S.signOut));

    // Відписка йде до відкликання сесії, інакше сервер її відхилив би.
    expect(server.writes, [
      'PATCH /users/$meId/fcm-token',
      'PATCH /users/$meId/fcm-token',
    ]);
    expect(server.bodies['/users/$meId/fcm-token'], {'fcmToken': null});
    expect(notifications.cleared, isTrue);
  });

  testWidgets('без Firebase сервер про пристрій не турбуємо', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuProfile);
    await tapVisible(tester, find.text(S.signOut));

    expect(server.writes, isEmpty);
    expect(notifications.cleared, isTrue);
  });

  testWidgets('push у відкритому застосунку показується локально', (
    tester,
  ) async {
    final push = FakePushService(configured: true);
    await start(tester, push: push);

    push.deliver(
      const PushMessage(
        title: 'Термін',
        body: 'Поверніть дриль',
        route: '/tools',
      ),
    );

    expect(notifications.shown, ['Термін|Поверніть дриль|/tools']);
  });

  testWidgets('push каже, що є нове, — застосунок синхронізується', (
    tester,
  ) async {
    final push = FakePushService(configured: true);
    await start(tester, push: push);
    final before = server.syncs;

    push.deliver(
      const PushMessage(title: 'Нове', body: 'Є зміни', route: '/tools'),
    );
    await tester.pumpAndSettle();

    expect(server.syncs, before + 1);
  });

  testWidgets('ідентифікатор пристрою, що не дійшов, відправляється пізніше', (
    tester,
  ) async {
    server.offline = true;
    final push = FakePushService(configured: true);
    await start(tester, push: push);
    expect(server.bodies.containsKey('/users/$meId/fcm-token'), isFalse);

    server.offline = false;
    final connectivity = FakeConnectivity();
    // Наступна вдала синхронізація доносить ідентифікатор.
    await openFromDrawer(tester, S.menuQueue);
    await tester.tap(find.byTooltip(S.queueSync));
    await tester.pumpAndSettle();

    expect(server.bodies['/users/$meId/fcm-token'], {'fcmToken': 'device-1'});
    connectivity.restore();
  });
}
