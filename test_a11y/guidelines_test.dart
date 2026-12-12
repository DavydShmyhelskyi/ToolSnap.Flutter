// Автоматичні перевірки доступності ключових екранів (крок U0 з ToolSnap/docs/ui-ux.md).
//
// Окремий набір: `flutter test test_a11y`. У звичайний `flutter test` він не входить, а в
// CI йде окремим кроком з `continue-on-error` — порушення видно в журналі, але збірка
// не падає. Коли їх виправлять, крок можна зробити обов'язковим.
//
// Тека не `test/`, тож аналізатор не знає, що це тести, і свариться на тестові моки.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../test/fakes.dart';

void main() {
  late FakeServer server;

  /// Правила Flutter: зона дотику Android від 48×48, підпис у кожної активної зони,
  /// контраст тексту за WCAG.
  final guidelines = <String, AccessibilityGuideline>{
    'зона дотику ≥ 48 dp': androidTapTargetGuideline,
    'підписи активних елементів': labeledTapTargetGuideline,
    'контраст тексту': textContrastGuideline,
  };

  void signedIn() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
  }

  /// Екрани: назва → як на нього потрапити.
  final screens = <String, Future<void> Function(WidgetTester)>{
    'вхід': (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        autoPin: false,
      );
    },
    'головний': (tester) async {
      signedIn();
      await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    },
    'мої інструменти': (tester) async {
      signedIn();
      await pumpApp(tester, server: server, biometrics: FakeBiometricService());
      await openFromDrawer(tester, S.menuMyTools);
    },
    'зйомка (взяти)': (tester) async {
      signedIn();
      await pumpApp(tester, server: server, biometrics: FakeBiometricService());
      await tester.tap(find.widgetWithText(FilledButton, S.takeTool));
      await tester.pumpAndSettle();
    },
  };

  setUp(() => server = FakeServer());

  for (final screen in screens.entries) {
    for (final guideline in guidelines.entries) {
      testWidgets('${screen.key}: ${guideline.key}', (tester) async {
        final semantics = tester.ensureSemantics();
        await screen.value(tester);

        await expectLater(tester, meetsGuideline(guideline.value));
        semantics.dispose();
      });
    }
  }
}
