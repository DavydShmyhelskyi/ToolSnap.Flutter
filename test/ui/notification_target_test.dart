import 'dart:convert';
import 'dart:ui';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/ui/capture/capture_screen.dart';
import 'package:toolsnap_mobile/ui/confirm/detection_resume_screen.dart';
import 'package:toolsnap_mobile/ui/home/home_screen.dart';
import 'package:toolsnap_mobile/ui/liability/liability_screen.dart';
import 'package:toolsnap_mobile/ui/lock/lock_screen.dart';
import 'package:toolsnap_mobile/ui/notifications/notifications_screen.dart';
import 'package:toolsnap_mobile/ui/subscription/subscription_screen.dart';
import 'package:toolsnap_mobile/ui/tools/my_tools_screen.dart';
import 'package:toolsnap_mobile/ui/transfers/transfers_screen.dart';
import 'package:toolsnap_mobile/ui/vehicles/vehicle_search_screen.dart';
import 'package:toolsnap_mobile/ui/vehicles/vehicles_screen.dart';
import 'package:toolsnap_mobile/ui/work_time/work_time_screen.dart';

import '../fakes.dart';

/// Ціль натиснутого сповіщення переживає PIN: кожен тип із холодного старту й з фону.
const _targets = <String, (String, Type)>{
  'нагадування повернути': (Routes.returnTool, CaptureScreen),
  'борг і рішення по репорту': (Routes.liability, LiabilityScreen),
  'передача інструмента': (Routes.transfers, TransfersScreen),
  'передача техніки': (Routes.vehicles, VehiclesScreen),
  'ДТП і запит розробнику': (Routes.notifications, NotificationsScreen),
  'ДТП зі списку сповіщень': (Routes.vehicleSearch, VehicleSearchScreen),
  'підписка': (Routes.subscription, SubscriptionScreen),
  'результат розпізнавання': ('/detection/job-1', DetectionResumeScreen),
  'чернетки правок': (Routes.workTime, WorkTimeScreen),
  'push без адреси': (Routes.myTools, MyToolsScreen),
};

void main() {
  late FakeServer server;
  late FakeNotificationService notifications;
  late DateTime now;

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
    now = DateTime(2026, 12, 13, 12);
  });

  Future<void> start(WidgetTester tester, {bool autoPin = true}) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    notifications: notifications,
    autoPin: autoPin,
    clock: () => now,
  );

  /// Застосунок закрито: сесія є, PIN створено, натискання прийшло до першого кадру.
  Future<void> coldStart(WidgetTester tester, String route) async {
    await const AppLockService().setPin(testPin);
    notifications.open(route);
    await start(tester, autoPin: false);
  }

  Future<void> lifecycle(
    WidgetTester tester,
    List<AppLifecycleState> states,
  ) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  /// Пауза довша за дозволену, натискання приходить раніше за «resumed».
  Future<void> fromBackground(WidgetTester tester, String route) async {
    await lifecycle(tester, toBackground);
    now = now.add(const Duration(minutes: 5));
    notifications.open(route);
    await lifecycle(tester, toForeground);
    await tester.pumpAndSettle();
  }

  Future<void> expectBackGoesHome(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  }

  for (final MapEntry(key: name, value: (route, screen)) in _targets.entries) {
    testWidgets('$name: холодний старт — PIN, потім екран', (tester) async {
      await coldStart(tester, route);
      expect(find.byType(LockScreen), findsOneWidget);

      await enterPin(tester, testPin);

      expect(find.byType(screen), findsOneWidget);
      await expectBackGoesHome(tester);
    });

    testWidgets('$name: з фону — PIN, потім екран', (tester) async {
      await start(tester);
      await fromBackground(tester, route);
      expect(find.byType(LockScreen), findsOneWidget);

      await enterPin(tester, testPin);

      expect(find.byType(screen), findsOneWidget);
      await expectBackGoesHome(tester);
    });
  }

  testWidgets('натискання після «resumed» на екрані PIN теж зберігається', (
    tester,
  ) async {
    await start(tester);
    await lifecycle(tester, toBackground);
    now = now.add(const Duration(minutes: 5));
    await lifecycle(tester, toForeground);
    await tester.pumpAndSettle();
    notifications.open(Routes.liability);
    await tester.pumpAndSettle();

    await enterPin(tester, testPin);

    expect(find.byType(LiabilityScreen), findsOneWidget);
  });

  testWidgets('відкритий застосунок: екран одразу, без PIN', (tester) async {
    await start(tester);

    notifications.open(Routes.liability);
    await tester.pumpAndSettle();

    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(LiabilityScreen), findsOneWidget);
    await expectBackGoesHome(tester);
  });

  testWidgets('неправильний PIN ціль не губить', (tester) async {
    await coldStart(tester, Routes.liability);

    await enterPin(tester, '0000');
    expect(find.byType(LockScreen), findsOneWidget);
    await enterPin(tester, testPin);

    expect(find.byType(LiabilityScreen), findsOneWidget);
  });

  testWidgets('вихід без входу й інший користувач очищають ціль', (
    tester,
  ) async {
    await coldStart(tester, Routes.liability);
    final auth = tester.element(find.byType(LockScreen)).read<AuthRepository>();
    expect(auth.notificationTarget, Routes.liability);

    await tapVisible(tester, find.text(S.forgotPin));
    expect(auth.notificationTarget, isNull);

    await auth.login('olena@toolsnap.local', 'secret');
    auth.enterApp();
    await tester.pumpAndSettle();
    expect(auth.notificationTarget, isNull);
    expect(find.byType(LiabilityScreen), findsNothing);
  });
}
