import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;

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

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: FakeBiometricService());

  testWidgets('дзвіночок показує борг і веде до відповідальності', (
    tester,
  ) async {
    server.liabilities.add(server.liability(id: 'li-1'));
    await start(tester);

    // Підпис дзвіночка тепер називає кількість (В10).
    final bell = find.byTooltip(S.notificationsWithCount(1));
    expect(find.descendant(of: bell, matching: find.text('1')), findsOneWidget);

    await tester.tap(bell);
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.noticeDebt('740\u00A0₴')));
    await tester.pumpAndSettle();

    expect(find.text(S.debtTotal('740\u00A0₴')), findsOneWidget);
    // Прочитане більше не рахується.
    expect(find.descendant(of: bell, matching: find.text('1')), findsNothing);
  });

  testWidgets('скрінрідер чує кількість, а не лише число на значку', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    server.liabilities.add(server.liability(id: 'li-1'));
    await start(tester);

    final node = tester.getSemantics(
      find.byTooltip(S.notificationsWithCount(1)),
    );
    expect(node.tooltip, S.notificationsWithCount(1));
    // Інакше «1» зі значка стає назвою кнопки й заступає підпис.
    expect(node.label, isEmpty);
    semantics.dispose();
  });

  testWidgets('квитанція без опису не надсилається, з описом - надсилається', (
    tester,
  ) async {
    server.liabilities.add(server.liability(id: 'li-1'));
    await start(tester);
    await openFromDrawer(tester, S.menuLiability);
    await tester.tap(find.text(S.liabilityDamaged));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.receiptSend));
    expect(find.text(S.receiptIncomplete), findsOneWidget);
    expect(server.actions, isEmpty);

    await tester.enterText(find.byType(TextField), 'Оплатив на картку');
    await tapVisible(tester, find.text(S.receiptSend));

    expect(server.actionTypes, ['liability.claim']);
    expect(server.data('liability.claim'), containsPair('liabilityId', 'li-1'));
    expect(server.files('liability.claim'), ['receipt image/jpeg']);
    expect(find.text(S.receiptSent), findsOneWidget);
    expect(find.text(S.liabilityPending), findsOneWidget);
    // Поки квитанція на розгляді, другу надіслати не можна.
    expect(find.text(S.receiptSend), findsNothing);
  });

  testWidgets('у «Моїх інструментах» боргу не видно', (tester) async {
    server.liabilities.add(server.liability(id: 'li-1'));
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    expect(find.textContaining('740.00'), findsNothing);
    expect(find.textContaining('Борг'), findsNothing);
  });

  testWidgets('в історії є події з транспортом', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuHistory);

    await tester.scrollUntilVisible(
      find.text(S.historyVehicleTook).first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(S.historyVehicleTook), findsWidgets);
  });
}
