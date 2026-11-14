/// Тіло `POST auth/login`.
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, Object?> toJson() => {'email': email, 'password': password};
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
  });

  factory SessionUser.fromJson(Map<String, Object?> json) => SessionUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    isActive: json['isActive'] as bool,
    emailConfirmed: json['emailConfirmed'] as bool,
    companyId: json['companyId'] as String,
  );

  final String id;
  final String fullName;
  final String email;

  /// Назва ролі з сервера: `owner`, `admin` або `worker`.
  final String role;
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
