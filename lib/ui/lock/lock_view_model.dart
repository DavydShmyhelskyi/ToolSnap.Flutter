import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';

/// Екран розблокування: спершу біометрія, PIN — запасний шлях.
class LockViewModel extends ChangeNotifier {
  LockViewModel({required this._auth});

  final AuthRepository _auth;

  String? get userName => _auth.user?.fullName;

  String? _error;
  String? get error => _error;

  bool _checking = false;
  bool get checking => _checking;

  /// Показувати кнопку біометрії: її ввімкнено й пристрій її підтримує.
  bool biometricAvailable = false;

  /// Зростає з кожною помилкою — клавіатура за ним очищає поле й «труситься».
  int errorCount = 0;

  bool _disposed = false;

  /// Якщо біометрію ввімкнено й вона доступна — одразу показуємо системний
  /// запит. Скасування чи невдача просто лишають екран PIN.
  Future<void> init() async {
    if (!_auth.biometricEnabled) return;
    biometricAvailable = await _auth.isBiometricAvailable();
    _notify();
    if (biometricAvailable) await retryBiometrics();
  }

  Future<void> retryBiometrics() => _auth.unlockWithBiometrics();

  Future<void> submit(String pin) async {
    _checking = true;
    _notify();
    final PinUnlock result;
    try {
      result = await _auth.unlockWithPin(pin);
    } on Exception {
      // Разовий збій сховища ключів: клавіатура має лишитися робочою.
      _error = S.requestFailed;
      errorCount++;
      return;
    } finally {
      _checking = false;
      _notify();
    }
    switch (result) {
      case PinWrong(:final attemptsLeft):
        _error = S.pinWrong(attemptsLeft);
        errorCount++;
      // Після успіху чи вичерпання спроб маршрутизатор сам змінить екран.
      case PinUnlocked() || PinExhausted():
        _error = null;
    }
    _notify();
  }

  /// «Забули PIN?» — повний вихід: далі вхід поштою і новий PIN.
  Future<void> forgotPin() => _auth.logout();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

enum PinSetupStep { current, create, repeat }

/// Створення або зміна PIN-коду: (поточний PIN) → новий → повтор.
class PinSetupViewModel extends ChangeNotifier {
  PinSetupViewModel({required this._auth})
    : changing = _auth.hasPin,
      _step = _auth.hasPin ? PinSetupStep.current : PinSetupStep.create;

  final AuthRepository _auth;

  /// `true` — зміна наявного PIN з профілю; `false` — обов'язкове
  /// створення після входу (його не можна пропустити).
  final bool changing;

  PinSetupStep _step;
  PinSetupStep get step => _step;

  String? _first;

  String? _error;
  String? get error => _error;

  bool _busy = false;
  bool get busy => _busy;

  int resetToken = 0;
  int errorCount = 0;

  bool _disposed = false;

  /// Обробляє введені чотири цифри. Повертає `true`, коли PIN збережено.
  Future<bool> onCompleted(String pin) async {
    switch (_step) {
      case PinSetupStep.current:
        _busy = true;
        _notify();
        final PinUnlock result;
        try {
          result = await _auth.checkPin(pin);
        } on Exception {
          return _failed();
        } finally {
          _busy = false;
        }
        switch (result) {
          case PinUnlocked():
            _step = PinSetupStep.create;
            _error = null;
            resetToken++;
          case PinWrong(:final attemptsLeft):
            _error = S.pinWrong(attemptsLeft);
            errorCount++;
          // Сесію завершено; маршрутизатор відкриє екран входу.
          case PinExhausted():
            _error = null;
        }
        _notify();
        return false;
      case PinSetupStep.create:
        _first = pin;
        _step = PinSetupStep.repeat;
        _error = null;
        resetToken++;
        _notify();
        return false;
      case PinSetupStep.repeat:
        if (pin != _first) {
          _first = null;
          _step = PinSetupStep.create;
          _error = S.pinMismatch;
          errorCount++;
          _notify();
          return false;
        }
        _busy = true;
        _notify();
        try {
          await _auth.setPin(pin);
        } on Exception {
          return _failed();
        } finally {
          _busy = false;
        }
        return true;
    }
  }

  /// Разовий збій сховища ключів: клавіатура має лишитися робочою.
  bool _failed() {
    _busy = false;
    _error = S.requestFailed;
    errorCount++;
    _notify();
    return false;
  }

  /// Чи пропонувати біометрію: лише при першому створенні PIN
  /// і лише якщо пристрій її підтримує й вона налаштована.
  Future<bool> shouldOfferBiometrics() async =>
      !changing &&
      !_auth.biometricEnabled &&
      await _auth.isBiometricAvailable();

  Future<void> enableBiometrics() => _auth.setBiometricEnabled(true);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
