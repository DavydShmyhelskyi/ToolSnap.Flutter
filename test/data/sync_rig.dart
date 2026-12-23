import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/data/repositories/subscription_repository.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/app_lock_service.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/data/sync/sync_service.dart';

import '../fakes.dart';

/// Черга й синхронізація без екранів, поверх заданого HTTP-клієнта.
typedef SyncRig = ({
  ApiClient api,
  AuthRepository auth,
  LocalStore store,
  SyncService sync,
  LocalDatabase db,
  SharedPreferences prefs,
});

/// [raw] — база, якій тест задає власні обмеження (наприклад, «немає місця»).
Future<SyncRig> syncRig(http.Client client, {Database? raw}) async {
  FlutterSecureStorage.setMockInitialValues({
    'access_token': 'access',
    'refresh_token': 'refresh',
  });
  SharedPreferences.setMockInitialValues({
    'current_user': jsonEncode(authJson()),
  });
  final prefs = await SharedPreferences.getInstance();
  const tokens = TokenStorage();
  final api = ApiClient(
    baseUrl: 'http://api.test',
    tokens: tokens,
    httpClient: client,
  );
  final auth = AuthRepository(
    api: api,
    tokens: tokens,
    prefs: prefs,
    biometrics: FakeBiometricService(),
    lock: const AppLockService(),
  );
  await auth.restore();
  final db = LocalDatabase.inMemory(raw);
  final store = LocalStore(real: db, auth: auth);
  final sync = SyncService(
    api: api,
    auth: auth,
    store: store,
    subscription: SubscriptionRepository(api: api, prefs: prefs),
  );
  api.onSessionRevoked = sync.surrender;
  return (api: api, auth: auth, store: store, sync: sync, db: db, prefs: prefs);
}

/// Дії з тіла `POST sync`.
List<Map<String, Object?>> sentActions(http.Request request) =>
    ((jsonDecode(request.body) as Map<String, Object?>)['actions']!
            as List<Object?>)
        .cast<Map<String, Object?>>();

/// Відповідь сервера: дії типів [postpone] він просить повторити пізніше, решту прийняв.
http.Response accepted(
  http.Request request, {
  Set<String> postpone = const {},
}) => jsonResponse({
  'cursor': 1,
  'full': true,
  'results': [
    for (final a in sentActions(request))
      {
        'id': a['id'],
        'status': postpone.contains(a['type']) ? 'retry' : 'applied',
      },
  ],
  'changed': const <String, Object?>{},
  'deleted': const <String, Object?>{},
});
