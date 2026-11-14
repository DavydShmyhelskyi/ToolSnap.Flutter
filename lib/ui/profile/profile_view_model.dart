import 'package:material_ui/material_ui.dart';

import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../utils/result.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._auth,
    required this._settings,
    required this._users,
  }) {
    _auth.addListener(notifyListeners);
    _settings.addListener(notifyListeners);
    _loadBiometricAvailability();
  }

  final AuthRepository _auth;
  final SettingsRepository _settings;
  final UserRepository _users;

  SessionUser? get user => _auth.user;
  ThemeMode get themeMode => _settings.themeMode;
  bool get biometricEnabled => _auth.biometricEnabled;

  /// Чи налаштовано PIN-код (без нього біометрія недоступна).
  bool get hasPin => _auth.hasPin;

  Future<void> removePin() => _auth.removePin();

  bool _biometricAvailable = false;

  /// Перемикач біометрії показуємо лише там, де вона є.
  bool get biometricAvailable => _biometricAvailable;

  Future<void> _loadBiometricAvailability() async {
    _biometricAvailable = await _auth.isBiometricAvailable();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) => _settings.setThemeMode(mode);

  Future<void> setBiometricEnabled(bool enabled) =>
      _auth.setBiometricEnabled(enabled);

  bool _changingPassword = false;
  bool get changingPassword => _changingPassword;

  /// Повертає `null` при успіху або текст помилки.
  Future<String?> changePassword(String current, String next) async {
    final userId = _auth.user?.id;
    if (userId == null) return null;

    _changingPassword = true;
    notifyListeners();
    final result = await _users.changePassword(
      userId: userId,
      currentPassword: current,
      newPassword: next,
    );
    _changingPassword = false;
    notifyListeners();
    return switch (result) {
      Ok() => null,
      Err(:final message) => message,
    };
  }

  Future<void> logout() => _auth.logout();

  @override
  void dispose() {
    _auth.removeListener(notifyListeners);
    _settings.removeListener(notifyListeners);
    super.dispose();
  }
}
