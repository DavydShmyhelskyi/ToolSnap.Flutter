import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/form_draft_store.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';
import 'package:toolsnap_mobile/ui/vehicles/vehicle_search_screen.dart';

import '../evidence_helper.dart';
import '../fakes.dart';

class Gated extends FakeServer {
  final gates = <String, Completer<void>>{};
  final patched = <Object?>[];
  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (gates[path] case final gate?) await gate.future;
    if (path.startsWith('/work-shifts/')) {
      patched.add(jsonDecode(request.body));
      return jsonResponse({'id': 'x'});
    }
    return super.handle(request);
  }
}

class SlowGps extends FakeGeolocationService {
  Completer<void>? gate;
  @override
  Future<LocationReading> current() async {
    await gate?.future;
    return super.current();
  }
}

void main() {
  late Gated server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = Gated()..modules = ['work_time', 'work_report', 'tool_rental'];
  });

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: FakeBiometricService());

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first);

  Future<void> unlock(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await enterPin(tester, testPin);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'репорт, заблокований під час відправлення, вдруге не пропонується',
    (tester) async {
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
        'тріснув бампер',
      );
      await tapVisible(tester, find.text('${S.camera} (0)'));
      final store = ctx(tester).read<LocalStore>();
      server.gates['/sync'] = Completer();
      await tester.ensureVisible(find.text(S.damageSend));
      await tester.tap(find.text(S.damageSend));
      await tester.pump(const Duration(seconds: 1));
      expect(
        store.actions.where((a) => a.type == 'damage.report').length,
        1,
        reason: '${store.actions.map((a) => a.type)}',
      );
      ctx(tester).read<AuthRepository>().lock();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      server.gates.remove('/sync')!.complete();
      await unlock(tester);
      if (find.byType(DamageReportScreen).evaluate().isNotEmpty) {
        await tapVisible(tester, find.text(S.damageSend));
      }
      expect(server.actionTypes.where((t) => t == 'damage.report').length, 1);
      expect(
        find.text('тріснув бампер').evaluate().length +
            find.byType(DamageReportScreen).evaluate().length,
        0,
        reason: 'already queued report is offered for sending again',
      );
    },
  );

  testWidgets('взяття техніки після PIN, коли пошук — єдиний екран', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuVehicles);
    await tapVisible(tester, find.text(S.vehicleTake));
    Future<void> begin() async {
      await tester.enterText(find.byType(TextField), '5521');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('KA5521BX'));
      await tapVisible(tester, find.text(S.vehicleTakeConfirm));
    }

    await begin();
    await tapVisible(tester, find.text(S.sideFront));
    ctx(tester).read<AuthRepository>().lock();
    await unlock(tester);
    expect(find.byType(VehicleSearchScreen), findsOneWidget);
    await begin();
    await passEvidence(tester, usage: '12345');
    expect(server.actionTypes, contains('vehicle.take'));
    expect(tester.takeException(), isNull);
    expect(find.byType(VehicleSearchScreen), findsNothing);
  });

  testWidgets('правка зміни з двома перервами зберігає обидві', (tester) async {
    final day = DateTime.now().toUtc().subtract(const Duration(days: 1));
    DateTime at(int h) => DateTime.utc(day.year, day.month, day.day, h);
    server.workShifts.add({
      'id': 'ws-1',
      'userId': meId,
      'locationId': 'loc-1',
      'startedAt': at(6).toIso8601String(),
      'endedAt': at(15).toIso8601String(),
      'breaks': [
        {
          'startedAt': at(8).toIso8601String(),
          'endedAt': at(9).toIso8601String(),
        },
        {
          'startedAt': at(12).toIso8601String(),
          'endedAt': at(13).toIso8601String(),
        },
      ],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkTime);
    await tapVisible(tester, find.textContaining('перерв: 2'));
    await tester.enterText(find.byType(TextField).last, 'помилка в часі');
    await tapVisible(tester, find.text(S.savePlain));
    expect(server.patched, hasLength(1));
    expect((server.patched.single! as Map)['breaks'], hasLength(2));
  });

  testWidgets('підтверджене розпізнавання після PIN не пропонується знову', (
    tester,
  ) async {
    server
      ..detectionQueue = true
      ..jobStatuses = ['succeeded'];
    await start(tester);
    await tapVisible(tester, find.text(S.returnTool));
    await tapVisible(tester, find.text(S.camera));
    await tester.tap(find.text(S.recognize));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmScreen), findsOneWidget);
    final store = ctx(tester).read<LocalStore>();
    server.gates['/sync'] = Completer();
    await tester.ensureVisible(find.text(S.confirm));
    await tester.tap(find.text(S.confirm));
    await tester.pump(const Duration(seconds: 1));
    expect(store.actions.length, 1);
    ctx(tester).read<AuthRepository>().lock();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    server.gates.remove('/sync')!.complete();
    await unlock(tester);
    expect(find.byType(ConfirmScreen), findsNothing);
  });

  testWidgets(
    'підтверджене взяття: другий такий самий інструмент не підставляється',
    (tester) async {
      server
        ..detectionQueue = true
        ..jobStatuses = ['succeeded'];
      await start(tester);
      await tapVisible(tester, find.text(S.takeTool));
      await tapVisible(tester, find.text(S.camera));
      await tester.tap(find.text(S.recognize));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      if (find.textContaining('BSH-0099').evaluate().isEmpty) {
        await tapVisible(tester, find.byType(SearchPickerField<Tool>));
        await tester.tap(find.byType(ListTile).last);
        await tester.pumpAndSettle();
      }
      server.gates['/sync'] = Completer();
      await tester.ensureVisible(find.text(S.confirm));
      await tester.tap(find.text(S.confirm));
      await tester.pump(const Duration(seconds: 1));
      ctx(tester).read<AuthRepository>().lock();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      server.gates.remove('/sync')!.complete();
      await unlock(tester);
      expect(find.byType(ConfirmScreen), findsNothing);
    },
  );

  test(
    'знімок системної камери знаходить свою форму, коли відкрито ще одну',
    () {
      final db = LocalDatabase.inMemory();
      final before = FormDraftStore(database: () => db);
      final a = before.open(
        'receipt:a',
        route: '/liability',
        fields: () => {'d': ''},
      )..ready();
      var text = '';
      final b = before.open(
        'receipt:b',
        route: '/liability',
        fields: () => {'d': text},
      )..ready();
      text = 'набрано раніше';
      a.expectPhoto('file', single: true);
      // Системна камера згортає застосунок: обидві форми зберігаються.
      a.save(passing: true);
      b.save(passing: true);
      final after = FormDraftStore(database: () => db);
      expect(after.expecting, isTrue);
    },
  );

  testWidgets('повернення техніки: другий дотик, поки шукаємо місце', (
    tester,
  ) async {
    final gps = SlowGps();
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      geolocation: gps,
    );
    await openFromDrawer(tester, S.menuVehicles);
    gps.gate = Completer();
    await tester.ensureVisible(find.text(S.vehicleReturn));
    await tester.tap(find.text(S.vehicleReturn));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text(S.vehicleReturn), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 2));
    gps.gate!.complete();
    gps.gate = null;
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsOneWidget);
  });

  testWidgets('відповідь на звіт переживає дотик повз вікно й PIN', (
    tester,
  ) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.reportAnswer));
    await tester.enterText(find.byType(TextField).last, 'довга відповідь');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    if (find.byType(AlertDialog).evaluate().isEmpty) {
      await tapVisible(tester, find.text(S.reportAnswer));
    }
    expect(find.text('довга відповідь'), findsOneWidget);
  });

  testWidgets('правка зміни переживає PIN', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkTime);
    await tapVisible(tester, find.text(S.addShift));
    await tester.enterText(find.byType(TextField).last, 'сів телефон');
    ctx(tester).read<AuthRepository>().lock();
    await unlock(tester);
    if (find.text(S.addShift).evaluate().isEmpty) {
      await openFromDrawer(tester, S.menuWorkTime);
    }
    await tapVisible(tester, find.text(S.addShift));
    expect(find.text('сів телефон'), findsOneWidget);
  });
}
