import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/ui/core/widgets.dart';
import 'package:toolsnap_mobile/utils/json.dart';

/// U6: дата для заголовків днів і ширина декодування мініатюр.
void main() {
  test('дата дня — у місцевому поясі, без часу', () {
    final value = DateTime(2026, 12, 9, 23, 59);
    expect(formatDate(value), '09.12.2026');
  });

  testWidgets('мініатюра декодується до свого розміру, а не повного фото', (
    tester,
  ) async {
    late int width;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            width = decodeWidth(context, 56);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(width, 168);
  });
}
