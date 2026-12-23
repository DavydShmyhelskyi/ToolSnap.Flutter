import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/ui/lock/lock_view_model.dart';

import '../fakes.dart';

class _Flaky extends AppLockService {
  bool fail = false;
  @override
  Future<PinCheck> verify(String pin) => fail
      ? Future.error(PlatformException(code: 'Keystore'))
      : super.verify(pin);
}

void main() {
  test('разовий збій сховища ключів не вимикає клавіатуру PIN', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    final lock = _Flaky();
    final auth = AuthRepository(
      api: ApiClient(baseUrl: 'http://api.test', tokens: const TokenStorage()),
      tokens: const TokenStorage(),
      prefs: await SharedPreferences.getInstance(),
      biometrics: FakeBiometricService(),
      lock: lock,
    );
    await auth.restore();
    await auth.setPin('1234');
    auth.lock();
    final vm = LockViewModel(auth: auth);
    lock.fail = true;
    await vm.submit('1234');
    expect(vm.checking, isFalse);
  });
}
