import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/ui/core/theme.dart';
import 'package:toolsnap_mobile/ui/core/tones.dart';
import 'package:toolsnap_mobile/ui/core/widgets.dart';

/// Мітки станів, картки прострочення й помилки: читаються з кожним кольором оформлення у двох
/// темах, а значення кольору не змінюється.
void main() {
  for (final brightness in Brightness.values) {
    for (final header in [null, ...AppTheme.headerColors]) {
      final name = '${brightness.name}, ${header ?? 'типовий'}';

      test('контраст не нижче 4,5:1 — $name', () {
        final colors = AppTheme.build(brightness, header: header).colorScheme;
        final weak = <String>[];
        void check(String what, Color text, Color background) {
          final value = Tone.contrast(text, background);
          if (value < 4.5) weak.add('$what: ${value.toStringAsFixed(2)}');
        }

        for (final chip in [
          StatusChip.good('добре', colors),
          StatusChip.waiting('чекає', colors),
          StatusChip.bad('погано', colors),
          StatusChip.plain('без оцінки', colors),
        ]) {
          check(chip.label, chip.foreground, chip.background);
        }
        for (final surface in [
          colors.surface,
          colors.surfaceContainerLowest,
          colors.surfaceContainerHigh,
        ]) {
          check('помилка на $surface', colors.error, surface);
        }
        check('кружечок', colors.onError, colors.error);
        expect(weak, isEmpty);
      });

      test('значення збережено — $name', () {
        final colors = AppTheme.build(brightness, header: header).colorScheme;
        double hue(Color color) => HSLColor.fromColor(color).hue;
        expect(
          hue(StatusChip.good('', colors).background),
          inInclusiveRange(128, 164),
        );
        expect(hue(colors.tertiaryContainer), inInclusiveRange(24, 44));
        expect((hue(colors.errorContainer) + 30) % 360, lessThanOrEqualTo(42));
      });
    }
  }

  test('відтінок залежить від вибраного кольору', () {
    Color good(Color? header) => StatusChip.good(
      '',
      AppTheme.build(Brightness.light, header: header).colorScheme,
    ).background;
    expect(good(null), isNot(good(AppTheme.headerColors[2])));
  });
}
