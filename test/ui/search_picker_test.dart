import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';

/// U4: вибір зі списку з пошуком.
void main() {
  Future<String?> pick(
    WidgetTester tester,
    List<String> options, {
    String? query,
    String? tap,
  }) async {
    String? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SearchPickerField<String>(
              label: S.recipient,
              hint: S.chooseRecipient,
              value: chosen,
              options: options,
              title: (o) => o,
              onChanged: (value) => setState(() => chosen = value),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SearchPickerField<String>));
    await tester.pumpAndSettle();
    if (query != null) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
    }
    if (tap != null) {
      await tester.tap(find.text(tap).last);
      await tester.pumpAndSettle();
    }
    return chosen;
  }

  testWidgets('читач екрана може відкрити список', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchPickerField<String>(
            label: S.recipient,
            value: null,
            options: const ['Іван Петренко'],
            title: (o) => o,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(SearchPickerField<String>)),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('пошук звужує список і без урахування регістру', (tester) async {
    await pick(tester, [
      'Іван Петренко',
      'Олена Коваль',
      'Петро Іванюк',
    ], query: 'ПЕТР');

    expect(find.widgetWithText(ListTile, 'Іван Петренко'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Петро Іванюк'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Олена Коваль'), findsNothing);
  });

  testWidgets('обраний варіант стає значенням поля', (tester) async {
    final chosen = await pick(
      tester,
      ['Іван Петренко', 'Олена Коваль'],
      query: 'олена',
      tap: 'Олена Коваль',
    );

    expect(chosen, 'Олена Коваль');
    expect(find.text('Олена Коваль'), findsOneWidget);
    expect(
      find.bySemanticsLabel('${S.recipient}: Олена Коваль'),
      findsOneWidget,
    );
  });

  testWidgets('нічого не знайдено — так і сказано', (tester) async {
    await pick(tester, ['Іван Петренко'], query: 'zzz');

    expect(find.text(S.nothingFound), findsOneWidget);
  });

  testWidgets('підпис порожнього поля не лежить на підказці', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchPickerField<String>(
            label: 'Отримувач',
            hint: 'Оберіть отримувача',
            options: const ['Іван'],
            title: (o) => o,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final label = tester.getRect(find.text('Отримувач'));
    final hint = tester.getRect(find.text('Оберіть отримувача'));
    expect(label.overlaps(hint), isFalse);
  });

  testWidgets('«Будь-який» знімає вибір, а закритий аркуш його не чіпає', (
    tester,
  ) async {
    String? chosen = 'Bosch';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SearchPickerField<String>(
              label: 'Бренд',
              anyLabel: 'Будь-який',
              value: chosen,
              options: const ['Bosch', 'Makita'],
              title: (o) => o,
              onChanged: (value) => setState(() => chosen = value),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SearchPickerField<String>));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(chosen, 'Bosch');

    await tester.tap(find.byType(SearchPickerField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Будь-який'));
    await tester.pumpAndSettle();
    expect(chosen, isNull);
    expect(find.text('Будь-який'), findsOneWidget);
  });

  testWidgets('500 варіантів: будуються лише видимі рядки', (tester) async {
    final options = [
      for (var i = 0; i < 500; i++) 'S/N: INV-${i.toString().padLeft(4, '0')}',
    ];
    await pick(tester, options);

    expect(find.byType(ListTile).evaluate().length, lessThan(40));

    await tester.enterText(find.byType(TextField), '0499');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'S/N: INV-0499'), findsOneWidget);
  });
}
