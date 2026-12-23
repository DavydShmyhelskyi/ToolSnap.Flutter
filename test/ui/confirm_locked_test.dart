import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';

import '../fakes.dart';

class Gated extends FakeServer {
  final gates = <String, Completer<void>>{};
  final patched = <Object?>[];
  final status = <String, int>{};
  int invoices = 0;
  final reportCalls = <String>[];
  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (gates[path] case final gate?) await gate.future;
    if (path.endsWith('/invoice')) {
      invoices++;
      return http.Response('', status[path] ?? 204);
    }
    if (path.startsWith('/work-reports/')) {
      reportCalls.add('${request.method} $path');
      return jsonResponse({'id': 'x'});
    }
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
    'PIN посеред відправлення повернення: другий інструмент не повертається',
    (tester) async {
      server
        ..detectionQueue = true
        ..jobStatuses = ['succeeded']
        ..held.add(spareDrillId);
      server.assignments.add({
        ...server.assignments.first,
        'id': 'as-2',
        'toolId': spareDrillId,
      });
      await start(tester);
      await tapVisible(tester, find.text(S.returnTool));
      await tapVisible(tester, find.text(S.camera));
      await tester.tap(find.text(S.recognize));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byType(SearchPickerField<Tool>));
      await tester.tap(find.textContaining('BSH-0013').last);
      await tester.pumpAndSettle();
      server.gates['/sync'] = Completer();
      await tester.ensureVisible(find.text(S.confirm));
      await tester.tap(find.text(S.confirm));
      await tester.pump(const Duration(seconds: 1));
      ctx(tester).read<AuthRepository>().lock();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await enterPin(tester, testPin);
      for (var n = 0; n < 5; n++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      if (find.byType(ConfirmScreen).evaluate().isNotEmpty) {
        await tester.ensureVisible(find.text(S.confirm));
        await tester.tap(find.text(S.confirm));
        await tester.pump(const Duration(seconds: 1));
      }
      server.gates.remove('/sync')!.complete();
      await tester.pumpAndSettle();
      expect(server.actionTypes.where((t) => t == 'tool.return').length, 1);
    },
  );

  testWidgets('ручне підтвердження, заблоковане під час відправлення', (
    tester,
  ) async {
    await start(tester);
    await tapVisible(tester, find.text(S.returnTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.chooseManually));
    await tapVisible(tester, find.byType(SearchPickerField<TitledItem>).first);
    await tester.tap(find.text('Перфоратор').last);
    await tester.pumpAndSettle();
    server.gates['/sync'] = Completer();
    await tester.ensureVisible(find.text(S.confirm));
    await tester.tap(find.text(S.confirm));
    await tester.pump(const Duration(seconds: 1));
    ctx(tester).read<AuthRepository>().lock();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    server.gates.remove('/sync')!.complete();
    await unlock(tester);
    expect(server.actionTypes, ['tool.return']);
    expect(find.byType(ConfirmScreen), findsNothing);
  });
}
