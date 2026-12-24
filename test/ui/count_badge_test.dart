import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/ui/core/count_badge.dart';
import 'package:toolsnap_mobile/ui/core/theme.dart';

/// Кружечки з кількістю видно повністю на вузькому екрані, зокрема «99+» і з більшим шрифтом.
void main() {
  for (final count in [1, 9, 120]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('кількість $count, шрифт ×$scale', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        Widget button(IconData icon) => IconButton(
          onPressed: () {},
          icon: CountBadge(count: count, child: Icon(icon)),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              appBar: AppBar(
                title: const Text('Мої інструменти'),
                actions: [
                  button(Icons.cloud_upload_outlined),
                  button(Icons.notifications_outlined),
                ],
              ),
            ),
          ),
        );

        final label = find.text(count > 99 ? '99+' : '$count');
        expect(label, findsNWidgets(2));
        final bar = tester.getRect(find.byType(AppBar));
        final badges = [
          for (var i = 0; i < 2; i++)
            // Кружечок ширший за напис на відступи.
            tester.getRect(
              find
                  .ancestor(of: label.at(i), matching: find.byType(Container))
                  .first,
            ),
        ];
        for (final (i, badge) in badges.indexed) {
          final button = tester.getRect(find.byType(IconButton).at(i));
          expect(badge.top, greaterThanOrEqualTo(bar.top));
          expect(badge.right, lessThanOrEqualTo(bar.right));
          // Не заходить на сусідню кнопку.
          expect(badge.left, greaterThanOrEqualTo(button.left));
          expect(badge.right, lessThanOrEqualTo(button.right));
          final text = tester.getRect(label.at(i));
          expect(badge.width, greaterThanOrEqualTo(text.width));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('понад 99 — «99+»', () {
    expect([1, 9, 99, 100, 1200].map(countLabel), [
      '1',
      '9',
      '99',
      '99+',
      '99+',
    ]);
  });
}
