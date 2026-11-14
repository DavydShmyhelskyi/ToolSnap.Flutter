import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';
import '../../utils/result.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._auth});

  final AuthRepository _auth;

  bool _busy = false;
  bool get busy => _busy;

  String? _error;
  String? get error => _error;

  String? get userName => _auth.user?.fullName;

  /// Вхід паролем. Повертає `true`, якщо пошта й пароль правильні;
  /// далі екран пропонує швидкий вхід і викликає [enterApp].
  Future<bool> login(String email, String password) async {
    _busy = true;
    _error = null;
    notifyListeners();

    final result = await _auth.login(email, password);

    _busy = false;
    if (result case Err(:final message)) _error = message;
    notifyListeners();
    return result is Ok;
  }

  /// Пускає користувача в застосунок.
  void enterApp() => _auth.enterApp();
}
