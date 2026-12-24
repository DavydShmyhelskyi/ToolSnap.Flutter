import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/vehicle_models.dart';

import '../evidence_helper.dart';
import '../fakes.dart';

void main() {
  late FakeServer server;

  /// Запускає застосунок із сесією Олени й відкриває «Транспорт».
  Future<void> openVehicles(WidgetTester tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await openFromDrawer(tester, S.menuVehicles);
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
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

  test('розбір числа з комою та невідомих значень сервера', () {
    expect(FuelKind.parse('adblue'), FuelKind.adBlue);
    expect(FuelLogStatus.parse('Archived'), FuelLogStatus.unknown);
  });

  testWidgets('мій транспорт: назва з довідників, категорія, номер', (
    tester,
  ) async {
    await openVehicles(tester);

    expect(find.text('MAN TGS'), findsOneWidget);
    expect(find.text('Самоскид'), findsOneWidget);
    expect(find.text('AA1247OP'), findsOneWidget);
    // Транспорт Івана у «Моєму транспорті» не показуємо.
    expect(find.text('BC0001AA'), findsNothing);
  });

  testWidgets('взяти: пошук за номером → найближча локація → запис', (
    tester,
  ) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.vehicleTake));
    expect(find.text(S.plateSearchStart), findsOneWidget);

    // Один символ — ще не пошук.
    await tester.enterText(find.byType(TextField), '5');
    await tester.pumpAndSettle();
    expect(find.text(S.plateSearchStart), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5521');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('KA5521BX'));

    // Користувач стоїть на «Головному складі» — його й пропонуємо.
    expect(find.text('Головний склад'), findsOneWidget);
    await tapAndSettle(tester, find.text(S.vehicleTakeConfirm));
    await passEvidence(tester, usage: '12345');

    expect(server.data('vehicle.take'), {
      'vehicleId': 'v-2',
      'locationId': 'loc-1',
      'dueAt': null,
      'latitude': 50.4501,
      'longitude': 30.5234,
      'isMocked': false,
      'lowQuality': false,
      'usage': 12345,
    });
    expect(server.files('vehicle.take'), [
      for (final side in ['front', 'back', 'left', 'right', 'dashboard'])
        '$side image/jpeg',
    ]);
    // Повернулись до списку — тепер там два транспорти.
    expect(find.text('KA5521BX'), findsOneWidget);
    expect(find.text('AA1247OP'), findsOneWidget);
  });

  Future<void> find5521(WidgetTester tester) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.vehicleTake));
    await tester.enterText(find.byType(TextField), '5521');
    await tester.pumpAndSettle();
  }

  testWidgets('списану техніку взяти не можна', (tester) async {
    server.vehicles['v-2']!['mark'] = 'written_off';
    await find5521(tester);

    expect(find.textContaining(S.vehicleWrittenOff), findsOneWidget);
    await tester.tap(find.text('KA5521BX'));
    await tester.pumpAndSettle();
    expect(find.text(S.vehicleTakeConfirm), findsNothing);
  });

  for (final (mark, title) in [
    ('repair', S.vehicleInRepair),
    ('service', S.vehicleInService),
  ]) {
    testWidgets('$title: попередження з причиною, далі звичайне взяття', (
      tester,
    ) async {
      server.vehicles['v-2']!['mark'] = mark;
      server.damageReports.add({
        'id': 'dr-v',
        'vehicleId': 'v-2',
        'severity': 'partial',
        'description': 'Підтікає гальмівна рідина',
        'status': 'repair',
        'occurredAt': '2026-11-14T09:00:00Z',
        'reportedByUserId': ivanId,
        'hasInvoice': false,
      });
      await find5521(tester);
      expect(find.textContaining(title), findsOneWidget);
      await tapAndSettle(tester, find.text('KA5521BX'));
      await tapAndSettle(tester, find.text(S.vehicleTakeConfirm));

      expect(find.widgetWithText(AlertDialog, title), findsOneWidget);
      expect(find.textContaining('Підтікає гальмівна рідина'), findsOneWidget);
      expect(find.text(S.conditionAdminsTold), findsOneWidget);
      await tapAndSettle(tester, find.text(S.cancel));
      expect(server.actionTypes, isEmpty);

      await tapAndSettle(tester, find.text(S.vehicleTakeConfirm));
      await tapAndSettle(tester, find.text(S.continueTaking));
      await passEvidence(tester, usage: '12345');
      expect(server.actionTypes, contains('vehicle.take'));
    });
  }

  testWidgets('без репорту кажемо, що причину не вказано', (tester) async {
    server.vehicles['v-2']!['mark'] = 'repair';
    await find5521(tester);
    await tapAndSettle(tester, find.text('KA5521BX'));
    await tapAndSettle(tester, find.text(S.vehicleTakeConfirm));

    expect(find.text(S.conditionNoReason), findsOneWidget);
  });

  testWidgets('зайнятий транспорт узяти не можна — пояснюємо чому', (
    tester,
  ) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.vehicleTake));
    await tester.enterText(find.byType(TextField), '0001');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('BC0001AA'));
    await tapAndSettle(tester, find.text(S.vehicleTakeConfirm));
    await passEvidence(tester);

    expect(find.textContaining('Техніку вже взято.'), findsOneWidget);
  });

  testWidgets('пошук без збігів показує порожній стан', (tester) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.vehicleTake));
    await tester.enterText(find.byType(TextField), 'ZZZZ');
    await tester.pumpAndSettle();

    expect(find.text(S.plateSearchEmpty), findsOneWidget);
  });

  testWidgets('повернути: вибір локації, найближча підписана', (tester) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.vehicleReturn));

    await tapAndSettle(tester, find.text('Головний склад ${S.nearestMark}'));
    await passEvidence(tester);

    expect(server.data('vehicle.return'), containsPair('usage', 1000));
    expect(find.text(S.vehicleReturned), findsOneWidget);
    expect(find.text(S.noVehicles), findsOneWidget);
  });

  testWidgets('передати колезі; запит видно у вкладці передач', (tester) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.transferTool));
    expect(find.text('Звільнений Працівник'), findsNothing);
    await tapAndSettle(tester, find.text('Іван Петренко'));

    expect(server.data('vehicle.transfer'), {
      'vehicleId': 'v-1',
      'toUserId': ivanId,
    });

    await tapAndSettle(tester, find.widgetWithText(Tab, S.menuTransfers));
    expect(find.text('MAN TGS · AA1247OP'), findsOneWidget);
    expect(find.text(S.toUser('Іван Петренко')), findsOneWidget);

    await tapAndSettle(tester, find.text(S.cancelTransfer));
    expect(server.vehicleTransfers.single['status'], 'Cancelled');
  });

  testWidgets('вхідну передачу можна прийняти; чужі передачі не показуємо', (
    tester,
  ) async {
    server.vehicleTransfers
      ..add(
        server.vehicleTransfer(
          id: 'vt-in',
          vehicleId: 'v-3',
          from: ivanId,
          to: meId,
        ),
      )
      // Передача між іншими людьми: сервер її працівникові не віддає.
      ..add(
        server.vehicleTransfer(
          id: 'vt-other',
          vehicleId: 'v-2',
          from: ivanId,
          to: 'someone-else',
        ),
      );
    await openVehicles(tester);
    await tapAndSettle(tester, find.widgetWithText(Tab, S.menuTransfers));

    expect(find.text('MAN TGS · BC0001AA'), findsOneWidget);
    expect(find.text('MAN TGS · KA5521BX'), findsNothing);

    await tapAndSettle(tester, find.text(S.accept));
    await passEvidence(tester);
    expect(server.vehicleTransfers.first['status'], 'Accepted');
    expect(find.text(S.vehicleTransferAccepted), findsOneWidget);
  });

  testWidgets('заправка: без чека й чисел не приймаємо; далі — запис', (
    tester,
  ) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.fuelAdd));

    await tapVisible(tester, find.text(S.fuelSubmit));
    expect(find.text(S.fuelNumberRequired), findsNWidgets(2));
    expect(server.fuelLogs, isEmpty);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '45,5');
    await tester.enterText(fields.at(1), '2500');
    await tester.enterText(fields.at(2), '120500');
    await tapVisible(tester, find.text(S.fuelSubmit));
    expect(find.text(S.fuelReceiptRequired), findsOneWidget);
    expect(server.fuelLogs, isEmpty);

    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.fuelSubmit));

    expect(server.data('fuel.add'), {
      'vehicleId': 'v-1',
      'fuelKind': 'Diesel',
      'liters': 45.5,
      'amount': 2500,
      'usage': 120500,
      'note': null,
    });
    expect(server.files('fuel.add'), ['receipt image/jpeg']);

    // Повернулись до транспорту; запис є у вкладці заправок.
    await tapAndSettle(tester, find.widgetWithText(Tab, S.fuelLogs));
    expect(find.text('MAN TGS · AA1247OP'), findsOneWidget);
    expect(find.text(S.fuelPending), findsOneWidget);
  });

  testWidgets('дробові літри йдуть на сервер одним запитом з крапкою', (
    tester,
  ) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.fuelAdd));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '45.5');
    await tester.enterText(fields.at(1), '2500');
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.fuelSubmit));

    expect(server.fuelLogs.single['liters'], 45.5);
    expect(server.actionTypes, ['fuel.add']);
    expect(find.text(S.fuelSaved), findsOneWidget);
  });
}
