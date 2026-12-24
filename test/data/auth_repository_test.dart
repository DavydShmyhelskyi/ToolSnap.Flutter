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
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import '../fakes.dart';

void main() {
  const tokens = TokenStorage();
  const lock = AppLockService();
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
        lock: lock,
      );

  Future<http.Response> loginOk(http.Request request) async =>
      jsonResponse(authJson());

  /// Репозиторій після входу паролем і з PIN-кодом 1234,
  /// відновлений як після перезапуску застосунку.
  Future<AuthRepository> lockedSession({bool biometric = false}) async {
    final first = await build(loginOk);
    await first.login('olena@example.com', 'secret');
    await first.setPin('1234');
    if (biometric) await first.setBiometricEnabled(true);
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
          'login': 'olena@example.com',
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
      // PIN-коду ще немає — його вимагатиме маршрутизатор.
      expect(auth.hasPin, isFalse);
    },
  );

  test('невірний пароль дає зрозуміле повідомлення', () async {
    final auth = await build((request) async => http.Response('', 401));

    final result = await auth.login('olena@example.com', 'wrong');

    expect((result as Err<SessionUser>).message, S.loginWrongCredentials);
    expect(await tokens.readAccessToken(), isNull);
  });

  test('токени — лише в захищеному сховищі, не в SharedPreferences', () async {
    final auth = await build(loginOk);
    await auth.login('olena@example.com', 'secret');
    await auth.setPin('1234');

    final prefs = await SharedPreferences.getInstance();
    final inPrefs = [for (final key in prefs.getKeys()) '${prefs.get(key)}']
        .join('|');
    expect(inPrefs.contains('new-refresh'), isFalse);
    expect(inPrefs.contains('access'), isFalse);
    // Пароль не зберігається ніде, PIN — не у відкритому вигляді.
    final secure = (await const FlutterSecureStorage().readAll()).values.join();
    expect('$inPrefs$secure'.contains('secret'), isFalse);
    expect(secure.contains('1234'), isFalse);
  });

  test('з PIN сесія відновлюється закритою й відкривається кодом', () async {
    final auth = await lockedSession();
    expect(auth.status, AuthStatus.locked);

    expect(await auth.unlockWithPin('0000'), isA<PinWrong>());
    expect(auth.status, AuthStatus.locked);

    expect(await auth.unlockWithPin('1234'), isA<PinUnlocked>());
    expect(auth.status, AuthStatus.signedIn);
  });

  test('5 помилок поспіль — повний вихід: токени, PIN і біометрія', () async {
    biometrics.available = true;
    final auth = await lockedSession(biometric: true);

    for (var i = 0; i < AppLockService.maxAttempts - 1; i++) {
      expect(await auth.unlockWithPin('0000'), isA<PinWrong>());
    }
    expect(await auth.unlockWithPin('0000'), isA<PinExhausted>());

    expect(auth.status, AuthStatus.signedOut);
    expect(auth.user, isNull);
    expect(await tokens.readRefreshToken(), isNull);
    expect(await lock.hasPin(), isFalse);
    expect(await lock.biometricEnabled(), isFalse);
  });

  test('біометрія: лише разом з PIN; невдача лишає PIN запасним', () async {
    biometrics.available = true;
    final plain = await build(loginOk);
    await plain.login('olena@example.com', 'secret');
    // Без PIN біометрію ввімкнути не можна.
    expect(await plain.setBiometricEnabled(true), isFalse);

    final auth = await lockedSession(biometric: true);
    expect(auth.biometricEnabled, isTrue);

    biometrics.succeeds = false;
    expect(await auth.unlockWithBiometrics(), isFalse);
    expect(auth.status, AuthStatus.locked);
    expect(await auth.unlockWithPin('1234'), isA<PinUnlocked>());

    auth.lock();
    biometrics.succeeds = true;
    expect(await auth.unlockWithBiometrics(), isTrue);
    expect(auth.status, AuthStatus.signedIn);
  });

  test('біометрія скидає лік давніх помилок у PIN', () async {
    biometrics.available = true;
    final auth = await lockedSession(biometric: true);
    for (var i = 0; i < 4; i++) {
      await auth.unlockWithPin('0000');
    }
    expect(await auth.unlockWithBiometrics(), isTrue);

    auth.lock();
    // Ще одна описка — не п'ята поспіль: сесія лишається.
    await auth.unlockWithPin('0000');
    expect(auth.status, AuthStatus.locked);
    expect(await auth.unlockWithPin('1234'), isA<PinUnlocked>());
  });

  test('блокування після фону діє лише коли є PIN', () async {
    final auth = await build(loginOk);
    await auth.login('olena@example.com', 'secret');
    auth.enterApp();

    auth.lock();
    expect(auth.status, AuthStatus.signedIn);

    await auth.setPin('1234');
    auth.lock();
    expect(auth.status, AuthStatus.locked);
  });

  test('новий вхід паролем скидає PIN попереднього користувача', () async {
    final auth = await lockedSession();
    expect(auth.hasPin, isTrue);

    await auth.login('olena@example.com', 'secret');

    expect(auth.hasPin, isFalse);
  });

  test(
    'звичайний «Вийти» відкликає токен і прибирає PIN та біометрію',
    () async {
      biometrics.available = true;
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
      await auth.setBiometricEnabled(true);
      auth.enterApp();

      await auth.logout();

      expect(revoked, isTrue);
      expect(auth.status, AuthStatus.signedOut);
      expect(await tokens.readRefreshToken(), isNull);
      expect(await lock.hasPin(), isFalse);
      expect(await lock.biometricEnabled(), isFalse);
    },
  );

  test('сесія недійсна на сервері — повний вихід незалежно від PIN', () async {
    final auth = await build((request) async {
      // Сервер відхиляє і запит, і оновлення токенів.
      if (request.url.path == '/auth/login') return loginOk(request);
      return http.Response('', 401);
    });
    await auth.login('olena@example.com', 'secret');
    await auth.setPin('1234');
    auth.enterApp();

    final api = ApiClient(
      baseUrl: 'http://api.test',
      tokens: tokens,
      httpClient: MockClient((request) async => http.Response('', 401)),
    )..onSessionExpired = auth.logout;
    await expectLater(api.get('tools'), throwsA(isA<ApiException>()));
    await pumpEventQueue();

    expect(auth.status, AuthStatus.signedOut);
    expect(await lock.hasPin(), isFalse);
  });
}
