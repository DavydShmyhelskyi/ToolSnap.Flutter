import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/transfer_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Користувачі компанії та дії з власним обліковим записом.
class UserRepository {
  UserRepository({required this._api});

  final ApiClient _api;

  Future<Result<List<AppUser>>> all() =>
      guard(() async => parseList(await _api.get('users'), AppUser.fromJson));

  /// Реєструє токен пристрою для push; `null` — відписати пристрій.
  Future<Result<void>> setFcmToken(String userId, String? token) => guard(
    () => _api.patch('users/$userId/fcm-token', body: {'fcmToken': token}),
  );

  Future<Result<void>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) => guard(
    () => _api.patch(
      'users/$userId/change-password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    ),
    onApiError: S.passwordChangeFailed,
  );
}
