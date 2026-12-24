import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import '../fakes.dart';

/// Перевірки фото: push веде адміністрацію на екран із фото, причиною й рішенням.
void main() {
  late FakeServer server;

  void signInAs(String role) => SharedPreferences.setMockInitialValues({
    'current_user': jsonEncode({...authJson(), 'role': role}),
  });

  Map<String, Object?> check(String id, Map<String, Object?> extra) => {
    'id': id,
    'action': 'return',
    'toolTitle': 'Перфоратор $id',
    'serialNumber': 'SN-$id',
    'userName': 'Андрій Мельник',
    'photoSessionId': 'after-session',
    'previousSessionId': 'before-session',
    'createdAt': '2026-12-24T10:00:00Z',
    'status': 'attention',
    'mismatch': false,
    'damaged': false,
    'findings': <Object?>[],
    ...extra,
  };

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: FakeBiometricService());

  /// Те саме, що робить натискання на push.
  Future<void> open(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(Routes.photoChecks);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    signInAs('admin');
    server = FakeServer()
      ..photoChecks.addAll([
        check('1', {'mismatch': true, 'seenTool': 'пила Makita'}),
        check('2', {
          'damaged': true,
          'findings': [
            {
              'uk': 'Тріщина на корпусі',
              'en': 'A crack on the body',
              'confidence': 0.9,
            },
          ],
        }),
      ]);
  });

  testWidgets('видно причину й обидва фото, рішення йде на сервер', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuPhotoChecks);
    expect(find.text(S.photoCheckMismatch), findsOneWidget);
    expect(find.text(S.photoCheckDamaged), findsOneWidget);

    await tap(tester, 'Перфоратор 2 · SN-2');
    expect(find.textContaining('Тріщина на корпусі (90 %)'), findsOneWidget);
    expect(find.text(S.photoCheckBefore), findsOneWidget);
    expect(find.text(S.photoCheckAfter), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'старе');
    await tap(tester, S.reject);

    expect(server.photoDecisions, [('2', false, 'старе')]);
    expect(find.text('Перфоратор 2 · SN-2'), findsNothing);

    await tap(tester, 'Перфоратор 1 · SN-1');
    expect(find.text(S.photoCheckSeen('пила Makita')), findsOneWidget);
    await tap(tester, S.confirm);
    expect(server.photoDecisions.last, ('1', true, null));
    expect(find.text(S.photoChecksEmpty), findsOneWidget);
  });

  testWidgets('якщо колега вже вирішив, видно причину відмови', (tester) async {
    server.photoCheckDecided = true;
    await start(tester);
    await open(tester);
    await tap(tester, 'Перфоратор 1 · SN-1');
    await tap(tester, S.confirm);
    expect(find.text('Рішення щодо цього фото вже є.'), findsOneWidget);
    expect(server.photoDecisions, isEmpty);
  });

  testWidgets('перше фото інструмента: порівнювати нема з чим', (tester) async {
    server.photoChecks.first['previousSessionId'] = null;
    await start(tester);
    await open(tester);
    await tap(tester, 'Перфоратор 1 · SN-1');
    expect(find.text(S.photoCheckNoPrevious), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets(
    'на вузькому екрані з великим текстом нічого не виходить за межі',
    (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(tester);
      await open(tester);
      await tap(tester, 'Перфоратор 2 · SN-2');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('працівник не бачить пункту й не відкриє екран за адресою', (
    tester,
  ) async {
    signInAs('worker');
    await start(tester);
    await open(tester);
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      Routes.home,
    );
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    expect(find.text(S.menuPhotoChecks), findsNothing);
  });
}
