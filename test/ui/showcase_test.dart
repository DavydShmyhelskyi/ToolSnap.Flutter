import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/subscription_repository.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';
import 'package:toolsnap_mobile/data/sync/sync_service.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import '../fakes.dart';

/// Режим презентації: приклади окремо, справжні дані й черга недоторкані.
void main() {
  late FakeServer server;
  late LocalDatabase database;
  late FakePushService push;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': 'owner'}),
    });
    server = FakeServer()..modules = ['work_time'];
    database = LocalDatabase.inMemory();
    push = FakePushService(configured: true);
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: database,
    push: push,
  );

  BuildContext context(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first);

  Future<void> openMode(WidgetTester tester) async {
    GoRouter.of(context(tester)).go(Routes.showcase);
    await tester.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester tester) async {
    await openMode(tester);
    await tapVisible(tester, find.byType(Switch));
  }

  testWidgets('вмикається одним перемикачем; вихід повертає справжні дані', (
    tester,
  ) async {
    await start(tester);
    await toggle(tester);

    // Одразу головний екран від імені працівника з презентації.
    expect(find.text('Андрій Мельник'), findsOneWidget);
    expect(find.text(S.showcaseBanner), findsOneWidget);
    // Склад презентації сервер переносить туди, де телефон.
    expect(server.bodies['/showcase'], {
      'latitude': 50.4501,
      'longitude': 30.5234,
    });
    // Справжня копія на телефоні лишилася як була.
    expect(
      database.records('tools').any((r) => r['serialNumber'] == 'SHOW-1'),
      isFalse,
    );
    expect(database.records('tools'), isNotEmpty);

    await toggle(tester);
    GoRouter.of(context(tester)).go(Routes.home);
    await tester.pumpAndSettle();
    expect(find.text('Олена Коваль'), findsOneWidget);
    expect(find.text(S.showcaseBanner), findsNothing);
    final subscription = context(tester).read<SubscriptionRepository>();
    expect(subscription.modules, {'work_time'});
  });

  testWidgets(
    'невідправлена справжня дія чекає виходу й не йде в презентацію',
    (tester) async {
      await start(tester);
      final store = context(tester).read<LocalStore>();
      final sync = context(tester).read<SyncService>();
      // Сервер на час показу не приймає саме справжню синхронізацію.
      server.refusesEverySync = true;
      store.add(ActionType.toolReturn, {
        'toolId': drillId,
        'locationId': 'loc-1',
      }, label: 'справжня');
      server.realCalls.clear();
      server.rejections.clear();
      await toggle(tester);

      expect(store.actions, isEmpty);
      store.add(ActionType.toolReturn, {
        'toolId': 'show-tool',
        'locationId': 'loc-1',
      }, label: 'вигадана');
      await sync.sync();
      await tester.pumpAndSettle();
      expect(
        server.showcaseActions.single['data'],
        containsPair('toolId', 'show-tool'),
      );

      server.refusesEverySync = false;
      await toggle(tester);
      expect(
        server.actions.where(
          (a) => (a['data']! as Map)['toolId'] == 'show-tool',
        ),
        isEmpty,
      );
      expect(store.userId, meId);
    },
  );

  testWidgets('пристрій для push у презентації не реєструється', (
    tester,
  ) async {
    await start(tester);
    await toggle(tester);
    await context(tester).read<SyncService>().sync();
    await tester.pumpAndSettle();

    expect(server.showcaseCalls.where((c) => c.contains('fcm-token')), isEmpty);
  });

  testWidgets('скидання: нові люди, той самий вибір; чуже скидання вимикає', (
    tester,
  ) async {
    await start(tester);
    await toggle(tester);
    await openMode(tester);
    await tapVisible(tester, find.text('Олена Ковальчук'));
    final auth = context(tester).read<AuthRepository>();
    expect(auth.user?.id, 'boss-1');

    await tapVisible(tester, find.text(S.showcaseReset));
    await tester.tap(find.widgetWithText(FilledButton, S.showcaseReset));
    await tester.pumpAndSettle();
    expect(auth.user?.id, 'boss-2');
    // Під час скидання жодна синхронізація не пішла в справжню компанію із записом.
    expect(server.actions, isEmpty);

    // Приклади скинули з панелі: телефон сам вертається до справжніх даних.
    server.showcaseRound++;
    await context(tester).read<SyncService>().sync();
    await tester.pumpAndSettle();
    expect(auth.inShowcase, isFalse);
    expect(auth.user?.id, meId);
  });

  testWidgets('вихід з облікового запису закриває справжню сесію', (
    tester,
  ) async {
    await start(tester);
    await toggle(tester);
    final auth = context(tester).read<AuthRepository>();
    await auth.logout();
    await tester.pumpAndSettle();

    expect(auth.inShowcase, isFalse);
    expect(find.text(S.loginTitle), findsOneWidget);
  });

  testWidgets('вимкнений під час показу телефон здає справжню чергу', (
    tester,
  ) async {
    await start(tester);
    final store = context(tester).read<LocalStore>();
    server.refusesEverySync = true;
    final real = store.add(ActionType.toolReturn, {
      'toolId': drillId,
      'locationId': 'loc-1',
    }, label: 'справжня');
    await toggle(tester);
    server
      ..refusesEverySync = false
      ..disabled = true;
    await context(tester).read<SyncService>().sync();
    await tester.pumpAndSettle();

    expect(server.reviewed.single['id'], real.id);
    expect(find.text(S.loginTitle), findsOneWidget);
    expect(database.records('tools'), isEmpty);
  });

  testWidgets('без зв\'язку пояснює й лишає справжні дані', (tester) async {
    await start(tester);
    server.offline = true;
    await toggle(tester);

    expect(find.text(S.noConnection), findsOneWidget);
    expect(context(tester).read<AuthRepository>().inShowcase, isFalse);
    expect(context(tester).read<LocalStore>().hasData, isTrue);
  });

  testWidgets('перемикач у профілі бачить лише керівництво', (tester) async {
    Future<void> profile() async {
      GoRouter.of(context(tester)).go(Routes.profile);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
    }

    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    await start(tester);
    await profile();
    expect(find.text(S.quickLogin), findsOneWidget);
    expect(find.text(S.showcaseTitle), findsNothing);
  });
}
