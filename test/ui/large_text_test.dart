import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/ui/core/pin_pad.dart';
import 'package:toolsnap_mobile/ui/core/widgets.dart';

import '../fakes.dart';

/// U8: шрифт 2,0 і темна тема на вході, PIN і зйомці — без переповнень. Тест падає сам, якщо
/// Flutter повідомить про переповнення (RenderFlex overflowed) чи інший збій верстки.
void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> withLargeTextAndTheme(
    WidgetTester tester, {
    required bool dark,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    tester.platformDispatcher.platformBrightnessTestValue = dark
        ? Brightness.dark
        : Brightness.light;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  Future<void> signedIn() async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
  }

  for (final dark in [false, true]) {
    final theme = dark ? 'темна тема' : 'світла тема';

    testWidgets('вхід: шрифт 2,0, $theme', (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      await withLargeTextAndTheme(tester, dark: dark);
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        autoPin: false,
      );

      expect(find.text(S.signIn), findsWidgets);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        dark ? Brightness.dark : Brightness.light,
      );
      await tester.ensureVisible(find.byTooltip(S.showPassword));
      await tester.pumpAndSettle();
      expect(find.byTooltip(S.showPassword), findsOneWidget);
    });

    testWidgets('PIN: шрифт 2,0, $theme', (tester) async {
      FlutterSecureStorage.setMockInitialValues({'refresh_token': 'saved'});
      SharedPreferences.setMockInitialValues({
        'current_user': jsonEncode(authJson()),
      });
      await const AppLockService().setPin('1234');
      await withLargeTextAndTheme(tester, dark: dark);
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        autoPin: false,
      );

      expect(find.byType(PinPad), findsOneWidget);
      // Усі десять цифр видно й можна натиснути.
      for (var digit = 0; digit <= 9; digit++) {
        expect(
          find.descendant(
            of: find.byType(PinPad),
            matching: find.text('$digit'),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('зйомка: шрифт 2,0, $theme', (tester) async {
      await signedIn();
      await withLargeTextAndTheme(tester, dark: dark);
      await pumpApp(tester, server: server, biometrics: FakeBiometricService());

      await tapVisible(tester, find.text(S.takeTool));
      await tapVisible(tester, find.text(S.camera));

      await tester.ensureVisible(find.text(S.chooseManually));
      await tester.pumpAndSettle();
      expect(find.text(S.recognize), findsOneWidget);
      expect(find.text(S.chooseManually), findsOneWidget);
    });
  }

  testWidgets('скелет списку: один підпис «Завантаження…» для скрінрідера', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ListSkeleton())),
    );

    expect(find.bySemanticsLabel(S.loading), findsOneWidget);
    handle.dispose();
  });

  testWidgets('спільна помилка: текст і «Повторити»', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorMessage('Немає зв\'язку', onRetry: () => retried = true),
        ),
      ),
    );

    await tester.tap(find.text(S.retry));

    expect(find.text('Немає зв\'язку'), findsOneWidget);
    expect(retried, isTrue);
  });
}
