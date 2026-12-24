import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';

import '../fakes.dart';

/// Підтвердження входу в панель у телефоні.
void main() {
  late FakeServer server;

  void signedIn(String role) {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': role}),
      'tour_seen_$meId': true,
    });
  }

  setUp(() {
    server = FakeServer();
    signedIn('owner');
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: LocalDatabase.inMemory(),
  );

  Future<void> open(WidgetTester tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuAdminLogin);
  }

  Future<void> enter(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.tap(find.text(S.adminLoginFind));
    await tester.pumpAndSettle();
  }

  testWidgets('код → видно браузер і час → підтвердити', (tester) async {
    await open(tester);

    await enter(tester, '123456');
    expect(find.text(S.adminLoginRequest), findsOneWidget);
    expect(find.text(S.adminLoginBrowser('Chrome · Windows')), findsOneWidget);
    expect(find.text(S.adminLoginWarning), findsOneWidget);

    await tester.tap(find.text(S.adminLoginApprove));
    await tester.pumpAndSettle();

    expect(server.adminLoginDecisions, ['approve']);
    expect(find.text(S.adminLoginApproved), findsOneWidget);
  });

  testWidgets('запит можна відхилити', (tester) async {
    await open(tester);
    await enter(tester, '123456');

    await tester.tap(find.text(S.adminLoginDeny));
    await tester.pumpAndSettle();

    expect(server.adminLoginDecisions, ['deny']);
    expect(find.text(S.adminLoginDenied), findsOneWidget);
  });

  testWidgets('хибний чи короткий код пояснюється', (tester) async {
    await open(tester);

    await enter(tester, '123');
    expect(find.text(S.adminLoginCodeHint), findsOneWidget);

    await enter(tester, '999999');
    expect(find.text(S.adminLoginNotFound), findsOneWidget);
    expect(server.adminLoginDecisions, isEmpty);
  });

  testWidgets('працівнику пункту меню немає', (tester) async {
    signedIn('worker');
    await start(tester);
    // Пункт переїхав із бокового меню в профіль: там його працівникові теж немає.
    await openFromDrawer(tester, S.menuProfile);
    await tester.scrollUntilVisible(
      find.text(S.signOut),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(S.menuAdminLogin), findsNothing);
  });

  testWidgets('у демо пункту меню немає: панель відкривається після оплати', (
    tester,
  ) async {
    server.subscriptionState = 'demo';
    await start(tester);
    // Пункт переїхав із бокового меню в профіль: там його працівникові теж немає.
    await openFromDrawer(tester, S.menuProfile);
    await tester.scrollUntilVisible(
      find.text(S.signOut),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(S.menuAdminLogin), findsNothing);
  });

  testWidgets(
    'розробнику застосунку пункт є, і синхронізація даних компанії не запускається',
    (tester) async {
      signedIn('appdeveloper');
      await start(tester);
      await openFromDrawer(tester, S.menuProfile);
      await tester.scrollUntilVisible(
        find.text(S.menuAdminLogin),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text(S.menuAdminLogin), findsOneWidget);
      // Сервер відповів би 403: запитів даних компанії немає.
      expect(server.bodies.containsKey('/sync'), isFalse);
    },
  );
}
