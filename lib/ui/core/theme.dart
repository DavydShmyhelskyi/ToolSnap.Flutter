import 'package:material_ui/material_ui.dart';

/// Тема застосунку: Material 3 з помаранчевим акцентом, як у MAUI-версії.
abstract final class AppTheme {
  static const _seed = Color(0xFFE65100);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    // fidelity зберігає насиченість акценту; типова схема робить його бурим.
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}
