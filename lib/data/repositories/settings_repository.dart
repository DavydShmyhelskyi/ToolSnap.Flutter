import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальні налаштування застосунку. Поки що лише тема.
class SettingsRepository extends ChangeNotifier {
  SettingsRepository(this._prefs);

  static const _themeKey = 'app_theme';

  final SharedPreferences _prefs;

  ThemeMode get themeMode => switch (_prefs.getString(_themeKey)) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static const _colorKey = 'header_color';

  Color? get headerColor => switch (_prefs.getInt(_colorKey)) {
    final value? => Color(value),
    null => null,
  };

  Future<void> setHeaderColor(Color? color) async {
    if (color == null) {
      await _prefs.remove(_colorKey);
    } else {
      await _prefs.setInt(_colorKey, color.toARGB32());
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    notifyListeners();
  }
}
