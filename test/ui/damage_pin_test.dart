import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';

import '../fakes.dart';

/// Позначка пошкодження, критичність, опис і фото переживають блокування PIN.
void main() {
  late FakeServer server;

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

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, server: server, biometrics: FakeBiometricService());

  Future<void> choose(WidgetTester tester, String action) async {
    await tapVisible(tester, find.text(action));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.chooseManually));
  }

  /// Ручний вибір типу; єдиний виданий інструмент підставляється сам, при взятті — ні.
  Future<void> selectType(WidgetTester tester) async {
    await tapVisible(
      tester,
      find.byType(DropdownButtonFormField<TitledItem?>).first,
    );
    await tester.tap(find.text('перфоратор').last);
    await tester.pumpAndSettle();
    if (find.byIcon(Icons.report_problem_outlined).evaluate().isEmpty &&
        find.byType(SearchPickerField<Tool>).evaluate().isNotEmpty) {
      await tapVisible(tester, find.byType(SearchPickerField<Tool>));
      await tester.tap(find.textContaining('BSH-0099').last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> lockAndUnlock(WidgetTester tester) async {
    tester.element(find.byType(Scaffold).first).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    await enterPin(tester, testPin);
    await tester.pumpAndSettle();
  }

  /// Заповнює репорт: «зламано», опис і одне фото.
  Future<void> fillReport(WidgetTester tester) async {
    await tapVisible(tester, find.text(S.severityBroken));
    final note = find.descendant(
      of: find.byType(DamageReportScreen),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(note.first);
    await tester.enterText(note.first, 'тріснув корпус');
    await tapVisible(tester, find.text('${S.camera} (0)'));
  }

  Future<void> expectReport(WidgetTester tester) async {
    expect(find.byType(DamageReportScreen), findsOneWidget);
    expect(find.text('тріснув корпус'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('${S.camera} (1)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      tester
          .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
          .groupValue,
      'broken',
    );
  }

  testWidgets('повернення: позначка, опис і фото пошкодження після PIN', (
    tester,
  ) async {
    await start(tester);
    await choose(tester, S.returnTool);
    await selectType(tester);
    await tapVisible(tester, find.text(S.damaged));
    await tapVisible(tester, find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'тріснув корпус');
    await tapVisible(tester, find.text(S.damagePhotoAdd));

    await lockAndUnlock(tester);
    // Двічі поспіль теж.
    await lockAndUnlock(tester);
    expect(find.byType(ConfirmScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(S.damagePhotoRetake),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(find.text('тріснув корпус'), findsOneWidget);

    await tapVisible(tester, find.text(S.confirm));

    expect(server.data('tool.return'), containsPair('damaged', true));
    expect(
      server.data('tool.return'),
      containsPair('damageNote', 'тріснув корпус'),
    );
    expect(
      server.files('tool.return').where((f) => f.startsWith('damage ')),
      hasLength(1),
    );
  });

  testWidgets('повернення: репорт з критичністю й фото після PIN', (
    tester,
  ) async {
    await start(tester);
    await choose(tester, S.returnTool);
    await selectType(tester);
    await tapVisible(tester, find.text(S.reportDamage));
    await fillReport(tester);

    await lockAndUnlock(tester);
    await expectReport(tester);
    await lockAndUnlock(tester);
    await expectReport(tester);
    await tapVisible(tester, find.text(S.damageSend));

    expect(server.data('damage.report'), containsPair('stage', 'return'));
    expect(server.data('damage.report'), containsPair('severity', 'broken'));
    expect(server.files('damage.report'), hasLength(1));
    // Під репортом — той самий екран підтвердження, а чернетки репорту вже немає.
    expect(find.byType(ConfirmScreen), findsOneWidget);
    final drafts = tester
        .element(find.byType(ConfirmScreen))
        .read<DetectionDraftStore>();
    expect(drafts.savedReport, isNull);
    expect(drafts.reportPhotos, isEmpty);
  });

  testWidgets('взяття: репорт з критичністю й фото після PIN', (tester) async {
    await start(tester);
    await choose(tester, S.takeTool);
    await selectType(tester);
    await tapVisible(tester, find.byIcon(Icons.report_problem_outlined));
    await fillReport(tester);

    await lockAndUnlock(tester);

    await expectReport(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmScreen), findsOneWidget);
    // Форму закрили самі — нічого не пам'ятаємо.
    expect(
      tester
          .element(find.byType(ConfirmScreen))
          .read<DetectionDraftStore>()
          .savedReport,
      isNull,
    );
  });

  testWidgets('стара чернетка репорту про інший інструмент не відкривається', (
    tester,
  ) async {
    await start(tester);
    await choose(tester, S.returnTool);
    await selectType(tester);
    final drafts = tester
        .element(find.byType(ConfirmScreen))
        .read<DetectionDraftStore>();
    // Застосунок закрила система, поки заповнювали репорт: чернетка лишилась.
    drafts.saveReport({
      'title': 'Чужий',
      'stage': 'return',
      'toolId': 'other-tool',
      'vehicleId': null,
      'severity': 'broken',
      'type': 'failure',
      'description': 'старе',
      'place': '',
      'usage': '',
    });

    await lockAndUnlock(tester);

    expect(find.byType(ConfirmScreen), findsOneWidget);
    expect(find.byType(DamageReportScreen), findsNothing);
    // Нова зйомка чернетку прибирає.
    drafts.clearConfirms();
    expect(drafts.savedReport, isNull);
  });

  testWidgets('репорт з картки інструмента після PIN', (tester) async {
    await start(tester);
    await openFromDrawer(tester, S.menuMyTools);
    await tester.tap(find.textContaining('BSH-0013').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.reportDamage));
    await fillReport(tester);

    await lockAndUnlock(tester);

    await expectReport(tester);
    await tapVisible(tester, find.text(S.damageSend));
    expect(server.data('damage.report'), containsPair('stage', 'card'));
    expect(find.byType(DamageReportScreen), findsNothing);
  });
}
