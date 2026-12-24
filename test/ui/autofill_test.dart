import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'вхід: пошта й пароль — одна група, збереження лише після успіху',
    (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.textInput,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      await pumpApp(
        tester,
        server: FakeServer(),
        biometrics: FakeBiometricService(),
      );

      final fields = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(AutofillGroup),
              matching: find.byType(TextField),
            ),
          )
          .toList();
      expect(fields.first.autofillHints, contains(AutofillHints.email));
      expect(fields.last.autofillHints, [AutofillHints.password]);

      await tester.enterText(find.byType(TextField).first, 'ivan@example.com');
      await tester.enterText(find.byType(TextField).last, 'secret');
      await tapVisible(tester, find.text(S.signIn));

      expect(calls, contains('TextInput.finishAutofillContext'));
    },
  );
}
