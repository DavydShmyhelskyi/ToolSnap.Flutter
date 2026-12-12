import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/config/strings.dart';

/// Проходить діалог доказів: знімає всі потрібні фото, вводить пробіг і підтверджує.
Future<void> passEvidence(WidgetTester tester, {String usage = '1000'}) async {
  for (final label in const [
    S.photoOfTool,
    S.sideFront,
    S.sideBack,
    S.sideLeft,
    S.sideRight,
    S.sideDashboard,
  ]) {
    final button = find.text(label);
    if (button.evaluate().isEmpty) continue;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
  final field = find.widgetWithText(TextField, S.usageLabel);
  if (field.evaluate().isNotEmpty) await tester.enterText(field, usage);
  await tester.tap(find.text(S.evidenceConfirm));
  await tester.pumpAndSettle();
}
