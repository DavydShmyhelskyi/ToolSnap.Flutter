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
import 'package:toolsnap_mobile/data/repositories/form_draft_store.dart';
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

  testWidgets('повернення одного з двох: після PIN другий не повертається', (
    tester,
  ) async {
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
    server.gates.remove('/sync')!.complete();
    await unlock(tester);
    if (find.byType(ConfirmScreen).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text(S.confirm));
    }
    expect(server.actionTypes.where((t) => t == 'tool.return').length, 1);
  });

  void myReport() => server.damageReports.add({
    'id': 'dr-1',
    'toolId': drillId,
    'severity': 'partial',
    'description': 'корпус',
    'status': 'new',
    'occurredAt': '2026-11-14T09:00:00Z',
    'reportedByUserId': meId,
    'hasInvoice': false,
  });

  testWidgets('рахунок: подвійний дотик шле один раз', (tester) async {
    myReport();
    await start(tester);
    await openFromDrawer(tester, S.menuLiability);
    const path = '/damage-reports/dr-1/invoice';
    server.gates[path] = Completer();
    await tester.ensureVisible(find.byTooltip(S.addInvoice));
    await tester.tap(find.byTooltip(S.addInvoice));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip(S.addInvoice), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    server.gates.remove(path)!.complete();
    await tester.pumpAndSettle();
    expect(server.invoices, 1);
  });

  testWidgets('рахунок: фото лишається після збою сервера', (tester) async {
    myReport();
    await start(tester);
    await openFromDrawer(tester, S.menuLiability);
    server.status['/damage-reports/dr-1/invoice'] = 503;
    await tapVisible(tester, find.byTooltip(S.addInvoice));
    expect(server.invoices, 1);
    final d = ctx(tester)
        .read<FormDraftStore>()
        .open('invoice:dr-1', route: '/liability', fields: () => const {});
    expect(d.photos, hasLength(1));
  });

  testWidgets('новий звіт: під час відправлення фото не додати', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.reportNew));
    await tester.enterText(find.byType(TextField).last, 'щиток');
    await tapVisible(tester, find.text(S.reportAddCamera));
    server.gates['/sync'] = Completer();
    await tester.ensureVisible(find.text(S.reportSend));
    await tester.tap(find.text(S.reportSend));
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text(S.reportAddCamera));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(S.reportAddCamera));
    await tester.pump(const Duration(milliseconds: 300));
    final shown = find.byType(Image).evaluate().length;
    server.gates.remove('/sync')!.complete();
    await tester.pumpAndSettle();
    final d = ctx(tester)
        .read<FormDraftStore>()
        .open('report:new', route: '/x', fields: () => const {});
    expect(
      shown == 2 && server.files('report.create').length + d.photos.length < 2,
      isFalse,
    );
  });

  testWidgets('правка звіту: під час збереження фото не додати', (
    tester,
  ) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'note': 'Щиток',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.editReport));
    await tapVisible(tester, find.text('${S.addPhotoLabel} (0)'));
    server.gates['/work-reports/wr-9'] = Completer();
    await tester.tap(find.text(S.savePlain));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('${S.addPhotoLabel} (1)'));
    await tester.pump(const Duration(milliseconds: 300));
    final shown = find.text('${S.addPhotoLabel} (2)').evaluate().length;
    server.gates.remove('/work-reports/wr-9')!.complete();
    await tester.pumpAndSettle();
    final posts = server.reportCalls.where((c) => c.startsWith('POST')).length;
    final d = ctx(tester)
        .read<FormDraftStore>()
        .open('report:wr-9', route: '/x', fields: () => const {});
    expect(shown == 1 && posts + d.photos.length < 2, isFalse);
  });
}
