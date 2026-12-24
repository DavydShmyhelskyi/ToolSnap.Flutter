import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    server = FakeServer();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    autoPin: false,
  );

  Future<void> fill(WidgetTester tester, List<String> values) async {
    for (final (index, value) in values.indexed) {
      final field = find.byType(TextFormField).at(index);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }
  }

  testWidgets('власник компанії реєструється й переходить до створення PIN', (
    tester,
  ) async {
    await start(tester);
    await tapVisible(tester, find.text(S.registerCompany));

    await fill(tester, [
      'Петро Власник компанії',
      'Будова',
      'petro@example.com',
      'Secret12',
      'Secret12',
    ]);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, S.registerAction),
    );

    expect(server.bodies['/auth/register']!['companyName'], 'Будова');
    expect(find.text(S.pinCreate), findsOneWidget);
  });

  testWidgets('зайнята пошта: повідомлення, екран лишається', (tester) async {
    await start(tester);
    await tapVisible(tester, find.text(S.registerCompany));

    await fill(tester, [
      'Петро',
      '',
      'taken@example.com',
      'Secret12',
      'Secret12',
    ]);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, S.registerAction),
    );

    expect(find.text(S.registerEmailTaken), findsOneWidget);
  });

  testWidgets('вхід логіном: тимчасовий пароль треба змінити перед усім', (
    tester,
  ) async {
    server.temporaryPassword = true;
    await start(tester);

    await fill(tester, ['olena.k', 'secret']);
    await tapVisible(tester, find.widgetWithText(FilledButton, S.signIn));

    expect(server.bodies['/auth/login']!['login'], 'olena.k');
    expect(find.text(S.temporaryPasswordHint), findsOneWidget);
    expect(find.text(S.pinCreate), findsNothing);
    // Пристрій для push реєструється лише після зміни пароля.
    expect(server.writes, isEmpty);

    await fill(tester, ['secret', 'My-own-pass1', 'My-own-pass1']);
    await tapVisible(tester, find.widgetWithText(FilledButton, S.savePassword));

    expect(server.password, 'My-own-pass1');
    expect(find.text(S.pinCreate), findsOneWidget);
  });
}
