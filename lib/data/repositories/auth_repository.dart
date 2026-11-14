import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/auth_models.dart';
import '../services/api_client.dart';
import '../services/biometric_service.dart';
import '../services/pin_service.dart';
import '../services/token_storage.dart';

enum AuthStatus {
  /// Сесії немає — потрібен вхід паролем.
  signedOut,

  /// Сесія збережена, але закрита PIN-кодом (і, можливо, біометрією).
  locked,

  /// Користувач у застосунку.
  signedIn,
}

/// Підсумок спроби відкрити застосунок PIN-кодом.
sealed class PinUnlock {
  const PinUnlock();
}

final class PinUnlocked extends PinUnlock {
  const PinUnlocked();
}

final class PinWrong extends PinUnlock {
  const PinWrong(this.attemptsLeft);

  final int attemptsLeft;
}

/// Спроби вичерпано: сесію завершено, потрібен вхід паролем.
final class PinExhausted extends PinUnlock {
  const PinExhausted();
}

/// Єдине джерело правди про сесію: поточний користувач, вхід, вихід,
/// відновлення після перезапуску та швидкий вхід (PIN + біометрія).
///
/// Швидкий вхід не зберігає пароль: він лише відкриває вже збережену
/// сесію (refresh-токен). Біометрія — надбудова над PIN: без PIN її
/// увімкнути не можна, і PIN завжди лишається запасним способом.
class AuthRepository extends ChangeNotifier {
  AuthRepository({
    required this._api,
    required this._tokens,
    required this._prefs,
    required this._biometrics,
    required this._pin,
  }) {
    _api.onSessionExpired = _onSessionExpired;
  }

  static const _userKey = 'current_user';
  static const _biometricKey = 'biometric_enabled';

  final ApiClient _api;
  final TokenStorage _tokens;
  final SharedPreferences _prefs;
  final BiometricService _biometrics;
  final PinService _pin;

  AuthStatus _status = AuthStatus.signedOut;
  AuthStatus get status => _status;

  /// Сповіщає лише про зміну [status]. На нього підписаний маршрутизатор:
  /// інші зміни (PIN, біометрія) не повинні перебудовувати навігацію.
  final ValueNotifier<AuthStatus> statusChanges = ValueNotifier(
    AuthStatus.signedOut,
  );

  @override
  void notifyListeners() {
    statusChanges.value = _status;
    super.notifyListeners();
  }

  SessionUser? _user;
  SessionUser? get user => _user;

  bool _hasPin = false;

  /// Чи налаштовано швидкий вхід.
  bool get hasPin => _hasPin;

  bool get biometricEnabled =>
      _hasPin && (_prefs.getBool(_biometricKey) ?? false);

  Future<bool> isBiometricAvailable() => _biometrics.isAvailable();

  /// Викликається перед виходом, поки сесія ще дійсна
  /// (наприклад, щоб відписати пристрій від push).
  Future<void> Function(String userId)? onBeforeLogout;

  /// Відновлює сесію при старті: достатньо кешованого користувача
  /// та refresh-токена. З PIN-кодом сесія відновлюється закритою.
  Future<void> restore() async {
    final cached = _prefs.getString(_userKey);
    final refreshToken = await _tokens.readRefreshToken();
    if (cached == null || refreshToken == null) return;

    _user = SessionUser.fromJson(jsonDecode(cached) as Map<String, Object?>);
    _hasPin = await _pin.hasPin();
    _status = _hasPin ? AuthStatus.locked : AuthStatus.signedIn;
    statusChanges.value = _status;
  }

  /// Перевіряє пошту й пароль і зберігає сесію.
  ///
  /// Статус при цьому не змінюється: екран входу спершу може запропонувати
  /// швидкий вхід, а потім викликає [enterApp].
  Future<Result<SessionUser>> login(String email, String password) async {
    try {
      final json = await _api.post(
        'auth/login',
        body: LoginRequest(email: email, password: password).toJson(),
        authorized: false,
      );
      final auth = AuthResponse.fromJson(json as Map<String, Object?>);
      await _tokens.save(
        accessToken: auth.accessToken,
        refreshToken: auth.refreshToken,
      );
      await _prefs.setString(_userKey, jsonEncode(auth.user.toJson()));
      _user = auth.user;
      // PIN попереднього користувача цьому не належить.
      await _clearQuickLogin();
      return Ok(auth.user);
    } on ApiException catch (e) {
      final wrongCredentials = e.statusCode == 400 || e.statusCode == 401;
      return Err(wrongCredentials ? S.loginWrongCredentials : S.loginFailed);
    } on Exception {
      return const Err(S.noConnection);
    }
  }

  /// Пускає користувача в застосунок після успішного [login].
  void enterApp() {
    if (_user == null) return;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  // ---------------------------------------------------------------- PIN

  /// Задає або змінює PIN-код.
  Future<void> setPin(String pin) async {
    await _pin.setPin(pin);
    _hasPin = true;
    notifyListeners();
  }

  /// Вимикає швидкий вхід повністю (разом з біометрією).
  Future<void> removePin() async {
    await _clearQuickLogin();
    notifyListeners();
  }

  /// Перевіряє поточний PIN, не змінюючи стан сесії (перед зміною PIN).
  Future<PinUnlock> checkPin(String pin) => _check(pin, unlock: false);

  /// Відкриває закриту сесію PIN-кодом.
  Future<PinUnlock> unlockWithPin(String pin) => _check(pin, unlock: true);

  Future<PinUnlock> _check(String pin, {required bool unlock}) async {
    switch (await _pin.verify(pin)) {
      case PinCheck.correct:
        if (unlock && _status == AuthStatus.locked) {
          _status = AuthStatus.signedIn;
          notifyListeners();
        }
        return const PinUnlocked();
      case PinCheck.wrong:
        return PinWrong(await _pin.attemptsLeft());
      case PinCheck.locked:
        // Перебір PIN-коду: завершуємо сесію, далі — лише пароль.
        await logout();
        return const PinExhausted();
    }
  }

  // ---------------------------------------------------------- біометрія

  /// Знімає блокування біометрією. Невдача нічого не ламає — лишається PIN.
  Future<bool> unlockWithBiometrics() async {
    if (_status != AuthStatus.locked || !biometricEnabled) return false;
    if (!await _biometrics.authenticate(S.biometricReason)) return false;
    _status = AuthStatus.signedIn;
    notifyListeners();
    return true;
  }

  /// Вмикає або вимикає біометрію. Потребує PIN; перед увімкненням
  /// просить підтвердити біометрію.
  Future<bool> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      if (!_hasPin) return false;
      if (!await _biometrics.authenticate(S.biometricReason)) return false;
    }
    await _prefs.setBool(_biometricKey, enabled);
    notifyListeners();
    return true;
  }

  // ------------------------------------------------------- блокування

  /// Закриває застосунок до введення PIN (після довгої паузи у фоні).
  void lock() {
    if (_status != AuthStatus.signedIn || !_hasPin) return;
    _status = AuthStatus.locked;
    notifyListeners();
  }

  Future<void> logout() async {
    final userId = _user?.id;
    if (userId != null) await onBeforeLogout?.call(userId);
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _api.post(
          'auth/revoke',
          body: RefreshTokenRequest(refreshToken).toJson(),
        );
      } on Exception {
        // Сервер недоступний — локальну сесію все одно завершуємо.
      }
    }
    await _clearSession();
  }

  void _onSessionExpired() => unawaited(_clearSession());

  Future<void> _clearQuickLogin() async {
    await _pin.clear();
    await _prefs.remove(_biometricKey);
    _hasPin = false;
  }

  Future<void> _clearSession() async {
    await _tokens.clear();
    await _prefs.remove(_userKey);
    await _clearQuickLogin();
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
}
