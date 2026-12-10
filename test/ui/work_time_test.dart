import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';

import '../fakes.dart';

/// Модуль «Робочий час»: пункт меню лише з увімкненим модулем, зміна з
/// перервою, позначки без зв'язку.
void main() {
  late FakeServer server;
  late LocalDatabase database;
  late FakeConnectivity connectivity;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    database = LocalDatabase.inMemory();
    connectivity = FakeConnectivity();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: database,
    connectivity: connectivity,
  );

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Відкрити меню навігації'));
    await tester.pumpAndSettle();
  }

  testWidgets('без увімкненого модуля пункту «Робочий час» немає', (
    tester,
  ) async {
    await start(tester);
    await openDrawer(tester);
    expect(find.widgetWithText(ListTile, S.menuWorkTime), findsNothing);
  });

  testWidgets('зміна з перервою: позначки йдуть на сервер і видно в табелі', (
    tester,
  ) async {
    server.modules = ['work_time'];
    await start(tester);
    await openFromDrawer(tester, S.menuWorkTime);

    expect(find.text(S.shiftNotStarted), findsOneWidget);
    await tapVisible(tester, find.text(S.shiftStart));
    expect(find.textContaining('На зміні з'), findsOneWidget);
    expect(server.actionTypes, ['shift.start']);
    expect(server.data('shift.start')['locationId'], isNotNull);

    await tapVisible(tester, find.text(S.breakStart));
    expect(find.text(S.shiftOnBreak), findsOneWidget);
    await tapVisible(tester, find.text(S.breakEnd));

    await tapVisible(tester, find.text(S.shiftEnd));
    // Підтвердження в діалозі.
    await tester.tap(find.widgetWithText(FilledButton, S.shiftEnd).last);
    await tester.pumpAndSettle();

    expect(server.actionTypes, [
      'shift.start',
      'break.start',
      'break.end',
      'shift.end',
    ]);
    expect(find.text(S.shiftNotStarted), findsOneWidget);
    expect(find.textContaining('перерв: 1'), findsOneWidget);
  });

  testWidgets('без зв\'язку зміна починається й чекає відправлення', (
    tester,
  ) async {
    server.modules = ['work_time'];
    await start(tester);
    server.offline = true;
    await openFromDrawer(tester, S.menuWorkTime);

    await tapVisible(tester, find.text(S.shiftStart));
    expect(find.textContaining('На зміні з'), findsOneWidget);
    expect(find.textContaining(S.shiftPending), findsOneWidget);
    expect(server.actions, isEmpty);

    server.offline = false;
    connectivity.restore();
    await tester.pumpAndSettle();

    expect(server.actionTypes, ['shift.start']);
    expect(find.textContaining(S.shiftPending), findsNothing);
    expect(find.textContaining('На зміні з'), findsOneWidget);
  });
}
