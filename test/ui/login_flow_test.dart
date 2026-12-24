import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';

import '../fakes.dart';

void main() {
  const lock = AppLockService();
  late FakeBiometricService biometrics;
  late FakeServer server;

  /// Запуск без автоматичного PIN: ці тести перевіряють саме вхід.
  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: biometrics, autoPin: false);

  Future<void> signIn(WidgetTester tester, String password) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'olena@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await tester.pumpAndSettle();
  }

  /// Збережена сесія Олени з PIN-кодом 1234 — як після перезапуску.
  Future<void> seedLockedSession({bool biometric = false}) async {
    FlutterSecureStorage.setMockInitialValues({'refresh_token': 'saved'});
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    await lock.setPin('1234');
    if (biometric) await lock.setBiometricEnabled(true);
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

    expect(find.text(S.loginRequired), findsOneWidget);
    expect(find.text(S.passwordRequired), findsOneWidget);
  });

  testWidgets('пароль можна показати й сховати (В11)', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');

    bool hidden() => tester
        .widget<TextField>(
          find.descendant(
            of: find.byType(TextFormField).at(1),
            matching: find.byType(TextField),
          ),
        )
        .obscureText;

    final startsHidden = hidden();
    await tester.tap(find.byTooltip(S.showPassword));
    await tester.pump();
    final shown = !hidden();
    await tester.tap(find.byTooltip(S.hidePassword));
    await tester.pump();

    expect(startsHidden, isTrue);
    expect(shown, isTrue);
    expect(hidden(), isTrue);
  });

  test('підпис дзвіночка називає кількість (В10)', () {
    expect(S.notificationsWithCount(0), 'Сповіщення: нових немає');
    expect(S.notificationsWithCount(1), 'Сповіщення: 1 нове');
    expect(S.notificationsWithCount(3), 'Сповіщення: 3 нові');
    expect(S.notificationsWithCount(5), 'Сповіщення: 5 нових');
    expect(S.notificationsWithCount(12), 'Сповіщення: 12 нових');
    expect(S.notificationsWithCount(22), 'Сповіщення: 22 нові');
  });

  testWidgets('невірний пароль показує помилку й лишає на логіні', (
    tester,
  ) async {
    await start(tester);

    await signIn(tester, 'wrong');

    expect(find.text(S.loginWrongCredentials), findsOneWidget);
    expect(find.text(S.pinCreate), findsNothing);
  });

  testWidgets('блокування після невдач пояснюється, а не «не вдалося увійти»', (
    tester,
  ) async {
    await start(tester);
    server.loginLocked = true;

    await signIn(tester, 'wrong');

    expect(find.text(S.tooManyAttempts), findsOneWidget);
    expect(find.text(S.pinCreate), findsNothing);
  });

  testWidgets('перший вхід: PIN обов\'язковий, пропустити не можна', (
    tester,
  ) async {
    await start(tester);
    await signIn(tester, 'secret');

    // Одразу створення PIN — без запитань і без кнопки «назад».
    expect(find.text(S.pinCreate), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(find.byTooltip('Відкрити меню навігації'), findsNothing);

    // Системна «назад» теж не випускає.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(S.pinCreate), findsOneWidget);

    // Повтор не збігся — починаємо заново.
    await enterPin(tester, '1234');
    expect(find.text(S.pinRepeat), findsOneWidget);
    await enterPin(tester, '4321');
    expect(find.text(S.pinMismatch), findsOneWidget);

    await enterPin(tester, '1234');
    await enterPin(tester, '1234');

    // Біометрії на пристрої немає — питання про неї не ставимо.
    expect(find.text(S.biometricOfferTitle), findsNothing);
    expect(find.text(S.homeHello), findsOneWidget);
    expect(await lock.verify('1234'), PinCheck.correct);
  });

  testWidgets('після створення PIN пропонуємо біометрію (Так / Ні)', (
    tester,
  ) async {
    biometrics.available = true;
    await start(tester);
    await signIn(tester, 'secret');
    await enterPin(tester, '1234');
    await enterPin(tester, '1234');

    expect(find.text(S.biometricOfferTitle), findsOneWidget);
    await tester.tap(find.text(S.yes));
    await tester.pumpAndSettle();

    expect(find.text(S.homeHello), findsOneWidget);
    expect(await lock.biometricEnabled(), isTrue);
  });

  testWidgets('сесія без PIN (зі старої версії) теж веде на створення PIN', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'refresh_token': 'saved'});
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });

    await start(tester);

    expect(find.text(S.pinCreate), findsOneWidget);
  });

  testWidgets('наступне відкриття: екран PIN, помилка з трусінням, вхід', (
    tester,
  ) async {
    await seedLockedSession();
    await start(tester);

    // Ні пошти, ні пароля — лише PIN.
    expect(find.text(S.pinEnter), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    // Біометрію вимкнено — кнопки для неї немає.
    expect(find.byTooltip(S.signInWithBiometrics), findsNothing);

    for (final digit in '0000'.split('')) {
      await tester.tap(find.byKey(ValueKey('pin-$digit')));
      await tester.pump();
    }
    // Посеред анімації індикатори зсунуті вбік.
    await tester.pump(const Duration(milliseconds: 60));
    final shifted = tester.widget<Transform>(
      find
          .ancestor(
            of: find.bySemanticsLabel(
              RegExp(RegExp.escape(S.pinEntered(0, 4))),
            ),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(shifted.transform.getTranslation().x, isNot(0));
    await tester.pumpAndSettle();
    expect(find.text('Неправильний PIN. Залишилось спроб: 4'), findsOneWidget);

    await enterPin(tester, '1234');
    expect(find.text(S.homeHello), findsOneWidget);
  });

  testWidgets('5 неправильних PIN — на вхід поштою, все стерто', (
    tester,
  ) async {
    await seedLockedSession();
    await start(tester);

    for (var i = 0; i < AppLockService.maxAttempts; i++) {
      await enterPin(tester, '0000');
    }

    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
    expect(await lock.hasPin(), isFalse);
    expect(
      await const FlutterSecureStorage().read(key: 'refresh_token'),
      isNull,
    );
  });

  testWidgets('біометрія пропонується першою й відкриває без PIN', (
    tester,
  ) async {
    biometrics.available = true;
    await seedLockedSession(biometric: true);

    await start(tester);

    expect(find.text(S.homeHello), findsOneWidget);
  });

  testWidgets('біометрія не вдалася — PIN і кнопка повторити біометрію', (
    tester,
  ) async {
    biometrics
      ..available = true
      ..succeeds = false;
    await seedLockedSession(biometric: true);
    await start(tester);

    expect(find.text(S.pinEnter), findsOneWidget);

    // Повторна спроба біометрії з екрана PIN.
    biometrics.succeeds = true;
    await tester.tap(find.byTooltip(S.signInWithBiometrics));
    await tester.pumpAndSettle();
    expect(find.text(S.homeHello), findsOneWidget);
  });

  testWidgets('біометрію ввімкнено, але на пристрої вона зникла — лише PIN', (
    tester,
  ) async {
    await seedLockedSession(biometric: true);
    await start(tester);

    expect(find.text(S.pinEnter), findsOneWidget);
    expect(find.byTooltip(S.signInWithBiometrics), findsNothing);
    await enterPin(tester, '1234');
    expect(find.text(S.homeHello), findsOneWidget);
  });

  testWidgets('«Забули PIN?» — повний вихід і створення нового PIN', (
    tester,
  ) async {
    await seedLockedSession();
    await start(tester);

    await tester.tap(find.text(S.forgotPin));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
    expect(await lock.hasPin(), isFalse);

    await signIn(tester, 'secret');
    expect(find.text(S.pinCreate), findsOneWidget);
  });

  testWidgets(
    'профіль: змінити PIN (старий → новий двічі); вимкнути не можна',
    (tester) async {
      biometrics.available = true;
      await seedLockedSession();
      await start(tester);
      await enterPin(tester, '1234');
      await openFromDrawer(tester, S.menuProfile);

      // У профілі лише зміна PIN і перемикач біометрії.
      expect(find.text(S.pinChangeAction), findsOneWidget);
      expect(find.text(S.biometricLogin), findsOneWidget);
      expect(find.textContaining('Вимкнути'), findsNothing);

      await tapVisible(tester, find.text(S.pinChangeAction));
      expect(find.text(S.pinCurrent), findsOneWidget);
      await enterPin(tester, '9999');
      expect(find.text(S.pinWrong(4)), findsOneWidget);
      await enterPin(tester, '1234');
      await enterPin(tester, '5678');
      await enterPin(tester, '5678');

      expect(find.text(S.pinChanged), findsOneWidget);
      expect(find.text(S.pinChangeAction), findsOneWidget);
      expect(await lock.verify('5678'), PinCheck.correct);
    },
  );

  testWidgets('«Вийти» в профілі прибирає PIN і біометрію', (tester) async {
    biometrics.available = true;
    await seedLockedSession(biometric: true);
    await start(tester);
    await openFromDrawer(tester, S.menuProfile);

    await tapVisible(tester, find.text(S.signOut));

    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
    expect(await lock.hasPin(), isFalse);
    expect(await lock.biometricEnabled(), isFalse);
  });
}
