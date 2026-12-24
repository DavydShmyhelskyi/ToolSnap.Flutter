import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';

import '../fakes.dart';

/// Робота без зв'язку: перегляд зі збережених даних і черга дій.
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

  /// Перший запуск онлайн наповнює базу, далі зв'язку немає.
  Future<void> startThenGoOffline(WidgetTester tester) async {
    await start(tester);
    server.offline = true;
  }

  Future<void> returnDrill(WidgetTester tester) async {
    await openFromDrawer(tester, S.menuHome);
    await tapVisible(tester, find.text(S.returnTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.chooseManually));
    await tapVisible(tester, find.byType(SearchPickerField<TitledItem>).first);
    await tester.tap(find.text('Перфоратор').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));
  }

  testWidgets('без зв\'язку видно свої інструменти, транспорт і борги', (
    tester,
  ) async {
    server.liabilities.add(server.liability(id: 'li-1'));
    await startThenGoOffline(tester);

    await openFromDrawer(tester, S.menuMyTools);
    expect(find.textContaining('BSH-0013'), findsOneWidget);
    await openFromDrawer(tester, S.menuVehicles);
    expect(find.text('AA1247OP'), findsOneWidget);
    await openFromDrawer(tester, S.menuLiability);
    expect(find.text(S.liabilityDamaged), findsOneWidget);
    await openFromDrawer(tester, S.menuMap);
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);
  });

  testWidgets('дія без зв\'язку стає в чергу й іде, коли з\'явиться мережа', (
    tester,
  ) async {
    await startThenGoOffline(tester);

    await returnDrill(tester);

    // Інструмент одразу зник зі списку, хоча сервер ще не знає.
    expect(find.text(S.noTools), findsOneWidget);
    expect(find.text(S.bannerPending(1)), findsOneWidget);
    // Одна смужка з найважливішим станом: «не відправлено» важливіше за «немає зв'язку» (В9).
    expect(find.text(S.bannerOffline), findsNothing);
    // Порожній список пропонує наступну дію (U5).
    expect(find.widgetWithText(OutlinedButton, S.takeTool), findsOneWidget);
    expect(server.actions, isEmpty);

    server.offline = false;
    connectivity.restore();
    await tester.pumpAndSettle();

    expect(server.actionTypes, ['tool.return']);
    expect(find.text(S.bannerPending(1)), findsNothing);
    expect(find.text(S.noTools), findsOneWidget);
  });

  testWidgets('значок черги скрінрідер називає «Черга», а не числом', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await startThenGoOffline(tester);
    await returnDrill(tester);

    final button = find.byTooltip(S.menuQueue);
    expect(button, findsOneWidget);
    expect(find.bySemanticsLabel('1'), findsNothing);
    handle.dispose();
  });

  testWidgets('черга переживає перезапуск застосунку', (tester) async {
    await startThenGoOffline(tester);
    await returnDrill(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    server.offline = false;
    await start(tester);

    expect(server.actionTypes, ['tool.return']);
  });

  testWidgets('відхилена дія лишається в списку з причиною', (tester) async {
    await startThenGoOffline(tester);
    await returnDrill(tester);

    server
      ..offline = false
      ..rejections['tool.return'] = 'Інструмент уже не числиться за вами.';
    connectivity.restore();
    await tester.pumpAndSettle();

    // Накладка зникла: інструмент знову в списку, а причина — у черзі.
    expect(find.textContaining('BSH-0013'), findsOneWidget);
    await tapVisible(tester, find.text(S.bannerFailed(1)));
    expect(find.text(S.queueFailed), findsOneWidget);
    expect(
      find.textContaining('Інструмент уже не числиться за вами.'),
      findsOneWidget,
    );

    await tapVisible(tester, find.text(S.queueDismiss));
    await tester.tap(find.widgetWithText(FilledButton, S.queueDismiss));
    await tester.pumpAndSettle();
    expect(find.text(S.queueEmpty), findsOneWidget);
  });

  /// Черга, що зависла до оновлення: квитанція в PDF, залежна від неї дія
  /// та дві звичайні дії після них.
  void seedStuckQueue() {
    PendingAction action(String id, String type, {String? dependsOn}) =>
        PendingAction(
          id: id,
          userId: meId,
          type: type,
          occurredAt: DateTime.now().toUtc(),
          data: const {'locationId': 'loc-1'},
          label: id,
          dependsOn: dependsOn,
        );
    database
      ..addAction(action('квитанція', ActionType.liabilityClaim), [
        ActionFile(
          kind: ActionFile.receipt,
          name: 'r.pdf',
          contentType: 'application/pdf',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.7')),
        ),
      ])
      ..addAction(
        action('залежна', ActionType.reportComment, dependsOn: 'квитанція'),
        const [],
      )
      ..addAction(action('зміна', ActionType.shiftStart), const [])
      ..addAction(action('перерва', ActionType.breakStart), const []);
  }

  testWidgets('завислу чергу розблоковано: відхилено лише погану дію', (
    tester,
  ) async {
    seedStuckQueue();
    server.batchBreakers.add(ActionType.liabilityClaim);

    await start(tester);

    expect(
      server.actionTypes,
      containsAllInOrder([ActionType.shiftStart, ActionType.breakStart]),
    );
    final left = {for (final a in database.actions(meId)) a.id: a};
    expect(left.keys, unorderedEquals(['квитанція', 'залежна']));
    expect(left.values.every((a) => a.failed), isTrue);
    expect(
      left['квитанція']!.error,
      'Приймаються лише фото JPEG, PNG або WebP.',
    );
    // Відхилену дію можна прибрати, тож черга знову чиста.
    await tapVisible(tester, find.text(S.bannerFailed(2)));
    expect(find.text(S.queueDismiss), findsNWidgets(2));
  });

  testWidgets('сервер відмовляє навіть без дій: чергу не чіпаємо', (
    tester,
  ) async {
    seedStuckQueue();
    server.refusesEverySync = true;

    await start(tester);

    expect(database.actions(meId), hasLength(4));
    expect(database.actions(meId).any((a) => a.failed), isFalse);
  });

  testWidgets('розпізнавання без мережі переходить у ручний вибір', (
    tester,
  ) async {
    await startThenGoOffline(tester);

    await tapVisible(tester, find.text(S.takeTool));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.recognize));

    expect(find.text(S.manualHint), findsOneWidget);
    await tapVisible(tester, find.byType(SearchPickerField<TitledItem>).first);
    await tester.tap(find.text('Перфоратор').last);
    await tester.pumpAndSettle();
    // Інструмент тепер обирають з пошуком (U4), а не з випадного списку.
    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.textContaining('BSH-0099').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));
    server.offline = false;
    connectivity.restore();
    await tester.pumpAndSettle();

    // Фото, зняте без мережі, доїхало разом із дією.
    expect(server.files('tool.take'), ['photo image/jpeg']);
    expect(server.data('tool.take'), containsPair('photoSessionId', null));
  });

  testWidgets('вихід із невідправленою дією: питаємо й лишаємо чергу', (
    tester,
  ) async {
    await startThenGoOffline(tester);
    await returnDrill(tester);

    // Повідомлення про повернення зникає саме й більше не закриває низ екрана.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await openFromDrawer(tester, S.menuProfile);
    await tapVisible(tester, find.text(S.signOut));
    expect(find.text(S.logoutPendingTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, S.signOut));
    await tester.pumpAndSettle();

    expect(database.actions(meId), hasLength(1));
    expect(database.records('tools'), isEmpty);
  });

  testWidgets('пристрій вимкнено: дії йдуть адміністратору, дані стираються', (
    tester,
  ) async {
    await startThenGoOffline(tester);
    await returnDrill(tester);

    server
      ..offline = false
      ..disabled = true;
    connectivity.restore();
    await tester.pumpAndSettle();

    // Невідправлене не виконано, а віддано на перегляд.
    expect(server.reviewed.single['type'], 'tool.return');
    expect(server.actions, isEmpty);
    // На телефоні нічого не лишилось, потрібен новий вхід.
    expect(database.records('tools'), isEmpty);
    expect(database.actions(meId), isEmpty);
    expect(find.text(S.loginTitle), findsOneWidget);
  });

  testWidgets('сесія минула без вимкнення: дані й черга лишаються', (
    tester,
  ) async {
    await startThenGoOffline(tester);
    await returnDrill(tester);

    server
      ..offline = false
      ..expired = true;
    connectivity.restore();
    await tester.pumpAndSettle();

    expect(find.text(S.loginTitle), findsOneWidget);
    expect(server.reviewed, isEmpty);
    expect(database.actions(meId), hasLength(1));
    expect(database.records('tools'), isNotEmpty);
  });

  testWidgets('за тиждень до кінця сесії показуємо нагадування', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
      'session_extended_at': DateTime.now()
          .toUtc()
          .subtract(const Duration(days: 55))
          .toIso8601String(),
    });
    server.offline = true;
    await start(tester);

    expect(find.textContaining('Сесія діє до'), findsOneWidget);
    await tapVisible(tester, find.text(S.bannerConfirmIdentity));
    expect(find.text(S.pinEnter), findsOneWidget);
  });

  testWidgets('без дій застосунок сам нічого не опитує', (tester) async {
    await start(tester);
    final syncs = server.syncs;

    await openFromDrawer(tester, S.menuMyTools);
    await openFromDrawer(tester, S.menuTransfers);
    await openFromDrawer(tester, S.menuHistory);
    await tester.pump(const Duration(minutes: 10));

    expect(syncs, 1);
    expect(server.syncs, 1);
  });
}
