import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../utils/off_thread.dart';
import 'secure_storage.dart';

/// Результат перевірки PIN-коду.
enum PinCheck { correct, wrong, locked }

/// Локальне блокування застосунку: PIN-код, лік невдалих спроб,
/// налаштування біометрії та правило блокування після фону.
///
/// Усе зберігається лише на пристрої, у захищеному сховищі; на сервер
/// PIN не передається. Сам PIN не зберігається: лежать тільки випадкова
/// сіль і результат PBKDF2-HMAC-SHA256.
class AppLockService {
  const AppLockService([this._storage = secureStorage]);

  /// Довжина PIN-коду в цифрах.
  static const pinLength = 4;

  /// Після стількох помилок поспіль PIN більше не приймається.
  static const maxAttempts = 5;

  /// Довша пауза у фоні знову блокує застосунок.
  static const lockAfter = Duration(minutes: 2);

  static const _hashKey = 'pin_hash';
  static const _saltKey = 'pin_salt';
  static const _failedKey = 'pin_failed_attempts';
  static const _biometricKey = 'biometric_enabled';
  static const _iterations = 20000;

  final FlutterSecureStorage _storage;

  /// Чи треба блокувати застосунок після [inBackground] у фоні.
  /// Від'ємний час означає, що годинник перевели назад: теж блокуємо.
  static bool shouldLock(Duration inBackground) =>
      inBackground >= lockAfter || inBackground.isNegative;

  /// 20 000 ітерацій помітно зупиняли б екран.
  static Future<String> _hash(String pin, List<int> salt) =>
      offThread(_deriveOf, (pin, salt));

  static String _deriveOf((String, List<int>) input) =>
      _derive(input.$1, input.$2);

  /// Перевірки йдуть по одній: паралельні читали б той самий лік спроб.
  static Future<void>? _checking;

  Future<bool> hasPin() async => await _storage.read(key: _hashKey) != null;

  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList([
      for (var i = 0; i < 16; i++) random.nextInt(256),
    ]);
    await _storage.write(key: _saltKey, value: base64Encode(salt));
    await _storage.write(key: _hashKey, value: await _hash(pin, salt));
    await _storage.delete(key: _failedKey);
  }

  /// Скільки спроб лишилось до блокування.
  Future<int> attemptsLeft() async => maxAttempts - await _failed();

  /// Перевіряє [pin] і веде лік помилок. Лік зберігається у сховищі,
  /// тож перезапуск застосунку його не скидає.
  Future<PinCheck> verify(String pin) async {
    while (_checking != null) {
      await _checking;
    }
    final done = Completer<void>();
    _checking = done.future;
    try {
      return await _verify(pin);
    } finally {
      _checking = null;
      done.complete();
    }
  }

  Future<PinCheck> _verify(String pin) async {
    final hash = await _storage.read(key: _hashKey);
    final salt = await _storage.read(key: _saltKey);
    if (hash == null || salt == null) return PinCheck.locked;
    final failed = await _failed() + 1;
    if (failed > maxAttempts) return PinCheck.locked;

    // Спробу записуємо до перевірки: закритий посередині застосунок її не поверне.
    await _storage.write(key: _failedKey, value: '$failed');
    if (await _hash(pin, base64Decode(salt)) == hash) {
      await _storage.delete(key: _failedKey);
      return PinCheck.correct;
    }
    return failed >= maxAttempts ? PinCheck.locked : PinCheck.wrong;
  }

  /// Людину впізнали інакше (біометрією): давні помилки в PIN більше нічого не значать.
  Future<void> forgetFailures() => _storage.delete(key: _failedKey);

  Future<bool> biometricEnabled() async =>
      await _storage.read(key: _biometricKey) == 'true';

  Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: _biometricKey, value: '$enabled');

  /// Прибирає PIN, лік спроб і налаштування біометрії (повний вихід).
  Future<void> clear() async {
    await _storage.delete(key: _hashKey);
    await _storage.delete(key: _saltKey);
    await _storage.delete(key: _failedKey);
    await _storage.delete(key: _biometricKey);
  }

  Future<int> _failed() async =>
      int.tryParse(await _storage.read(key: _failedKey) ?? '') ?? 0;

  /// PBKDF2-HMAC-SHA256, один блок (32 байти). Багато ітерацій сповільнюють
  /// перебір чотиризначного коду, якщо сховище все ж потрапить не в ті руки.
  static String _derive(String pin, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < _iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return base64Encode(result);
  }
}
