// Наскрізний сценарій швидкого входу на пристрої:
// пароль → створення PIN → «перезапуск» → невірний PIN → правильний PIN.
//
// Запуск: flutter test integration_test/pin_login_test.dart -d <пристрій>

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/pin_service.dart';

import '../test/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('пароль → створення PIN → перезапуск → вхід за PIN', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final server = FakeServer();

    Future<void> launch() => pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      phoneSurface: false,
    );

    // --- Перший запуск: вхід паролем і створення PIN-коду
    await launch();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'olena@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await tester.pumpAndSettle();

    expect(find.text(S.quickLoginOfferTitle), findsOneWidget);
    await tester.tap(find.text(S.setUp));
    await tester.pumpAndSettle();

    expect(find.text(S.pinCreate), findsOneWidget);
    await enterPin(tester, '2580');
    expect(find.text(S.pinRepeat), findsOneWidget);
    await enterPin(tester, '2580');

    expect(find.text(S.homeSubtitle), findsOneWidget);
    expect(await const PinService().hasPin(), isTrue);

    // --- «Перезапуск»: стара копія застосунку зникає, нова читає сховище
    await tester.pumpWidget(const SizedBox.shrink());
    await launch();

    // Пароль більше не питають — лише PIN.
    expect(find.text(S.pinEnter), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Олена Коваль'), findsOneWidget);

    await enterPin(tester, '1111');
    expect(find.text(S.pinWrong(PinService.maxAttempts - 1)), findsOneWidget);
    expect(find.text(S.homeSubtitle), findsNothing);

    await enterPin(tester, '2580');
    expect(find.text(S.homeSubtitle), findsOneWidget);

    // Сесія справжня: екран із даними сервера відкривається.
    await openFromDrawer(tester, S.menuMyTools);
    expect(find.text(S.toolCount(1)), findsOneWidget);
  });
}
