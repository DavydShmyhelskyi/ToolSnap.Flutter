import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_icon_service.dart';

/// Вибір піктограми застосунку. Зберігається на телефоні (і в самій системі:
/// стан alias-ів переживає оновлення), запитів до сервера немає.
class AppIconRepository extends ChangeNotifier {
  AppIconRepository({required this._service, required this._prefs});

  static const _key = 'app_icon';

  final AppIconService _service;
  final SharedPreferences _prefs;

  AppIconVariant _variant = AppIconVariant.main;

  bool get isSupported => _service.isSupported;
  AppIconVariant get variant => _variant;

  /// Читає стан системи; якщо він розійшовся зі збереженим вибором (наприклад,
  /// після перевстановлення з резервної копії налаштувань), повертає вибір.
  Future<void> restore() async {
    if (!isSupported) return;
    try {
      final saved = _prefs.getString(_key);
      final system = await _service.current();
      if (saved != null && AppIconVariant.fromName(saved) != system) {
        await _service.select(AppIconVariant.fromName(saved));
        _variant = AppIconVariant.fromName(saved);
      } else {
        _variant = system;
      }
      notifyListeners();
    } on Exception {
      // Піктограма не критична: застосунок працює й без неї.
    }
  }

  /// `false` — система не прийняла вибір (піктограма лишилась попередньою).
  Future<bool> select(AppIconVariant variant) async {
    try {
      await _service.select(variant);
    } on Exception {
      return false;
    }
    await _prefs.setString(_key, variant.name);
    _variant = variant;
    notifyListeners();
    return true;
  }
}
