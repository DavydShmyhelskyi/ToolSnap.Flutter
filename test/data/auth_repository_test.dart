import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/auth_models.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/pin_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import '../fakes.dart';

void main() {
  const tokens = TokenStorage();
  late FakeBiometricService biometrics;

  Future<AuthRepository> build(MockClientHandler handler) async =>
      AuthRepository(
        api: ApiClient(
          baseUrl: 'http://api.test',
          tokens: tokens,
          httpClient: MockClient(handler),
        ),
        tokens: tokens,
        prefs: await SharedPreferences.getInstance(),
        biometrics: biometrics,
        pin: const PinService(),
      );

  Future<http.Response> loginOk(http.Request request) async =>
      jsonResponse(authJson());

  /// Репозиторій після входу паролем і з PIN-кодом 1234,
  /// відновлений як після перезапуску застосунку.
  Future<AuthRepository> lockedSession() async {
    final first = await build(loginOk);
    await first.login('olena@example.com', 'secret');
    await first.setPin('1234');
    final second = await build(loginOk);
    await second.restore();
    return second;
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    biometrics = FakeBiometricService();
  });

  test(
    'вхід зберігає токени й користувача, але не пускає до enterApp',
    () async {
      final auth = await build((request) async {
        expect(request.url.path, '/auth/login');
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(jsonDecode(request.body), {
          'email': 'olena@example.com',
          'password': 'secret',
        });
        return loginOk(request);
      });

      final result = await auth.login('olena@example.com', 'secret');

      expect(result, isA<Ok<SessionUser>>());
      expect(auth.user?.role, 'worker');
      expect(await tokens.readRefreshToken(), 'new-refresh');
      expect(auth.status, AuthStatus.signedOut);

      auth.enterApp();
      expect(auth.status, AuthStatus.signedIn);
    },
  );

  test('невірний пароль дає зрозуміле повідомлення', () async {
    final auth = await build((request) async => http.Response('', 401));

    final result = await auth.login('olena@example.com', 'wrong');

    expect((result as Err<SessionUser>).message, S.loginWrongCredentials);
    expect(await tokens.readAccessToken(), isNull);
  });

  test('без PIN сесія відновлюється відкритою', () async {
    final first = await build(loginOk);
    await first.login('olena@example.com', 'secret');

    final second = await build(loginOk);
    await second.restore();

    expect(second.status, AuthStatus.signedIn);
    expect(second.user?.fullName, 'Олена Коваль');
  });

  test('з PIN сесія відновлюється закритою й відкривається кодом', () async {
    final auth = await lockedSession();
    expect(auth.status, AuthStatus.locked);

    expect(await auth.unlockWithPin('0000'), isA<PinWrong>());
    expect(auth.status, AuthStatus.locked);

    expect(await auth.unlockWithPin('1234'), isA<PinUnlocked>());
    expect(auth.status, AuthStatus.signedIn);
  });

  test(
    'PIN не зберігається відкрито; пароль не зберігається взагалі',
    () async {
      final auth = await build(loginOk);
      await auth.login('olena@example.com', 'secret');
      await auth.setPin('1234');

      final stored = await const FlutterSecureStorage().readAll();
      final prefs = await SharedPreferences.getInstance();
      final everything = [
        ...stored.values,
        for (final key in prefs.getKeys()) '${prefs.get(key)}',
      ].join('|');

      expect(everything.contains('1234'), isFalse);
      expect(everything.contains('secret'), isFalse);
    },
  );

  test(
    'п\'ять помилок поспіль завершують сесію; лік переживає перезапуск',
    () async {
      var auth = await lockedSession();
      final left = <int>[];
      for (var i = 0; i < 2; i++) {
        left.add((await auth.unlockWithPin('0000') as PinWrong).attemptsLeft);
      }
      // Перезапуск застосунку лік помилок не скидає.
      auth = await build(loginOk);
      await auth.restore();
      for (var i = 0; i < 2; i++) {
        left.add((await auth.unlockWithPin('0000') as PinWrong).attemptsLeft);
      }
      expect(left, [4, 3, 2, 1]);

      expect(await auth.unlockWithPin('0000'), isA<PinExhausted>());
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.hasPin, isFalse);
      expect(await tokens.readRefreshToken(), isNull);
    },
  );

  test('правильний PIN скидає лік помилок', () async {
    final auth = await lockedSession();
    await auth.unlockWithPin('0000');
    await auth.unlockWithPin('1234');
    auth.lock();

    final wrong = await auth.unlockWithPin('0000') as PinWrong;
    expect(wrong.attemptsLeft, PinService.maxAttempts - 1);
  });

  test('біометрія: лише разом з PIN; невдача лишає PIN запасним', () async {
    biometrics.available = true;
    final plain = await build(loginOk);
    await plain.login('olena@example.com', 'secret');
    // Без PIN біометрію ввімкнути не можна.
    expect(await plain.setBiometricEnabled(true), isFalse);

    await plain.setPin('1234');
    expect(await plain.setBiometricEnabled(true), isTrue);

    final auth = await build(loginOk);
    await auth.restore();
    biometrics.succeeds = false;
    expect(await auth.unlockWithBiometrics(), isFalse);
    expect(auth.status, AuthStatus.locked);
    expect(await auth.unlockWithPin('1234'), isA<PinUnlocked>());

    auth.lock();
    biometrics.succeeds = true;
    expect(await auth.unlockWithBiometrics(), isTrue);
    expect(auth.status, AuthStatus.signedIn);
  });

  test('блокування у фоні діє лише з PIN', () async {
    final auth = await build(loginOk);
    await auth.login('olena@example.com', 'secret');
    auth.enterApp();

    auth.lock();
    expect(auth.status, AuthStatus.signedIn);

    await auth.setPin('1234');
    auth.lock();
    expect(auth.status, AuthStatus.locked);
  });

  test('вимкнення швидкого входу прибирає і PIN, і біометрію', () async {
    biometrics.available = true;
    final auth = await build(loginOk);
    await auth.login('olena@example.com', 'secret');
    await auth.setPin('1234');
    await auth.setBiometricEnabled(true);

    await auth.removePin();

    expect(auth.hasPin, isFalse);
    expect(auth.biometricEnabled, isFalse);
  });

  test('новий вхід паролем скидає PIN попереднього користувача', () async {
    final auth = await lockedSession();
    expect(auth.hasPin, isTrue);

    await auth.login('olena@example.com', 'secret');

    expect(auth.hasPin, isFalse);
  });

  test('вихід відкликає токен і чистить сесію разом з PIN', () async {
    var revoked = false;
    final auth = await build((request) async {
      if (request.url.path == '/auth/revoke') {
        revoked = true;
        return http.Response('', 200);
      }
      return loginOk(request);
    });
    await auth.login('olena@example.com', 'secret');
    await auth.setPin('1234');
    auth.enterApp();

    await auth.logout();

    expect(revoked, isTrue);
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.user, isNull);
    expect(await tokens.readRefreshToken(), isNull);
    expect(await const PinService().hasPin(), isFalse);
  });
}
