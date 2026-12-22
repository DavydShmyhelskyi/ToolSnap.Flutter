import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/auth_models.dart';
import 'token_storage.dart';

/// Сервер відповів кодом поза діапазоном 2xx.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'ApiException($statusCode): $body';
}

/// HTTP-клієнт API ToolSnap.
///
/// Додає `Authorization: Bearer` і при відповіді 401 один раз оновлює
/// токени через `auth/refresh` та повторює запит.
class ApiClient {
  ApiClient({
    required this._baseUrl,
    required this._tokens,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  static const _timeout = Duration(seconds: 30);
  static const _longTimeout = Duration(minutes: 2);

  /// Тайм-аут для розпізнавання: сервер звертається до Gemini.
  static const longTimeout = _longTimeout;

  final String _baseUrl;
  final TokenStorage _tokens;
  final http.Client _http;

  /// Викликається, коли оновити токени не вдалося і потрібен повторний вхід.
  void Function()? onSessionExpired;

  /// Пристрій або самого працівника вимкнено в панелі.
  Future<void> Function(String refreshToken)? onSessionRevoked;

  /// Сервер продовжив сесію.
  void Function()? onRefreshed;

  /// Сервер відповів «потрібна оплата»: стан підписки на телефоні застарів.
  void Function()? onPaymentRequired;

  /// Людина з презентації, від імені якої йдуть запити; `null` — звичайний режим.
  String? showcaseUser;

  /// Сервер каже, що презентацію скинули чи вимкнули деінде.
  void Function()? onShowcaseEnded;

  // Спільне оновлення токенів: паралельні 401 чекають один і той самий запит,
  // бо refresh-токен на сервері одноразовий.
  Future<bool>? _refreshing;

  Future<Object?> get(String path) => _send(() => _json('GET', path, null));

  /// [authorized] = false — для `auth/login`, де токена ще немає.
  /// [timeout] збільшуємо для довгих операцій (розпізнавання фото).
  /// [asSelf] — від власника сесії навіть у режимі презентації.
  Future<Object?> post(
    String path, {
    Object? body,
    bool authorized = true,
    bool asSelf = false,
    Duration timeout = _timeout,
  }) => _send(
    () => _json('POST', path, body),
    authorized: authorized,
    asSelf: asSelf,
    timeout: timeout,
  );

  Future<Object?> put(String path, {Object? body}) =>
      _send(() => _json('PUT', path, body));

  /// Відкритий ресурс із версією (словник перекладів): `null` — не змінився (304).
  Future<String?> getIfChanged(String path, String? version) async {
    final response = await _http
        .get(
          _uri(path),
          headers: {if (version != null) 'If-None-Match': '"$version"'},
        )
        .timeout(_timeout);
    if (response.statusCode == 304) return null;
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, response.body);
    }
    return utf8.decode(response.bodyBytes);
  }

  Future<Object?> delete(String path) =>
      _send(() => _json('DELETE', path, null));

  Future<Object?> patch(String path, {Object? body}) =>
      _send(() => _json('PATCH', path, body));

  /// Надсилає файл разом із текстовими полями (`multipart/form-data`).
  Future<Object?> postFile(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required String fileName,
    required List<int> bytes,
    required MediaType contentType,
  }) => _send(
    () => http.MultipartRequest('POST', _uri(path))
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes(
          fileField,
          bytes,
          filename: fileName,
          contentType: contentType,
        ),
      ),
    timeout: _longTimeout,
  );

  Uri _uri(String path) => Uri.parse('$_baseUrl/$path');

  http.Request _json(String method, String path, Object? body) {
    final request = http.Request(method, _uri(path));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return request;
  }

  /// Завантажує файл як байти (фото транспорту сервер віддає не JSON-ом).
  Future<Uint8List> getBytes(String path) async =>
      (await _fetch(() => _json('GET', path, null))).bodyBytes;

  /// Повертає розібраний JSON відповіді або `null`, якщо тіло порожнє.
  Future<Object?> _send(
    http.BaseRequest Function() build, {
    bool authorized = true,
    bool asSelf = false,
    Duration timeout = _timeout,
  }) async {
    final response = await _fetch(
      build,
      authorized: authorized,
      asSelf: asSelf,
      timeout: timeout,
    );
    if (response.bodyBytes.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  /// Виконує запит з токеном і одним повтором після оновлення токенів.
  ///
  /// [build] створює запит заново для кожної спроби: надісланий запит
  /// повторно використати не можна.
  Future<http.Response> _fetch(
    http.BaseRequest Function() build, {
    bool authorized = true,
    bool asSelf = false,
    Duration timeout = _timeout,
  }) async {
    // Запам'ятовуємо до першого очікування: запит, зібраний у звичайному режимі, не може
    // піти в презентацію, і навпаки.
    final showcase = authorized && !asSelf ? showcaseUser : null;
    final token = authorized ? await _tokens.readAccessToken() : null;
    var response = await _request(build(), token, timeout, showcase);

    if (response.statusCode == 401 && authorized && await _refreshTokens()) {
      final newToken = await _tokens.readAccessToken();
      response = await _request(build(), newToken, timeout, showcase);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 402) onPaymentRequired?.call();
      if (showcase != null &&
          response.statusCode == 409 &&
          response.body.contains('"showcase_ended"')) {
        onShowcaseEnded?.call();
      }
      throw ApiException(response.statusCode, response.body);
    }
    return response;
  }

  Future<http.Response> _request(
    http.BaseRequest request,
    String? token,
    Duration timeout, [
    String? showcase,
  ]) async {
    request.headers['Accept'] = 'application/json';
    if (showcase != null) request.headers['X-Showcase-User'] = showcase;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    final streamed = await _http.send(request).timeout(timeout);
    return http.Response.fromStream(streamed);
  }

  Future<bool> _refreshTokens() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken != null) {
      final response = await _request(
        _json(
          'POST',
          'auth/refresh',
          RefreshTokenRequest(refreshToken).toJson(),
        ),
        null,
        _timeout,
      );
      if (response.statusCode == 200) {
        final json =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, Object?>;
        final auth = AuthResponse.fromJson(json);
        await _tokens.save(
          accessToken: auth.accessToken,
          refreshToken: auth.refreshToken,
        );
        onRefreshed?.call();
        return true;
      }
      if (response.statusCode == 403 && onSessionRevoked != null) {
        await _tokens.clear();
        await onSessionRevoked!(refreshToken);
        onSessionExpired?.call();
        return false;
      }
      // Тимчасовий збій сервера сесію не завершує.
      if (response.statusCode != 401 && response.statusCode != 403) {
        return false;
      }
    }
    // Refresh-токена немає або сервер його відхилив — сесію завершено.
    await _tokens.clear();
    onSessionExpired?.call();
    return false;
  }

  /// Продовжує сесію, не чекаючи, доки закінчиться токен доступу.
  Future<bool> extendSession() => _refreshTokens();
}
