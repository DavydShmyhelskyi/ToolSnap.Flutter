import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';

import '../evidence_helper.dart';
import '../fakes.dart';

void main() {
  late FakeServer server;
  void role(String r) => SharedPreferences.setMockInitialValues({
    'current_user': jsonEncode({...authJson(), 'role': r}),
  });
  setUp(() {
    S.use('uk');
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    role('worker');
    server = FakeServer()
      ..modules = ['work_time', 'work_report', 'tool_rental'];
  });
  tearDown(() => S.use('uk'));
  Future<void> start(WidgetTester t) =>
      pumpApp(t, server: server, biometrics: FakeBiometricService());
  BuildContext c(WidgetTester t) => t.element(find.byType(Scaffold).first);

  testWidgets('після миттєвої відмови зняте лишається у формі', (tester) async {
    server.rejections['vehicle.return'] = 'Пробіг менший за попередній.';
    await start(tester);
    await openFromDrawer(tester, S.menuVehicles);
    await tapVisible(tester, find.text(S.vehicleReturn));
    await tester.tap(find.byType(SimpleDialogOption).first);
    await tester.pumpAndSettle();
    await passEvidence(tester);
    await tapVisible(tester, find.text(S.vehicleReturn));
    await tester.tap(find.byType(SimpleDialogOption).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsWidgets);
  });

  testWidgets('репорт під час блокування доходить до сервера один раз', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuVehicles);
    await tapVisible(tester, find.text(S.reportDamage));
    await tester.enterText(
      find
          .descendant(
            of: find.byType(DamageReportScreen),
            matching: find.byType(TextField),
          )
          .first,
      'бампер',
    );
    await tapVisible(tester, find.text('${S.camera} (0)'));
    await tester.ensureVisible(find.text(S.damageSend));
    await tester.tap(find.text(S.damageSend));
    c(tester).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    await enterPin(tester, testPin);
    await tester.pumpAndSettle();
    if (find.byType(DamageReportScreen).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text(S.damageSend));
    }
    await tester.pumpAndSettle();
    expect(server.actionTypes.where((t) => t == 'damage.report').length, 1);
  });
}
