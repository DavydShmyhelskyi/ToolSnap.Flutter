import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/data/models/transfer_models.dart';

import '../evidence_helper.dart';
import '../fakes.dart';

void main() {
  late FakeServer server;

  /// Запускає застосунок з уже збереженою сесією Олени.
  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: FakeBiometricService());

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

  testWidgets('мої інструменти: картка, сума та позначка прострочення', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    expect(find.text('Перфоратор'), findsOneWidget);
    expect(find.text('Bosch GBH 180'), findsOneWidget);
    expect(find.text('S/N: BSH-0013'), findsOneWidget);
    expect(find.text(S.overdue), findsOneWidget);
    expect(find.text(S.toolCount(1)), findsOneWidget);
    // Сума у підсумку та ціна на картці.
    expect(find.text('7\u00A0400\u00A0₴'), findsNWidgets(2));
  });

  testWidgets('деталі → передача: лише активні колеги, запит іде на сервер', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);

    await tester.tap(find.text('Перфоратор'));
    await tester.pumpAndSettle();
    expect(find.text(S.serialNumber), findsOneWidget);

    await tapVisible(tester, find.text(S.transferTool));

    // Без отримувача кнопка неактивна.
    final send = find.widgetWithText(FilledButton, S.sendTransfer);
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    // Вибір отримувача тепер з пошуком (U4), а не випадним списком.
    await tester.tap(find.byType(SearchPickerField<AppUser>));
    await tester.pumpAndSettle();
    expect(find.text('Звільнений Працівник'), findsNothing);
    expect(find.text('Олена Коваль'), findsNothing);
    await tester.tap(find.text('Іван Петренко').last);
    await tester.pumpAndSettle();

    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(server.actionTypes, ['tool.transfer']);
    expect(server.transfers.single['toUserId'], ivanId);
    // Після надсилання повертаємось до списку інструментів.
    expect(find.text(S.totalLiability), findsOneWidget);
  });

  testWidgets('вхідна передача: бейдж у меню, прийняття прибирає запит', (
    tester,
  ) async {
    server.transfers.add(server.transfer(id: 'tr-1', from: ivanId, to: meId));
    await start(tester);

    await tester.tap(find.byTooltip('Відкрити меню навігації'));
    await tester.pumpAndSettle();
    final menuItem = find.widgetWithText(ListTile, S.menuMyTools);
    expect(
      find.descendant(of: menuItem, matching: find.widgetWithText(Badge, '1')),
      findsOneWidget,
    );

    await tester.tap(menuItem);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.text(S.menuTransfers),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Перфоратор — BSH-0013'), findsOneWidget);
    expect(find.text(S.fromUser('Іван Петренко')), findsOneWidget);

    await tester.tap(find.text(S.accept));
    await tester.pumpAndSettle();
    await passEvidence(tester);

    expect(server.actionTypes, ['transfer.accept']);
    expect(server.data('transfer.accept'), containsPair('transferId', 'tr-1'));
    // Без фото прийняти не можна: знімок їде разом із дією.
    expect(server.files('transfer.accept'), hasLength(1));
    expect(find.text(S.transferAccepted), findsOneWidget);
    expect(find.text(S.noIncoming), findsOneWidget);
    // Дзвіночок теж спорожнів.
    expect(
      find.descendant(
        // Підпис дзвіночка тепер називає кількість (В10): після прийняття нових немає.
        of: find.byTooltip(S.notificationsWithCount(0)),
        matching: find.text('1'),
      ),
      findsNothing,
    );
  });

  testWidgets('власний запит можна скасувати, доки він очікує', (tester) async {
    server.transfers.add(server.transfer(id: 'tr-2', from: meId, to: ivanId));
    await start(tester);
    await openFromDrawer(tester, S.menuTransfers);

    expect(find.text(S.toUser('Іван Петренко')), findsOneWidget);
    await tester.tap(find.text(S.cancelTransfer));
    await tester.pumpAndSettle();

    expect(server.actionTypes, ['transfer.cancel']);
    expect(server.data('transfer.cancel'), {'transferId': 'tr-2'});
    expect(find.text(S.statusCancelled), findsOneWidget);
    expect(find.text(S.cancelTransfer), findsNothing);
  });

  testWidgets('історія: взяття та передачі в одній стрічці', (tester) async {
    server.transfers.add(
      server.transfer(id: 'tr-3', from: meId, to: ivanId, status: 'Rejected'),
    );
    await start(tester);
    await openFromDrawer(tester, S.menuHistory);

    expect(find.text(S.historyTook), findsOneWidget);
    expect(find.text(S.historySent), findsOneWidget);
    expect(find.text(S.statusRejected), findsOneWidget);
    expect(find.textContaining('Перфоратор · S/N: BSH-0013'), findsNWidgets(2));
  });

  testWidgets('історія: дні заголовками й довантаження порціями (U6)', (
    tester,
  ) async {
    // 150 повернених видач за різні дні: на екрані спершу 100 записів.
    for (var i = 0; i < 150; i++) {
      final day = (i % 28 + 1).toString().padLeft(2, '0');
      server.assignments.add({
        'id': 'as-h$i',
        'toolId': drillId,
        'userId': meId,
        'takenAt': '2026-10-${day}T08:00:00Z',
        'returnedAt': '2026-10-${day}T09:00:00Z',
        'dueAt': null,
        'isOverdue': false,
      });
    }
    await start(tester);
    await openFromDrawer(tester, S.menuHistory);

    expect(find.text('07.09.2026'), findsNothing);
    await tester.scrollUntilVisible(find.textContaining('Показати ще'), 2000);
    final more = find.textContaining('Показати ще');
    expect(more, findsOneWidget);
    final before = tester.widget<Text>(more).data!;
    // Записів більше за одну порцію (100): лишок > 0.
    final left = int.parse(RegExp(r'\d+').firstMatch(before)![0]!);
    expect(left, greaterThan(0));

    await tester.tap(more);
    await tester.pumpAndSettle();
    // Кнопка тепер нижче, після нової порції (рядки будуються лише видимі).
    if (left > 100) {
      await tester.scrollUntilVisible(find.textContaining('Показати ще'), 2000);
    }
    final after = find.textContaining('Показати ще');
    final remaining = after.evaluate().isEmpty
        ? 0
        : int.parse(
            RegExp(r'\d+').firstMatch(tester.widget<Text>(after).data!)![0]!,
          );
    expect(remaining, left > 100 ? left - 100 : 0);
  });

  testWidgets('зміна пароля: перевірка полів, помилка сервера, успіх', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuProfile);
    await tester.tap(find.text(S.changePassword));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, S.changePassword);
    Future<void> fill(String current, String next, String confirm) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), current);
      await tester.enterText(fields.at(1), next);
      await tester.enterText(fields.at(2), confirm);
      await tapVisible(tester, submit);
    }

    await fill('secret', '123', '456');
    expect(find.text(S.passwordTooShort), findsOneWidget);
    expect(find.text(S.passwordsDiffer), findsOneWidget);
    expect(server.writes, isEmpty);

    // Ті самі вимоги, що й при реєстрації: шести символів замало.
    await fill('secret', 'qwerty', 'qwerty');
    expect(find.text(S.passwordTooShort), findsOneWidget);
    expect(server.writes, isEmpty);

    await fill('wrong', 'Newpass1', 'Newpass1');
    expect(find.text(S.passwordChangeFailed), findsOneWidget);

    await fill('secret', 'Newpass1', 'Newpass1');
    expect(server.password, 'Newpass1');
  });
}
