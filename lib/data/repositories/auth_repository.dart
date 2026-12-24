import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/auth_models.dart';
import '../services/api_client.dart';
import '../services/app_lock_service.dart';
import '../services/biometric_service.dart';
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
    required this._lock,
  }) {
    _api.onSessionExpired = _onSessionExpired;
    _api.onRefreshed = _refreshed;
  }

  /// Скільки живе сесія телефона без звернень до сервера.
  static const sessionLifetime = Duration(days: 60);

  /// За скільки до кінця нагадувати.
  static const sessionWarning = Duration(days: 7);

  static const _extendedKey = 'session_extended_at';

  /// Коли сесія закінчиться, якщо не буде зв'язку з сервером.
  DateTime? get sessionEndsAt {
    final value = _prefs.getString(_extendedKey);
    return value == null
        ? null
        : DateTime.tryParse(value)?.add(sessionLifetime);
  }

  bool get sessionExpiringSoon {
    final ends = sessionEndsAt;
    return ends != null &&
        ends.difference(DateTime.now().toUtc()) < sessionWarning;
  }

  /// Роль змінили в панелі: інші дозволи й інший набір даних.
  void Function()? onRoleChanged;

  void _refreshed(SessionUser user) {
    final before = _user;
    if (before != null && before.id == user.id && before.role != user.role) {
      unawaited(_saveUser(user));
      onRoleChanged?.call();
    }
    _markExtended();
  }

  void _markExtended() {
    unawaited(
      _prefs.setString(_extendedKey, DateTime.now().toUtc().toIso8601String()),
    );
    notifyListeners();
  }

  static const _userKey = 'current_user';

  final ApiClient _api;
  final TokenStorage _tokens;
  final SharedPreferences _prefs;
  final BiometricService _biometrics;
  final AppLockService _lock;

  AuthStatus _status = AuthStatus.signedOut;
  AuthStatus get status => _status;

  /// Сповіщає лише про те, від чого залежить маршрут: [status], тимчасовий пароль і
  /// роль. Інші зміни (PIN, біометрія) не повинні перебудовувати навігацію.
  final ValueNotifier<(AuthStatus, bool, String?)> routeChanges = ValueNotifier(
    (AuthStatus.signedOut, false, null),
  );

  (AuthStatus, bool, String?) get _routeState =>
      (_status, mustChangePassword, _user?.role);

  bool get mustChangePassword => _user?.mustChangePassword ?? false;

  @override
  void notifyListeners() {
    routeChanges.value = _routeState;
    super.notifyListeners();
  }

  SessionUser? _user;

  /// Від чийого імені працює застосунок; у режимі презентації — вигадана людина.
  SessionUser? get user => _showcase ?? _user;

  /// Власник сесії, навіть у режимі презентації.
  SessionUser? get account => _user;

  SessionUser? _showcase;
  bool get inShowcase => _showcase != null;

  /// Режим вмикає й вимикає лише `ShowcaseRepository`: він міняє ще й базу з підпискою.
  void enterShowcase(SessionUser person) {
    _showcase = person;
    _api.showcaseUser = person.id;
    notifyListeners();
  }

  void leaveShowcase() {
    _showcase = null;
    _api.showcaseUser = null;
    notifyListeners();
  }

  /// Прибирає режим презентації перед кінцем сесії. Задає [ShowcaseRepository].
  void Function()? onDropShowcase;

  bool _hasPin = false;

  /// Чи налаштовано швидкий вхід.
  bool get hasPin => _hasPin;

  bool _biometricEnabled = false;

  /// Біометрія — надбудова над PIN: без нього вона не діє.
  bool get biometricEnabled => _hasPin && _biometricEnabled;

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
    _hasPin = await _lock.hasPin();
    _biometricEnabled = await _lock.biometricEnabled();
    // Без PIN (сесія зі старої версії) пускаємо далі — маршрутизатор
    // одразу відправить на обов'язкове створення PIN-коду.
    _status = _hasPin ? AuthStatus.locked : AuthStatus.signedIn;
    routeChanges.value = _routeState;
  }

  /// Перевіряє логін і пароль та зберігає сесію.
  ///
  /// Статус при цьому не змінюється: екран входу спершу може запропонувати
  /// швидкий вхід, а потім викликає [enterApp].
  Future<Result<SessionUser>> login(String login, String password) async {
    try {
      final json = await _api.post(
        'auth/login',
        body: LoginRequest(login: login, password: password).toJson(),
        authorized: false,
      );
      return Ok(await _startSession(json));
    } on ApiException catch (e) {
      return Err(switch (e.statusCode) {
        400 || 401 => S.loginWrongCredentials,
        // Вхід тимчасово заблоковано після невдач: інакше людина пробувала б далі.
        429 => S.tooManyAttempts,
        _ => S.loginFailed,
      });
    } on Exception {
      return Err(S.noConnection);
    }
  }

  /// Самостійна реєстрація: нова компанія, а той, хто реєструється, — власник компанії.
  /// Далі так само, як після [login].
  Future<Result<SessionUser>> register(RegisterRequest request) async {
    try {
      final json = await _api.post(
        'auth/register',
        body: request.toJson(),
        authorized: false,
      );
      return Ok(await _startSession(json));
    } on ApiException catch (e) {
      return Err(e.statusCode == 409 ? S.registerEmailTaken : S.registerFailed);
    } on Exception {
      return Err(S.noConnection);
    }
  }

  Future<SessionUser> _startSession(Object? json) async {
    final auth = AuthResponse.fromJson(json as Map<String, Object?>);
    _api.sessionChanged();
    await _tokens.save(
      accessToken: auth.accessToken,
      refreshToken: auth.refreshToken,
    );
    await _saveUser(auth.user);
    _markExtended();
    // PIN попереднього користувача цьому не належить.
    await _clearQuickLogin();
    return auth.user;
  }

  Future<void> _saveUser(SessionUser user) async {
    _user = user;
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Тимчасовий пароль змінено — застосунок відкривається повністю.
  Future<void> markPasswordChanged() async {
    final user = _user;
    if (user == null) return;
    await _saveUser(user.withPasswordChanged());
    notifyListeners();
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
    await _lock.setPin(pin);
    _hasPin = true;
    notifyListeners();
  }

  /// Перевіряє поточний PIN, не змінюючи стан сесії (перед зміною PIN).
  Future<PinUnlock> checkPin(String pin) => _check(pin, unlock: false);

  /// Відкриває закриту сесію PIN-кодом.
  Future<PinUnlock> unlockWithPin(String pin) => _check(pin, unlock: true);

  Future<PinUnlock> _check(String pin, {required bool unlock}) async {
    switch (await _lock.verify(pin)) {
      case PinCheck.correct:
        if (unlock && _status == AuthStatus.locked) {
          _status = AuthStatus.signedIn;
          notifyListeners();
        }
        return const PinUnlocked();
      case PinCheck.wrong:
        return PinWrong(await _lock.attemptsLeft());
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
    await _lock.forgetFailures();
    // Поки людина прикладала палець, сесія могла закінчитися.
    if (_status != AuthStatus.locked) return false;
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
    await _lock.setBiometricEnabled(enabled);
    _biometricEnabled = enabled;
    notifyListeners();
    return true;
  }

  // ------------------------------------------------------- блокування

  /// Екран, на який повернутися після розблокування (зйомка чи підтвердження).
  /// Лише в пам'яті: після перезапуску застосунок відкривається з головної.
  String? resumeLocation;

  /// Екран зі сповіщення, натиснутого при закритій сесії: відкривається одразу після
  /// входу. Неправильний PIN його не чіпає; вихід чи інший користувач — очищає.
  String? notificationTarget;

  /// Натиснуто сповіщення. Без сесії нічого не запам'ятовуємо.
  void openFromNotification(String route) {
    if (_status == AuthStatus.locked) notificationTarget = route;
  }

  /// Закриває застосунок до введення PIN (після довгої паузи у фоні).
  void lock() {
    if (_status != AuthStatus.signedIn || !_hasPin) return;
    _status = AuthStatus.locked;
    notifyListeners();
  }

  /// Триває вихід: відповідь синхронізації вже не можна записувати в очищену базу.
  bool get leaving => _leaving;
  bool _leaving = false;

  Future<void> logout() async {
    _leaving = true;
    try {
      await _logout();
    } finally {
      _leaving = false;
    }
  }

  Future<void> _logout() async {
    if (inShowcase) onDropShowcase?.call();
    resumeLocation = null;
    notificationTarget = null;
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
    await _lock.clear();
    // Ні після виходу, ні іншому користувачу чужий екран не відкриваємо.
    resumeLocation = null;
    notificationTarget = null;
    _hasPin = false;
    _biometricEnabled = false;
  }

  Future<void> _clearSession() async {
    if (inShowcase) onDropShowcase?.call();
    _api.sessionChanged();
    await _tokens.clear();
    await _prefs.remove(_userKey);
    await _clearQuickLogin();
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
}
