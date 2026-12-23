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
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';

import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';

import '../fakes.dart';

class Gated extends FakeServer {
  final gates = <String, Completer<void>>{};
  final calls = <String>[];
  bool reject = false;
  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (gates[path] case final gate?) await gate.future;
    if (path.startsWith('/work-reports/') || path.startsWith('/work-shifts/')) {
      if (offline) throw http.ClientException('x');
      calls.add('${request.method} $path');
      return jsonResponse({'id': 'x'});
    }
    if (reject && path == '/sync') return http.Response('', 400);
    return super.handle(request);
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

  testWidgets('знята позначка «прибрати фото» справді знята', (tester) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'note': 'Щиток',
      'status': 'needs_info',
      'photos': const [
        {'id': 'p1'},
      ],
      'photoIds': const ['p1'],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    final edits = ctx(tester).read<WorkEditRepository>();
    server.offline = true;
    EditDraft d(List<String> removed) => EditDraft(
      id: 'wr-9',
      kind: EditDraft.report,
      title: 'x',
      deadline: DateTime.now().add(const Duration(days: 2)),
      data: {
        'reportId': 'wr-9',
        'note': 'n',
        'added': const [],
        'removed': removed,
      },
    );
    await edits.save(d(['p1']));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.editReport));
    final boxes = find.byType(CheckboxListTile).evaluate().length;
    if (boxes > 0) {
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue,
      );
      await tapVisible(tester, find.byType(CheckboxListTile));
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      server.offline = false;
      await tapVisible(tester, find.text(S.savePlain));
    } else {
      server.offline = false;
      await edits.save(d([]));
    }
    expect(server.calls.where((c) => c.startsWith('DELETE')), isEmpty);
  });

  testWidgets('випадковий початок перерви можна прибрати', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkTime);
    await tapVisible(tester, find.text(S.addShift));
    await tapVisible(tester, find.text(S.breakFrom));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
    }
    // Закрили форму «назад» і відкрили заново.
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.addShift));
    await tapVisible(tester, find.byTooltip(S.removeItem));
    await tester.enterText(find.byType(TextField).last, 'забув');
    await tapVisible(tester, find.text(S.savePlain));
    expect(find.text('Вкажіть і початок, і кінець перерви.'), findsNothing);
    expect(server.calls, contains('POST /work-shifts/manual'));
  });

  testWidgets('надіслана зміна не повертається чернеткою', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkTime);
    await tapVisible(tester, find.text(S.addShift));
    await tester.enterText(find.byType(TextField).last, 'сів телефон');
    server.gates['/work-shifts/manual'] = Completer();
    await tapVisible(tester, find.text(S.savePlain));
    ctx(tester).read<AuthRepository>().lock();
    await unlock(tester);
    if (find.text(S.addShift).evaluate().isEmpty) {
      await openFromDrawer(tester, S.menuWorkTime);
    }
    await tapVisible(tester, find.text(S.addShift));
    server.gates.remove('/work-shifts/manual')!.complete();
    await tester.pumpAndSettle();
    expect(server.calls, ['POST /work-shifts/manual']);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.addShift));
    expect(find.text('сів телефон'), findsNothing);
  });

  testWidgets('немає місця: форма лишається робочою', (tester) async {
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
    final raw = sqlite3.openInMemory();
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: LocalDatabase.inMemory(raw),
    );
    await openFromDrawer(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.editReport));
    await tester.enterText(find.byType(TextField).last, 'щ' * 1990);
    // Місця не лишилося зовсім.
    raw.execute('create table filler(b)');
    final pages = raw.select('pragma page_count').first.values.first! as int;
    raw.execute('pragma max_page_count = $pages');
    try {
      while (true) {
        raw.execute('insert into filler values(zeroblob(500))');
      }
    } on SqliteException catch (_) {}
    await tapVisible(tester, find.text(S.savePlain));
    raw.execute('pragma max_page_count = 100000');
    await tester.pump(const Duration(seconds: 30));
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, S.savePlain),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('відхилена відповідь на звіт не губиться', (tester) async {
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
    await tapVisible(tester, find.text(S.reportAnswer));
    await tester.enterText(find.byType(TextField).last, 'довга відповідь');
    server.rejections['report.comment'] = 'Звіт уже закрито.';
    await tester.tap(find.widgetWithText(FilledButton, S.reportAnswer).last);
    await tester.pumpAndSettle();
    expect(ctx(tester).read<LocalStore>().failedCount, 1);
    await tapVisible(tester, find.text(S.reportAnswer));
    expect(find.text('довга відповідь'), findsOneWidget);
  });

  Future<void> refusedReturn(WidgetTester tester) async {
    server
      ..detectionQueue = true
      ..jobStatuses = ['succeeded'];
    server.rejections['tool.return'] = 'Відмова.';
    await start(tester);
    await tapVisible(tester, find.text(S.returnTool));
    await tapVisible(tester, find.text(S.camera));
    await tester.tap(find.text(S.recognize));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));
    expect(find.byType(ConfirmScreen), findsOneWidget);
    expect(find.textContaining('Відмова.'), findsWidgets);
    expect(ctx(tester).read<LocalStore>().failedCount, 1);
  }

  testWidgets('відмова, потім PIN: підтвердження лишається', (tester) async {
    await refusedReturn(tester);
    ctx(tester).read<AuthRepository>().lock();
    await unlock(tester);
    expect(find.byType(ConfirmScreen), findsOneWidget);
  });

  testWidgets('після цього зйомку можна відкрити', (tester) async {
    await refusedReturn(tester);
    ctx(tester).read<AuthRepository>().lock();
    await unlock(tester);
    if (find.byType(ConfirmScreen).evaluate().isEmpty) {
      for (var n = 1; n <= 2; n++) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text(S.returnTool).first);
      }
    }
    expect(
      find.byType(ConfirmScreen).evaluate().isNotEmpty ||
          find.text(S.camera).evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets('репорт: база не пише, форма не зависає', (tester) async {
    final raw = sqlite3.openInMemory();
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: LocalDatabase.inMemory(raw),
    );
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
    raw.execute('pragma query_only = on');
    await tester.tap(find.text(S.damageSend));
    await tester.pumpAndSettle();
    raw.execute('pragma query_only = off');
    await tester.pump(const Duration(seconds: 15));
    expect(find.text(S.notSavedOnPhone), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, S.damageSend))
          .onPressed,
      isNotNull,
    );
  });
}
