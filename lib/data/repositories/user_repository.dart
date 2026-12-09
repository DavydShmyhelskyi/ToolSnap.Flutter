import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/transfer_models.dart';
import '../services/api_client.dart';
import '../sync/local_store.dart';
import '../sync/sections.dart';
import 'guard.dart';

/// Користувачі компанії (з локальної бази) та дії з власним обліковим
/// записом — вони потребують мережі.
class UserRepository {
  UserRepository({required this._api, required this._store});

  final ApiClient _api;
  final LocalStore _store;

  Future<Result<List<AppUser>>> all() => _store.read(
    () => parseList(_store.section(Sections.users), AppUser.fromJson),
  );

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
