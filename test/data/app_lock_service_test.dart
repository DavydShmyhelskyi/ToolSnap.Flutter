import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';

void main() {
  const lock = AppLockService();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('створення й перевірка PIN', () async {
    expect(await lock.hasPin(), isFalse);

    await lock.setPin('2580');

    expect(await lock.hasPin(), isTrue);
    expect(await lock.verify('2580'), PinCheck.correct);
    expect(await lock.verify('0000'), PinCheck.wrong);
  });

  test('PIN лежить лише як сіль і хеш, щоразу з новою сіллю', () async {
    await lock.setPin('2580');
    // Копія: тестове сховище віддає той самий об'єкт, який потім змінює.
    final first = Map.of(await const FlutterSecureStorage().readAll());
    expect(first.values.any((v) => v.contains('2580')), isFalse);
    expect(first.keys, containsAll(['pin_hash', 'pin_salt']));

    await lock.setPin('2580');
    final second = await const FlutterSecureStorage().readAll();
    expect(second['pin_salt'], isNot(first['pin_salt']));
    expect(second['pin_hash'], isNot(first['pin_hash']));
  });

  test('лічильник спроб: 5 помилок блокують, навіть правильний PIN', () async {
    await lock.setPin('2580');

    for (var left = 4; left >= 1; left--) {
      expect(await lock.verify('0000'), PinCheck.wrong);
      expect(await lock.attemptsLeft(), left);
    }
    expect(await lock.verify('0000'), PinCheck.locked);
    expect(await lock.attemptsLeft(), 0);
    expect(await lock.verify('2580'), PinCheck.locked);
  });

  test(
    'лічильник переживає перезапуск: він у сховищі, а не в пам\'яті',
    () async {
      await lock.setPin('2580');
      await lock.verify('0000');
      await lock.verify('0000');

      // Новий екземпляр сервісу — як після перезапуску застосунку.
      expect(await const AppLockService().attemptsLeft(), 3);
    },
  );

  test('правильний PIN скидає лічильник', () async {
    await lock.setPin('2580');
    await lock.verify('0000');
    await lock.verify('2580');

    expect(await lock.attemptsLeft(), AppLockService.maxAttempts);
  });

  test('налаштування біометрії зберігається; clear прибирає все', () async {
    await lock.setPin('2580');
    await lock.setBiometricEnabled(true);
    await lock.verify('0000');
    expect(await lock.biometricEnabled(), isTrue);

    await lock.clear();

    expect(await lock.hasPin(), isFalse);
    expect(await lock.biometricEnabled(), isFalse);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
  });

  test('тайм-аут фону: блокуємо після двох хвилин', () {
    expect(AppLockService.lockAfter, const Duration(minutes: 2));
    expect(AppLockService.shouldLock(const Duration(seconds: 119)), isFalse);
    expect(AppLockService.shouldLock(const Duration(minutes: 2)), isTrue);
    expect(AppLockService.shouldLock(const Duration(hours: 1)), isTrue);
  });
}
