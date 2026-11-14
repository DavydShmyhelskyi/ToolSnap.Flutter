import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toolsnap_mobile/data/services/api_client.dart';
import 'package:toolsnap_mobile/data/services/token_storage.dart';

import '../fakes.dart';

void main() {
  const tokens = TokenStorage();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'old-access',
      'refresh_token': 'old-refresh',
    });
  });

  ApiClient clientWith(MockClientHandler handler) => ApiClient(
    baseUrl: 'http://api.test',
    tokens: tokens,
    httpClient: MockClient(handler),
  );

  test('додає Bearer-токен до запиту', () async {
    final api = clientWith((request) async {
      expect(request.url.toString(), 'http://api.test/tool-types');
      expect(request.headers['Authorization'], 'Bearer old-access');
      return http.Response('[]', 200);
    });

    expect(await api.get('tool-types'), isEmpty);
  });

  test('на 401 оновлює токени й повторює запит', () async {
    final api = clientWith((request) async {
      if (request.url.path == '/auth/refresh') {
        expect(jsonDecode(request.body), {'refreshToken': 'old-refresh'});
        return jsonResponse(authJson(access: 'new-access'));
      }
      final fresh = request.headers['Authorization'] == 'Bearer new-access';
      return http.Response(fresh ? '{"ok":true}' : '', fresh ? 200 : 401);
    });

    expect(await api.get('tools'), {'ok': true});
    expect(await tokens.readAccessToken(), 'new-access');
    expect(await tokens.readRefreshToken(), 'new-refresh');
  });

  test('паралельні 401 викликають лише одне оновлення', () async {
    var refreshCalls = 0;
    final api = clientWith((request) async {
      if (request.url.path == '/auth/refresh') {
        refreshCalls++;
        return jsonResponse(authJson(access: 'new-access'));
      }
      final fresh = request.headers['Authorization'] == 'Bearer new-access';
      return http.Response(fresh ? '[]' : '', fresh ? 200 : 401);
    });

    await Future.wait([api.get('a'), api.get('b'), api.get('c')]);

    expect(refreshCalls, 1);
  });

  test('якщо оновлення відхилено — чистить токени й повідомляє', () async {
    var expired = false;
    final api = clientWith((request) async => http.Response('', 401))
      ..onSessionExpired = () => expired = true;

    await expectLater(
      api.get('tools'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'код', 401)),
    );
    expect(expired, isTrue);
    expect(await tokens.readRefreshToken(), isNull);
  });
}
