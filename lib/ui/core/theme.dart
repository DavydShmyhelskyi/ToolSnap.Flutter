import 'package:material_ui/material_ui.dart';

import 'tones.dart';

/// Тема застосунку. Колір бренду, шрифт, нейтральні тони й заокруглення ті самі, що в
/// панелі (`ToolSnap.Admin/src/theme/theme.js`): дві програми мають виглядати одним продуктом.
abstract final class AppTheme {
  /// Помаранчевий ToolSnap; білий текст на ньому — 5,2:1.
  static const brand = Color(0xFFC2410C);

  /// Він же для темної теми: світліший, із темним текстом.
  static const _brandOnDark = Color(0xFFFF9A5C);

  static const radius = 16.0;

  /// Готові кольори шапки (ті самі, що акценти панелі): на кожному білий текст читається.
  static const headerColors = [
    Color(0xFF1D4ED8),
    Color(0xFF0F766E),
    Color(0xFF6D28D9),
    Color(0xFFB45309),
    Color(0xFFBE185D),
    Color(0xFF15803D),
    Color(0xFF334155),
  ];

  static final ThemeData light = build(Brightness.light);
  static final ThemeData dark = build(Brightness.dark);

  /// [header] `null` — колір бренду.
  static ThemeData build(Brightness brightness, {Color? header}) {
    final dark = brightness == Brightness.dark;
    final scheme = _scheme(header ?? brand, dark: dark, own: header != null);
    // У темній темі яскрава смуга вгорі сліпить: шапка кольорова, лише якщо її вибрали.
    final bar = dark && header == null ? scheme.surface : header ?? brand;
    final onBar = dark && header == null ? scheme.onSurface : Colors.white;

    final base = ThemeData(colorScheme: scheme, fontFamily: 'Manrope');
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    const label = TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    return base.copyWith(
      textTheme: _text(base.textTheme),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: bar,
        foregroundColor: onBar,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: onBar,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: onBar,
        // Прозоріший не дотягує до контрасту 4,5 на світліших шапках.
        unselectedLabelColor: onBar.withValues(alpha: 0.95),
        indicatorColor: onBar,
        dividerColor: Colors.transparent,
        labelStyle: label,
        unselectedLabelStyle: label.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        errorMaxLines: 3,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          textStyle: label,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: label,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: label),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        extendedTextStyle: label,
        shape: shape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        // Більший кегль розривав би довгі слова на вузькому екрані.
        titleTextStyle: _text(base.textTheme).headlineSmall
            ?.copyWith(fontSize: 20, color: scheme.onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: scheme.surface),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
      ),
      // Значення праворуч у рядку читається так само, як підпис ліворуч.
      listTileTheme: ListTileThemeData(
        leadingAndTrailingTextStyle: base.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }

  static ColorScheme _scheme(
    Color accent, {
    required bool dark,
    required bool own,
  }) {
    final base = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    // Попередження й помилки м'які й узгоджені з вибраним кольором; картки, смужки й мітки
    // беруть їх зі схеми.
    final (bad, onBad) = Tone.bad.of(accent, dark: dark);
    final (waiting, onWaiting) = Tone.waiting.of(accent, dark: dark);
    if (dark) {
      const page = Color(0xFF0E1424);
      final primary = own ? _lighten(accent) : _brandOnDark;
      return base.copyWith(
        primary: primary,
        onPrimary: const Color(0xFF0B1020),
        primaryContainer: Color.alphaBlend(
          primary.withValues(alpha: 0.2),
          page,
        ),
        onPrimaryContainer: _mix(primary, Colors.white, 0.6),
        secondaryContainer: const Color(0xFF243049),
        onSecondaryContainer: const Color(0xFFE8EDF9),
        error: Tone.bad.text(accent, const [
          page,
          Color(0xFF161D31),
          Color(0xFF212A43),
        ], dark: true),
        onError: const Color(0xFF0B1020),
        errorContainer: bad,
        onErrorContainer: onBad,
        tertiaryContainer: waiting,
        onTertiaryContainer: onWaiting,
        surface: page,
        onSurface: const Color(0xFFE8EDF9),
        onSurfaceVariant: const Color(0xFFA9B4CD),
        surfaceContainerLowest: const Color(0xFF161D31),
        surfaceContainerLow: const Color(0xFF161D31),
        surfaceContainer: const Color(0xFF1B2339),
        surfaceContainerHigh: const Color(0xFF212A43),
        surfaceContainerHighest: const Color(0xFF29334F),
        outline: const Color(0xFF66718C),
        outlineVariant: const Color(0xFF29334F),
        inverseSurface: const Color(0xFFE8EDF9),
        onInverseSurface: const Color(0xFF1B2339),
      );
    }
    return base.copyWith(
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: _mix(accent, Colors.white, 0.86),
      onPrimaryContainer: _mix(accent, Colors.black, 0.45),
      secondaryContainer: const Color(0xFFE6EBF4),
      onSecondaryContainer: const Color(0xFF1F2A44),
      error: Tone.bad.text(accent, const [
        Colors.white,
        Color(0xFFF4F6FA),
        Color(0xFFE6EAF2),
      ], dark: false),
      onError: Colors.white,
      errorContainer: bad,
      onErrorContainer: onBad,
      tertiaryContainer: waiting,
      onTertiaryContainer: onWaiting,
      surface: const Color(0xFFF4F6FA),
      onSurface: const Color(0xFF111827),
      onSurfaceVariant: const Color(0xFF4B5565),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: const Color(0xFFEDF0F6),
      surfaceContainerHigh: const Color(0xFFE6EAF2),
      surfaceContainerHighest: const Color(0xFFDEE3ED),
      outline: const Color(0xFF7C879B),
      outlineVariant: const Color(0xFFDDE2EC),
      inverseSurface: const Color(0xFF1F2A44),
      onInverseSurface: const Color(0xFFF4F6FA),
    );
  }

  static TextTheme _text(TextTheme base) {
    TextStyle? weight(TextStyle? style, FontWeight weight) =>
        style?.copyWith(fontWeight: weight, letterSpacing: 0);
    return base.copyWith(
      displaySmall: weight(base.displaySmall, FontWeight.w800),
      headlineMedium: weight(base.headlineMedium, FontWeight.w800),
      headlineSmall: weight(base.headlineSmall, FontWeight.w800),
      titleLarge: weight(base.titleLarge, FontWeight.w800),
      titleMedium: weight(base.titleMedium, FontWeight.w700),
      titleSmall: weight(base.titleSmall, FontWeight.w700),
      labelLarge: weight(base.labelLarge, FontWeight.w700),
      bodyLarge: weight(base.bodyLarge, FontWeight.w500),
      bodyMedium: weight(base.bodyMedium, FontWeight.w500),
      bodySmall: weight(base.bodySmall, FontWeight.w500),
    );
  }

  static Color _mix(Color from, Color to, double amount) =>
      Color.lerp(from, to, amount)!;

  /// Той самий відтінок, але читається на темному.
  static Color _lighten(Color color) =>
      HSLColor.fromColor(color).withLightness(0.74).toColor();
}
