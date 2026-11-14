// Наскрізний сценарій на пристрої: вхід → взяти → передати → повернути.
//
// Застосунок справжній, сервер підроблений (test/fakes.dart): живий API
// потребує бази, локації поруч і робочого ключа Gemini, а тест має бути
// відтворюваним.
//
// Запуск: flutter test integration_test -d <пристрій>

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/models/transfer_models.dart';

import '../test/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('вхід → взяти → передати → повернути', (tester) async {
    // Чисте сховище: сценарій починається з екрана входу.
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final server = FakeServer();

    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      phoneSurface: false,
      autoPin: false,
    );

    /// Знімає фото, чекає розпізнавання й відкриває вибір інструмента.
    Future<void> captureAndChoose(String action, String toolLabel) async {
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.camera));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.recognize));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byType(DropdownButtonFormField<Tool?>));
      await tester.tap(find.text(toolLabel).last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(S.confirm));
    }

    // --- Вхід
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'olena@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, S.signIn));
    await tester.pumpAndSettle();
    // PIN обов'язковий; сам швидкий вхід перевіряє pin_login_test.dart.
    await enterPin(tester, testPin);
    await enterPin(tester, testPin);
    expect(find.text(S.homeSubtitle), findsOneWidget);

    // --- Взяти запасний перфоратор
    await captureAndChoose(S.takeTool, 'S/N: BSH-0099 · 5000.00 грн');
    expect(server.held, {drillId, spareDrillId});
    // Після запису — «Мої інструменти» вже з двома інструментами.
    expect(find.text(S.toolCount(2)), findsOneWidget);
    expect(find.text('S/N: BSH-0099'), findsOneWidget);

    // --- Передати його Іванові
    await tester.tap(find.text('S/N: BSH-0099'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.transferTool));
    await tester.tap(find.byType(DropdownButtonFormField<AppUser>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Іван Петренко').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, S.sendTransfer));
    await tester.pumpAndSettle();

    expect(server.transfers.single['toolId'], spareDrillId);
    expect(server.transfers.single['toUserId'], ivanId);

    // Запит видно в «Передачах» зі статусом «Очікує».
    await openFromDrawer(tester, S.menuTransfers);
    expect(find.text('Перфоратор — BSH-0099'), findsOneWidget);
    expect(find.text(S.statusPending), findsOneWidget);

    // --- Повернути той самий інструмент
    await openFromDrawer(tester, S.menuHome);
    await captureAndChoose(S.returnTool, 'S/N: BSH-0099 · 5000.00 грн');

    expect(server.held, {drillId});
    expect(find.text(S.toolCount(1)), findsOneWidget);
    expect(find.text('S/N: BSH-0099'), findsNothing);

    // Обидві події є в історії.
    await openFromDrawer(tester, S.menuHistory);
    expect(find.text(S.historyReturned), findsOneWidget);
    expect(find.text(S.historyTook), findsNWidgets(2));
  });
}
