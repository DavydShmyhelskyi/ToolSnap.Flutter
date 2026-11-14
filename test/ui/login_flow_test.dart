import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/pin_service.dart';

import '../fakes.dart';

void main() {
  late FakeBiometricService biometrics;
  late FakeServer server;

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: biometrics);

  /// Вхід паролем; на пропозицію швидкого входу відповідає [setUpPin].
  Future<void> signIn(
    WidgetTester tester,
    String password, {
    bool setUpPin = false,
  }) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'olena@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await tester.pumpAndSettle();
    if (find.text(S.quickLoginOfferTitle).evaluate().isEmpty) return;
    await tester.tap(find.text(setUpPin ? S.setUp : S.notNow));
    await tester.pumpAndSettle();
  }

  /// Збережена сесія Олени з PIN-кодом 1234 — як після перезапуску.
  Future<void> seedLockedSession({bool biometric = false}) async {
    FlutterSecureStorage.setMockInitialValues({'refresh_token': 'saved'});
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
      'biometric_enabled': biometric,
    });
    await const PinService().setPin('1234');
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    biometrics = FakeBiometricService();
    server = FakeServer();
  });

  testWidgets('без сесії відкривається логін; порожні поля не проходять', (
    tester,
  ) async {
    await start(tester);

    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await tester.pumpAndSettle();

    expect(find.text(S.emailRequired), findsOneWidget);
    expect(find.text(S.passwordRequired), findsOneWidget);
  });

  testWidgets('невірний пароль показує помилку й лишає на логіні', (
    tester,
  ) async {
    await start(tester);

    await signIn(tester, 'wrong');

    expect(find.text(S.loginWrongCredentials), findsOneWidget);
    expect(find.text(S.homeSubtitle), findsNothing);
  });

  testWidgets('вхід без PIN → головна → профіль → вихід', (tester) async {
    await start(tester);

    await signIn(tester, 'secret');
    expect(find.text(S.homeSubtitle), findsOneWidget);

    await openFromDrawer(tester, S.menuProfile);
    expect(find.text('olena@example.com'), findsOneWidget);
    expect(find.text('Працівник'), findsOneWidget);
    // Без PIN-коду перемикача біометрії немає.
    expect(find.text(S.pinCreateAction), findsOneWidget);
    expect(find.text(S.biometricLogin), findsNothing);

    await tapVisible(tester, find.text(S.signOut));
    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
  });

  testWidgets('після входу: створення PIN і пропозиція біометрії', (
    tester,
  ) async {
    biometrics.available = true;
    await start(tester);

    await signIn(tester, 'secret', setUpPin: true);
    expect(find.text(S.pinCreate), findsOneWidget);

    // Повтор не збігся — починаємо заново.
    await enterPin(tester, '1234');
    expect(find.text(S.pinRepeat), findsOneWidget);
    await enterPin(tester, '4321');
    expect(find.text(S.pinMismatch), findsOneWidget);

    await enterPin(tester, '1234');
    await enterPin(tester, '1234');
    expect(find.text(S.biometricOfferTitle), findsOneWidget);
    await tester.tap(find.text(S.enable));
    await tester.pumpAndSettle();

    expect(find.text(S.homeSubtitle), findsOneWidget);
    expect(await const PinService().hasPin(), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('biometric_enabled'), isTrue);
  });

  testWidgets('перезапуск із PIN: екран коду, помилка, правильний код', (
    tester,
  ) async {
    await seedLockedSession();
    await start(tester);

    expect(find.text(S.pinEnter), findsOneWidget);
    expect(find.text(S.homeSubtitle), findsNothing);

    await enterPin(tester, '0000');
    expect(find.text(S.pinWrong(4)), findsOneWidget);

    await enterPin(tester, '1234');
    expect(find.text(S.homeSubtitle), findsOneWidget);
  });

  testWidgets('перебір PIN повертає на вхід паролем', (tester) async {
    await seedLockedSession();
    await start(tester);

    for (var i = 0; i < PinService.maxAttempts; i++) {
      await enterPin(tester, '0000');
    }

    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
    expect(await const PinService().hasPin(), isFalse);
  });

  testWidgets('біометрія відкриває застосунок без введення PIN', (
    tester,
  ) async {
    biometrics.available = true;
    await seedLockedSession(biometric: true);

    await start(tester);

    expect(find.text(S.homeSubtitle), findsOneWidget);
  });

  testWidgets('біометрія не спрацювала — лишається PIN', (tester) async {
    biometrics
      ..available = true
      ..succeeds = false;
    await seedLockedSession(biometric: true);
    await start(tester);

    expect(find.text(S.pinEnter), findsOneWidget);
    expect(find.byTooltip(S.signInWithBiometrics), findsOneWidget);

    await enterPin(tester, '1234');
    expect(find.text(S.homeSubtitle), findsOneWidget);
  });

  testWidgets('«Увійти з паролем» з екрана PIN завершує сесію', (tester) async {
    await seedLockedSession();
    await start(tester);

    await tester.tap(find.text(S.signInWithPassword));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
    expect(server.writes, isEmpty);
  });

  testWidgets('профіль: зміна PIN потребує поточного; вимкнення прибирає', (
    tester,
  ) async {
    await seedLockedSession();
    await start(tester);
    await enterPin(tester, '1234');
    await openFromDrawer(tester, S.menuProfile);

    await tapVisible(tester, find.text(S.pinChangeAction));
    expect(find.text(S.pinCurrent), findsOneWidget);
    await enterPin(tester, '1234');
    await enterPin(tester, '5678');
    await enterPin(tester, '5678');
    expect(find.text(S.pinChanged), findsOneWidget);
    expect(await const PinService().verify('5678'), PinCheck.correct);

    await tapVisible(tester, find.text(S.pinRemoveAction));
    await tester.tap(find.text(S.turnOff));
    await tester.pumpAndSettle();
    expect(await const PinService().hasPin(), isFalse);
    expect(find.text(S.pinCreateAction), findsOneWidget);
  });
}
