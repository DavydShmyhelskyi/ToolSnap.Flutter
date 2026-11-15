import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/vehicle_models.dart';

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

    expect(find.text('Man tgs'), findsOneWidget);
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

    expect(server.bodies['/vehicle-assignments'], {
      'vehicleId': 'v-2',
      'userId': meId,
      'takenLocationId': 'loc-1',
      'dueAt': null,
    });
    // Повернулись до списку — тепер там два транспорти.
    expect(find.text('KA5521BX'), findsOneWidget);
    expect(find.text('AA1247OP'), findsOneWidget);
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

    expect(find.text(S.vehicleTakeFailed), findsOneWidget);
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

    expect(server.bodies['/vehicle-assignments/va-1/return'], {
      'returnedLocationId': 'loc-1',
    });
    expect(find.text(S.vehicleReturned), findsOneWidget);
    expect(find.text(S.noVehicles), findsOneWidget);
  });

  testWidgets('передати колезі; запит видно у вкладці передач', (tester) async {
    await openVehicles(tester);
    await tapAndSettle(tester, find.text(S.transferTool));
    expect(find.text('Звільнений Працівник'), findsNothing);
    await tapAndSettle(tester, find.text('Іван Петренко'));

    expect(server.bodies['/vehicle-transfers'], {
      'vehicleId': 'v-1',
      'fromUserId': meId,
      'toUserId': ivanId,
    });

    await tapAndSettle(tester, find.widgetWithText(Tab, S.menuTransfers));
    expect(find.text('Man tgs · AA1247OP'), findsOneWidget);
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

    expect(find.text('Man tgs · BC0001AA'), findsOneWidget);
    expect(find.text('Man tgs · KA5521BX'), findsNothing);

    await tapAndSettle(tester, find.text(S.accept));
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

    expect(server.fuelForm, {
      'VehicleId': 'v-1',
      'UserId': meId,
      'FuelKind': 'Diesel',
      'Liters': '45.5',
      'Amount': '2500',
      'UsageAtEvent': '120500',
    });

    // Повернулись до транспорту; запис є у вкладці заправок.
    await tapAndSettle(tester, find.widgetWithText(Tab, S.fuelLogs));
    expect(find.text('Man tgs · AA1247OP'), findsOneWidget);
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

    expect(server.fuelForm['Liters'], '45.5');
    expect(server.fuelLogs.single['liters'], 45.5);
    expect(server.writes.where((w) => w.contains('fuel-logs')), hasLength(1));
    expect(find.text(S.fuelSaved), findsOneWidget);
  });
}
