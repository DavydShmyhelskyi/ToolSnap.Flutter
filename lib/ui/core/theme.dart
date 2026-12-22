import 'package:material_ui/material_ui.dart';

/// Тема застосунку: Material 3 з помаранчевим акцентом, як у MAUI-версії.
abstract final class AppTheme {
  static const _seed = Color(0xFFE65100);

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

  /// [header] `null` — стандартна шапка теми.
  static ThemeData build(Brightness brightness, {Color? header}) => ThemeData(
    // fidelity зберігає насиченість акценту; типова схема робить його бурим.
    colorScheme: ColorScheme.fromSeed(
      seedColor: header ?? _seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    ),
    appBarTheme: header == null
        ? null
        : AppBarTheme(backgroundColor: header, foregroundColor: Colors.white),
    tabBarTheme: header == null
        ? null
        : const TabBarThemeData(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xCCFFFFFF),
            indicatorColor: Colors.white,
          ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}
