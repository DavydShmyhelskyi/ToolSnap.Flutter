/// Тіло `POST auth/login`.
class LoginRequest {
  const LoginRequest({required this.login, required this.password});

  /// Пошта, телефон або ім'я користувача.
  final String login;
  final String password;

  Map<String, Object?> toJson() => {'login': login, 'password': password};
}

/// Тіло `POST auth/register`: самостійна реєстрація власника компанії.
class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.password,
    this.companyName,
  });

  final String fullName;
  final String email;
  final String password;
  final String? companyName;

  Map<String, Object?> toJson() => {
    'fullName': fullName,
    'email': email,
    'password': password,
    'companyName': companyName,
  };
}

/// Тіло `POST auth/refresh` та `POST auth/revoke`.
class RefreshTokenRequest {
  const RefreshTokenRequest(this.refreshToken);

  final String refreshToken;

  Map<String, Object?> toJson() => {'refreshToken': refreshToken};
}

/// Поточний користувач — частина `AuthenticationResponseDto` без токенів.
/// Саме її кешуємо на пристрої між запусками.
class SessionUser {
  const SessionUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    required this.emailConfirmed,
    required this.companyId,
    this.username,
    this.phone,
    this.mustChangePassword = false,
  });

  factory SessionUser.fromJson(Map<String, Object?> json) => SessionUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String?,
    role: json['role'] as String,
    isActive: json['isActive'] as bool,
    emailConfirmed: json['emailConfirmed'] as bool,
    companyId: json['companyId'] as String,
    username: json['username'] as String?,
    phone: json['phone'] as String?,
    mustChangePassword: json['mustChangePassword'] as bool? ?? false,
  );

  final String id;
  final String fullName;
  final String? email;
  final String? username;
  final String? phone;

  /// Пароль тимчасовий: доки його не змінено, застосунок далі не пускає.
  final bool mustChangePassword;

  /// Чим користувач входить — для підпису в профілі.
  String get loginName => email ?? username ?? phone ?? '';

  SessionUser withPasswordChanged() => SessionUser(
    id: id,
    fullName: fullName,
    email: email,
    role: role,
    isActive: isActive,
    emailConfirmed: emailConfirmed,
    companyId: companyId,
    username: username,
    phone: phone,
  );

  /// Назва ролі з сервера: `owner`, `admin` або `worker`.
  final String role;

  /// Розробник застосунку: даних компаній не бачить, але має режим презентації.
  bool get isDeveloper => role == 'appdeveloper';

  /// Власник компанії або адміністратор.
  bool get isManager => role == 'owner' || role == 'admin';
  final bool isActive;
  final bool emailConfirmed;
  final String companyId;

  Map<String, Object?> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'role': role,
    'isActive': isActive,
    'emailConfirmed': emailConfirmed,
    'companyId': companyId,
    'username': username,
    'phone': phone,
    'mustChangePassword': mustChangePassword,
  };
}

/// Відповідь `auth/login` та `auth/refresh` (`AuthenticationResponseDto`).
class AuthResponse {
  const AuthResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, Object?> json) => AuthResponse(
    user: SessionUser.fromJson(json),
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );

  final SessionUser user;
  final String accessToken;
  final String refreshToken;

  Map<String, Object?> toJson() => {
    ...user.toJson(),
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}
