import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';

import '../fakes.dart';

/// Екран підтвердження переживає блокування PIN: фото, інструмент і термін.
void main() {
  late FakeServer server;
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
    connectivity = FakeConnectivity();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    connectivity: connectivity,
  );

  Future<void> photograph(WidgetTester tester) async {
    await tapVisible(tester, find.text(S.takeTool));
    await tapVisible(tester, find.text(S.camera));
  }

  /// Ручний вибір: тип, конкретний інструмент і термін повернення.
  Future<void> chooseByHand(WidgetTester tester) async {
    await tapVisible(tester, find.text(S.chooseManually));
    await tapVisible(
      tester,
      find.byType(DropdownButtonFormField<TitledItem?>).first,
    );
    await tester.tap(find.text('перфоратор').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.textContaining('BSH-0099').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.setDeadline));
  }

  Future<void> lockAndUnlock(WidgetTester tester) async {
    tester.element(find.byType(Scaffold).first).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmScreen), findsNothing);
    await enterPin(tester, testPin);
    expect(find.byType(ConfirmScreen), findsOneWidget);
  }

  /// Вибраний інструмент і ввімкнений термін на місці.
  Future<void> expectSelection(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text(S.setDeadline),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(
      tester
          .widget<SearchPickerField<Tool>>(find.byType(SearchPickerField<Tool>))
          .value
          ?.serialNumber,
      'BSH-0099',
    );
  }

  testWidgets(
    'ручний вибір: після PIN дія йде з фото, інструментом і терміном',
    (tester) async {
      await start(tester);
      await photograph(tester);
      await chooseByHand(tester);

      await lockAndUnlock(tester);
      await expectSelection(tester);
      // Двічі поспіль теж.
      await lockAndUnlock(tester);
      await expectSelection(tester);
      await tapVisible(tester, find.text(S.confirm));

      expect(server.data('tool.take')['toolId'], spareDrillId);
      expect(server.data('tool.take')['dueAt'], isNotNull);
      expect(server.files('tool.take'), hasLength(1));
    },
  );

  testWidgets('без мережі: після PIN у черзі дія з фото', (tester) async {
    await start(tester);
    server.offline = true;
    await photograph(tester);
    await chooseByHand(tester);

    await lockAndUnlock(tester);
    await expectSelection(tester);
    await tapVisible(tester, find.text(S.confirm));
    expect(server.actions, isEmpty);

    server.offline = false;
    connectivity.restore();
    await tester.pumpAndSettle();

    expect(server.data('tool.take')['toolId'], spareDrillId);
    expect(server.data('tool.take')['dueAt'], isNotNull);
    expect(server.files('tool.take'), hasLength(1));
  });

  testWidgets('результат із черги: вибраний інструмент і термін після PIN', (
    tester,
  ) async {
    server
      ..detectionQueue = true
      ..jobStatuses = ['succeeded'];
    await start(tester);
    await photograph(tester);
    await tester.tap(find.text(S.recognize));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.textContaining('BSH-0099').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.setDeadline));

    await lockAndUnlock(tester);
    await expectSelection(tester);
    await tapVisible(tester, find.text(S.confirm));

    expect(server.data('tool.take')['toolId'], spareDrillId);
    expect(server.data('tool.take')['dueAt'], isNotNull);
  });

  testWidgets('вийшли з підтвердження самі — вибір забуто', (tester) async {
    await start(tester);
    await photograph(tester);
    await chooseByHand(tester);
    final context = tester.element(find.byType(ConfirmScreen));
    final drafts = context.read<DetectionDraftStore>();
    expect(drafts.hasPendingConfirm, isTrue);

    GoRouter.of(context).pop();
    await tester.pumpAndSettle();

    expect(drafts.hasPendingConfirm, isFalse);
    expect(drafts.savedConfirm, isNull);
  });
}
