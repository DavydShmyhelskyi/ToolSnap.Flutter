import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;

  /// Головна → «Повернути» → фото → розпізнавання → екран підтвердження.
  Future<void> openReturnConfirm(WidgetTester tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.returnTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
  });

  testWidgets('пошкодження без опису не приймаємо', (tester) async {
    await openReturnConfirm(tester);

    await tapVisible(tester, find.text(S.damaged));
    await tapVisible(tester, find.text(S.confirm));

    expect(find.text(S.damageNoteRequired), findsOneWidget);
    expect(server.writes.where((w) => w.contains('return')), isEmpty);
  });

  testWidgets('пошкоджений інструмент іде одиночним запитом з описом', (
    tester,
  ) async {
    await openReturnConfirm(tester);

    await tapVisible(tester, find.text(S.damaged));
    await tester.enterText(
      find.widgetWithText(TextFormField, S.damageNote),
      '  Тріснув корпус  ',
    );
    await tapVisible(tester, find.text(S.confirm));

    expect(server.bodies['/tool-assignments/as-1/return'], {
      'returnedLocationId': 'loc-1',
      'returnedDetectedToolId': 'detected-0',
      'damaged': true,
      'damageNote': 'Тріснув корпус',
    });
    // Пакетний запит не потрібен: цілих інструментів у поверненні немає.
    expect(
      server.bodies.containsKey('/tool-assignments/batch/return'),
      isFalse,
    );

    // Інструмент зник зі списку, а борг з'явився в підсумку.
    expect(find.text(S.noTools), findsOneWidget);
    expect(find.text(S.debtLine('7400.00 грн', 1)), findsOneWidget);
  });

  testWidgets('цілий інструмент повертається пакетом, як і раніше', (
    tester,
  ) async {
    await openReturnConfirm(tester);
    await tapVisible(tester, find.text(S.confirm));

    expect(server.bodies.containsKey('/tool-assignments/batch/return'), isTrue);
    expect(server.bodies.containsKey('/tool-assignments/as-1/return'), isFalse);
    expect(find.textContaining('Борг'), findsNothing);
  });

  testWidgets('при взятті перемикача пошкодження немає', (tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();

    expect(find.text(S.setDeadline), findsOneWidget);
    expect(find.text(S.damaged), findsNothing);
  });
}
