import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';

/// Запит на вхід у панель, знайдений за кодом.
class AdminLoginRequest {
  const AdminLoginRequest({
    required this.id,
    required this.browser,
    required this.requestedAt,
  });

  factory AdminLoginRequest.fromJson(Map<String, Object?> json) =>
      AdminLoginRequest(
        id: json['requestId'] as String,
        browser: json['browser'] as String,
        requestedAt: parseUtc(json['requestedAt'] as String),
      );

  final String id;

  /// «Chrome · Windows».
  final String browser;
  final DateTime requestedAt;
}

/// Вхід у панель із підтвердженням у телефоні. Потребує мережі.
class AdminLoginRepository {
  AdminLoginRepository({required this._api});

  final ApiClient _api;

  Future<Result<AdminLoginRequest>> find(String code) => _call(
    () async => AdminLoginRequest.fromJson(
      await _api.post('auth/admin-login/lookup', body: {'code': code})
          as Map<String, Object?>,
    ),
  );

  Future<Result<void>> review(String requestId, {required bool approve}) =>
      _call(
        () => _api.post(
          'auth/admin-login/$requestId/${approve ? 'approve' : 'deny'}',
        ),
      );

  Future<Result<T>> _call<T>(Future<T> Function() request) async {
    try {
      return Ok(await request());
    } on ApiException catch (e) {
      return Err(switch (e.statusCode) {
        404 => S.adminLoginNotFound,
        402 => S.adminLoginPayFirst,
        403 => S.adminLoginForbidden,
        429 => S.adminLoginTooMany,
        _ => S.requestFailed,
      });
    } on Exception {
      return const Err(S.noConnection);
    }
  }
}
