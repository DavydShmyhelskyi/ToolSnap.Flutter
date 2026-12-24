import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';

import '../fakes.dart';

/// Демо до оплати, підписка й обмежений доступ.
void main() {
  late FakeServer server;
  late LocalDatabase database;

  void signedIn({String role = 'owner', bool tourSeen = true}) {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': role}),
      if (tourSeen) 'tour_seen_$meId': true,
    });
  }

  setUp(() {
    server = FakeServer();
    database = LocalDatabase.inMemory();
    signedIn();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: database,
  );

  testWidgets(
    'без оплати застосунок працює лише з демо й нічого не питає в сервера',
    (tester) async {
      server.subscriptionState = 'demo';
      await start(tester);

      expect(find.text(S.demoBanner), findsOneWidget);
      await openFromDrawer(tester, S.menuMyTools);
      // Приклади, а не дані компанії.
      expect(find.textContaining('DEMO-0001'), findsOneWidget);
      expect(find.textContaining('BSH-0013'), findsNothing);
      await openFromDrawer(tester, S.menuVehicles);
      expect(find.text('AA0001DM'), findsOneWidget);
      await openFromDrawer(tester, S.menuLiability);
      expect(find.text(S.liabilityDamaged), findsOneWidget);

      expect(server.syncs, 0);
      expect(server.actions, isEmpty);
      expect(database.records('tools'), isEmpty);
    },
  );

  testWidgets('демо: взяти інструмент через готовий приклад розпізнавання', (
    tester,
  ) async {
    server.subscriptionState = 'demo';
    await start(tester);

    await tapVisible(tester, find.text(S.takeTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.recognize));

    // Gemini не викликався: ні сесії, ні завантаження фото.
    expect(server.uploads, isEmpty);
    expect(server.bodies.containsKey('/photo-sessions'), isFalse);
    expect(find.textContaining('Шліфмашина · DeWalt'), findsOneWidget);

    // Інструмент тепер обирають з пошуком (U4), а не з випадного списку.
    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.textContaining('DEMO-0003').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));

    expect(find.text(S.totalLiability), findsOneWidget);
    expect(find.textContaining('DEMO-0003'), findsOneWidget);
    expect(server.actions, isEmpty);
    expect(server.syncs, 0);
  });

  testWidgets(
    'перший вхід у демо показує інструктаж; його можна пропустити й відкрити знову',
    (tester) async {
      signedIn(tourSeen: false);
      server.subscriptionState = 'demo';
      await start(tester);
      // Ознака «інструктаж показано» читається асинхронно.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.tourTitle), findsOneWidget);
      expect(find.text(S.tourSteps.first.$1), findsOneWidget);
      await tester.tap(find.text(S.tourNext));
      await tester.pumpAndSettle();
      expect(find.text(S.tourSteps[1].$1), findsOneWidget);
      await tester.tap(find.text(S.tourSkip));
      await tester.pumpAndSettle();
      expect(find.text(S.tourTitle), findsNothing);

      await openFromDrawer(tester, S.menuTour);
      expect(find.text(S.tourTitle), findsOneWidget);
    },
  );

  testWidgets('оплата замінює демо справжніми даними й показує адресу панелі', (
    tester,
  ) async {
    server.subscriptionState = 'demo';
    await start(tester);

    await tapVisible(tester, find.text(S.demoPay));
    await tapVisible(tester, find.widgetWithText(FilledButton, S.pay).first);

    expect(find.text(S.paymentDoneTitle), findsOneWidget);
    expect(find.text('https://admin.example.test'), findsOneWidget);
    await tester.tap(find.text(S.ok));
    await tester.pumpAndSettle();

    // Демо зникло: справжні дані з сервера.
    expect(find.text(S.demoBanner), findsNothing);
    expect(server.syncs, greaterThan(0));
    await openFromDrawer(tester, S.menuMyTools);
    expect(find.textContaining('BSH-0013'), findsOneWidget);
    expect(find.textContaining('DEMO-0001'), findsNothing);

    // У профілі власника компанії — адреса панелі й пояснення.
    await openFromDrawer(tester, S.menuProfile);
    expect(find.text('https://admin.example.test'), findsOneWidget);
  });

  testWidgets('оплата не пройшла: лишаємось у демо з поясненням', (
    tester,
  ) async {
    server
      ..subscriptionState = 'demo'
      ..paymentWorks = false;
    await start(tester);

    await tapVisible(tester, find.text(S.demoPay));
    await tapVisible(tester, find.widgetWithText(FilledButton, S.pay).first);

    expect(find.text(S.paymentFailed), findsOneWidget);
    expect(find.text(S.paymentDoneTitle), findsNothing);
  });

  testWidgets(
    'після обмеження: перегляд і повернення є, нові видачі заблоковані',
    (tester) async {
      server.subscriptionState = 'restricted';
      await start(tester);

      expect(find.text(S.bannerRestricted), findsOneWidget);
      expect(find.text(S.restrictedHint), findsOneWidget);
      final take = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, S.takeTool),
      );
      expect(take.onPressed, isNull);

      // Повернення з фото працює без розпізнавання: вибір зі списку виданого.
      await tapVisible(tester, find.text(S.returnTool));
      await tapVisible(tester, find.text(S.camera));
      await tapVisible(tester, find.text(S.recognize));
      expect(server.uploads, isEmpty);
      expect(server.bodies.containsKey('/photo-sessions'), isFalse);
      expect(find.text(S.manualHint), findsOneWidget);

      await tapVisible(
        tester,
        find.byType(SearchPickerField<TitledItem>).first,
      );
      await tester.tap(find.text('Перфоратор').last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(S.confirm));

      expect(server.actionTypes, ['tool.return']);
      expect(server.files('tool.return'), ['photo image/jpeg']);
    },
  );

  testWidgets('після обмеження транспорт: брати не можна, повертати можна', (
    tester,
  ) async {
    server.subscriptionState = 'restricted';
    await start(tester);
    await openFromDrawer(tester, S.menuVehicles);

    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(fab.onPressed, isNull);
    final transfer = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, S.transferTool),
    );
    expect(transfer.onPressed, isNull);
    expect(find.widgetWithText(FilledButton, S.vehicleReturn), findsOneWidget);
  });

  testWidgets('працівник бачить обмеження без кнопки оплати', (tester) async {
    signedIn(role: 'worker');
    server.subscriptionState = 'restricted';
    await start(tester);

    expect(find.text(S.bannerRestrictedWorker), findsOneWidget);
    expect(find.text(S.demoPay), findsNothing);
    await tester.tap(find.byTooltip('Відкрити меню навігації'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, S.menuSubscription), findsNothing);
  });

  testWidgets('нагадування: за тиждень до кінця й у додатковий місяць', (
    tester,
  ) async {
    server
      ..subscriptionState = 'active'
      ..subscriptionEnds = DateTime.now()
          .toUtc()
          .add(const Duration(days: 3, hours: 1))
          .toIso8601String();
    await start(tester);
    expect(find.text(S.bannerSubscriptionEnds(3)), findsOneWidget);

    server.subscriptionState = 'grace';
    await openFromDrawer(tester, S.menuQueue);
    await tester.tap(find.byTooltip(S.queueSync));
    await tester.pumpAndSettle();
    await openFromDrawer(tester, S.menuHome);
    expect(find.textContaining('Підписка закінчилась'), findsOneWidget);
  });
}
