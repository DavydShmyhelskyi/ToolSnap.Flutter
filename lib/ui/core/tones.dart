import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Що означає колір. Відтінок лише трохи зсувається до вибраного кольору оформлення, а значення
/// лишається: добре — зелене, чекає — жовто-помаранчеве, погано — червоне. Ті самі правила, що в
/// панелі (`ToolSnap.Admin/src/theme/tones.js`).
enum Tone {
  good(146, 14),
  waiting(34, 6),
  bad(2, 6);

  const Tone(this._hue, this._shift);

  final double _hue;

  /// Найбільший зсув; у помаранчевого й червоного менший, щоб вони не злилися.
  final double _shift;

  static final _cache = <(Tone, int, bool), (Color, Color)>{};

  /// М'яке тло й текст на ньому для кольору оформлення [accent]; контраст — від 4,5:1.
  (Color background, Color foreground) of(Color accent, {required bool dark}) =>
      _cache[(this, accent.toARGB32(), dark)] ??= _build(accent, dark);

  (Color, Color) _build(Color accent, bool dark) {
    final hue = _towards(HSLColor.fromColor(accent).hue);
    final background = _hsl(hue, dark ? 0.32 : 0.58, dark ? 0.2 : 0.92);
    return (
      background,
      readable(hue, dark ? 0.62 : 0.6, dark ? 0.76 : 0.32, [
        background,
      ], dark: dark),
    );
  }

  /// Насичений відтінок для тексту й значків прямо на [surfaces].
  Color text(Color accent, List<Color> surfaces, {required bool dark}) =>
      readable(
        _towards(HSLColor.fromColor(accent).hue),
        dark ? 0.6 : 0.58,
        dark ? 0.66 : 0.42,
        surfaces,
        dark: dark,
      );

  double _towards(double accent) {
    final way = (accent - _hue + 540) % 360 - 180;
    return (_hue + way.sign * min(way.abs() * 0.25, _shift) + 360) % 360;
  }

  static Color _hsl(double hue, double saturation, double lightness) =>
      HSLColor.fromAHSL(1, hue, saturation, lightness).toColor();

  /// Найближчий до [lightness] відтінок, який читається на кожному з [backgrounds].
  static Color readable(
    double hue,
    double saturation,
    double lightness,
    List<Color> backgrounds, {
    required bool dark,
  }) {
    for (var l = lightness; l >= 0 && l <= 1; l += dark ? 0.01 : -0.01) {
      final color = _hsl(hue, saturation, l);
      if (backgrounds.every((b) => contrast(color, b) >= 4.5)) return color;
    }
    return dark ? Colors.white : Colors.black;
  }

  /// Контраст за WCAG 2.2.
  static double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return (max(x, y) + 0.05) / (min(x, y) + 0.05);
  }
}
