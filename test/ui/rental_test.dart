import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/form_draft_store.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/data/sync/pending_action.dart';
import 'package:toolsnap_mobile/data/sync/sync_service.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/utils/json.dart';

import '../fakes.dart';

/// Модуль «Оренда»: видача клієнту й приймання з фото стану. Лише для адміністрації.
void main() {
  late FakeServer server;
  late LocalDatabase database;

  void signInAs(String role) => SharedPreferences.setMockInitialValues({
    'current_user': jsonEncode({...authJson(), 'role': role}),
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: database,
  );

  /// Чи є «Оренда» в меню; меню після перевірки закрите.
  Future<bool> inMenu(WidgetTester tester) async {
    tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await tester.pumpAndSettle();
    final item = find.descendant(
      of: find.byType(Drawer),
      matching: find.text(S.menuRentals),
    );
    await tester.dragUntilVisible(
      find.text(S.menuHistoryDebts),
      find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)),
      const Offset(0, -100),
    );
    final found = item.evaluate().isNotEmpty;
    tester.state<ScaffoldState>(find.byType(Scaffold).first).closeDrawer();
    await tester.pumpAndSettle();
    return found;
  }

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  String place(WidgetTester tester) =>
      router(tester).routerDelegate.currentConfiguration.uri.path;

  /// Те, що про оренду надсилає сервер працівникові: без клієнта й назв.
  void rentedForWorker(DateTime due) => server.rentals
    ..clear()
    ..add({
      'id': 'rent-1',
      'dueAt': due.toIso8601String(),
      'isOverdue': false,
      'items': <Map<String, Object?>>[
        {
          'id': 'ri-1',
          'toolId': spareDrillId,
          'handedOverAt': '2026-12-01T10:00:00Z',
          'returnedAt': null,
        },
      ],
    });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    signInAs('admin');
    database = LocalDatabase.inMemory();
    server = FakeServer()
      ..modules = ['tool_rental']
      ..rentals.add({
        'id': 'rent-1',
        'renterName': 'ТОВ «Будмайстер»',
        'dueAt': '2030-01-01T00:00:00Z',
        'isOverdue': false,
        'items': <Map<String, Object?>>[
          {
            'id': 'ri-1',
            'toolId': 'tool-9',
            'serialNumber': 'DWT-1',
            'toolTitle': 'Перфоратор',
            'handedOverAt': null,
            'returnedAt': null,
          },
        ],
      });
  });

  testWidgets(
    'інструмент видають із фото й приймають із позначкою пошкодження',
    (tester) async {
      await start(tester);
      await openFromDrawer(tester, S.menuRentals);
      expect(find.text('ТОВ «Будмайстер»'), findsOneWidget);
      expect(find.text(S.rentalWaiting), findsOneWidget);

      await tester.tap(find.text(S.rentalHandover));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.rentalTakePhoto));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, S.rentalHandover));
      await tester.pumpAndSettle();

      expect(server.actionTypes, ['rental.handover']);
      expect(server.files('rental.handover'), ['photo image/jpeg']);
      expect(find.text(S.rentalHanded), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.rentalDamaged));
      await tester.pumpAndSettle();
      // Без опису пошкодження не відправляємо.
      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn).last);
      await tester.pumpAndSettle();
      expect(find.text(S.rentalNeedNote), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Тріснув корпус');
      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn).last);
      await tester.pumpAndSettle();

      expect(server.actionTypes, ['rental.handover', 'rental.return']);
      expect(server.data('rental.return')['damageNote'], 'Тріснув корпус');
      expect(find.text(S.rentalReturned), findsOneWidget);
    },
  );

  for (final (role, allowed) in const [
    ('owner', true),
    ('admin', true),
    ('worker', false),
  ]) {
    testWidgets('«Оренда» в меню й за адресою: $role', (tester) async {
      signInAs(role);
      await start(tester);

      expect(await inMenu(tester), allowed);
      router(tester).go(Routes.rentals);
      await tester.pumpAndSettle();
      expect(place(tester), allowed ? Routes.rentals : Routes.home);
    });
  }

  testWidgets('без модуля пункту немає й в адміністратора', (tester) async {
    server.modules = [];
    await start(tester);

    expect(await inMenu(tester), isFalse);
  });

  testWidgets('збережена форма оренди не відкриває працівникові розділу', (
    tester,
  ) async {
    signInAs('worker');
    database
      ..setMeta('user', meId)
      ..setMeta(
        'form:active',
        jsonEncode({
          'key': 'rental:out:ri-1',
          'route': Routes.rentals,
          'savedAt': DateTime.now().toUtc().toIso8601String(),
          'slot': null,
          'single': false,
        }),
      );
    // Після PIN застосунок повертає саме на цей екран.
    expect(
      FormDraftStore(database: () => database).activeRoute,
      Routes.rentals,
    );
    await start(tester);

    expect(place(tester), Routes.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('роль змінили в панелі: пункт з\'являється й зникає без входу', (
    tester,
  ) async {
    signInAs('worker');
    await start(tester);
    expect(await inMenu(tester), isFalse);

    server.syncCursors.clear();
    server.newRole = 'admin';
    await tester
        .element(find.byType(Scaffold).first)
        .read<SyncService>()
        .sync();
    await tester.pumpAndSettle();
    expect(await inMenu(tester), isTrue);
    // Роль дає інший набір даних: телефон одразу питає ще раз (що саме повний — session_races_test).
    expect(server.syncCursors, hasLength(2));
  });

  testWidgets('адміністратора зробили працівником: відкритий розділ закрито', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuRentals);
    expect(find.text('ТОВ «Будмайстер»'), findsOneWidget);

    server.newRole = 'worker';
    await tester
        .element(find.byType(Scaffold).first)
        .read<SyncService>()
        .sync();
    await tester.pumpAndSettle();

    expect(place(tester), Routes.home);
    expect(await inMenu(tester), isFalse);
    expect(
      jsonEncode(database.records('rentals')),
      isNot(contains('Будмайстер')),
    );
  });

  testWidgets('«Де інструмент» у працівника: в оренді й до якого часу', (
    tester,
  ) async {
    signInAs('worker');
    final due = DateTime.now().toUtc().add(const Duration(days: 3));
    rentedForWorker(due);
    await start(tester);
    await tapVisible(tester, find.text(S.whereTitle));
    await tester.enterText(find.byType(TextField), 'BSH-0099');
    await tester.pumpAndSettle();

    expect(find.text(S.whereRentedOut), findsOneWidget);
    expect(find.text(S.whereFreeOn(formatDateTime(due))), findsOneWidget);
    expect(find.textContaining('—'), findsNothing);
  });

  testWidgets('подробиці оренд зникають із телефона працівника ще до мережі', (
    tester,
  ) async {
    // Повний запис, який зберегла попередня версія застосунку.
    signInAs('worker');
    database
      ..setMeta('user', meId)
      ..setMeta(LocalStore.cursorKey, '5')
      ..setMeta('format', '2')
      ..putRecord('rentals', {
        ...server.rentals.single,
        'deposit': 5000,
        'note': 'Дзвонити після шостої',
      });
    server.offline = true;
    await start(tester);

    final kept = database.records('rentals').single;
    expect(kept.keys, unorderedEquals(['id', 'dueAt', 'isOverdue', 'items']));
    expect(
      jsonEncode(kept),
      isNot(anyOf(contains('Будмайстер'), contains('5000'), contains('DWT-1'))),
    );
  });

  testWidgets('дії, які працівник поставив у чергу раніше: видно причину', (
    tester,
  ) async {
    signInAs('worker');
    for (final (id, type) in [
      ('видача', ActionType.rentalHandover),
      ('приймання', ActionType.rentalReturn),
    ]) {
      server.rejections[type] = 'Текст сервера';
      server.rejectionCodes[type] = 'sync_rental_admin_only';
      database.addAction(
        PendingAction(
          id: id,
          userId: meId,
          type: type,
          occurredAt: DateTime.now().toUtc(),
          data: const {'rentalItemId': 'ri-1', 'toolId': 'tool-9'},
          label: id,
        ),
        const [],
      );
    }
    await start(tester);
    expect(tester.takeException(), isNull);

    await tapVisible(tester, find.text(S.bannerFailed(2)));
    expect(
      find.textContaining('лише власник компанії чи адміністратор'),
      findsNWidgets(2),
    );
    await tapVisible(tester, find.text(S.queueDismiss).first);
    expect(tester.takeException(), isNull);
  });
}
