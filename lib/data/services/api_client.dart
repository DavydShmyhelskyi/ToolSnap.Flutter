import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../utils/off_thread.dart';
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

  /// Сервер продовжив сесію; у відповіді — теперішній профіль, зокрема роль.
  void Function(SessionUser user)? onRefreshed;

  /// Сервер відповів «потрібна оплата»: стан підписки на телефоні застарів.
  void Function()? onPaymentRequired;

  /// Людина з презентації, від імені якої йдуть запити; `null` — звичайний режим.
  String? showcaseUser;

  /// Сервер каже, що презентацію скинули чи вимкнули деінде.
  void Function()? onShowcaseEnded;

  /// Номер сесії: зростає з кожним входом і виходом. Запит, що чекав відповіді, не можна
  /// повторити з токеном людини, яка увійшла тим часом.
  int _session = 0;

  int get session => _session;

  void sessionChanged() {
    _session++;
    // Оновлення токенів попередньої людини нової сесії не стосується.
    _refreshing = null;
  }

  // Спільне оновлення токенів: паралельні 401 чекають один і той самий запит,
  // бо refresh-токен на сервері одноразовий.
  Future<bool>? _refreshing;

  Future<Object?> get(String path) =>
      _send((abort) => _json(abort, 'GET', path, null));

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
    (abort) => _json(abort, 'POST', path, body),
    authorized: authorized,
    asSelf: asSelf,
    timeout: timeout,
  );

  Future<Object?> put(String path, {Object? body}) =>
      _send((abort) => _json(abort, 'PUT', path, body));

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
      _send((abort) => _json(abort, 'DELETE', path, null));

  Future<Object?> patch(String path, {Object? body}) =>
      _send((abort) => _json(abort, 'PATCH', path, body));

  /// Надсилає файл разом із текстовими полями (`multipart/form-data`).
  Future<Object?> postFile(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required String fileName,
    required List<int> bytes,
    required MediaType contentType,
  }) => _send(
    (abort) =>
        http.AbortableMultipartRequest('POST', _uri(path), abortTrigger: abort)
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

  http.Request _json(
    Future<void> abort,
    String method,
    String path,
    Object? body,
  ) {
    final request = http.AbortableRequest(
      method,
      _uri(path),
      abortTrigger: abort,
    );
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      // Великий пакет синхронізації вже зібрано поза потоком інтерфейсу.
      if (body is Uint8List) {
        request.bodyBytes = body;
      } else {
        request.body = jsonEncode(body);
      }
    }
    return request;
  }

  /// Завантажує файл як байти (фото транспорту сервер віддає не JSON-ом).
  Future<Uint8List> getBytes(String path) async =>
      (await _fetch((abort) => _json(abort, 'GET', path, null))).bodyBytes;

  /// Повертає розібраний JSON відповіді або `null`, якщо тіло порожнє.
  Future<Object?> _send(
    http.BaseRequest Function(Future<void> abort) build, {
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
    // Повна копія великої компанії розбирається сотні мілісекунд.
    return response.bodyBytes.length > 200 * 1024
        ? offThread(_decode, response.bodyBytes)
        : _decode(response.bodyBytes);
  }

  static Object? _decode(Uint8List bytes) => jsonDecode(utf8.decode(bytes));

  /// Виконує запит з токеном і одним повтором після оновлення токенів.
  ///
  /// [build] створює запит заново для кожної спроби: надісланий запит
  /// повторно використати не можна.
  Future<http.Response> _fetch(
    http.BaseRequest Function(Future<void> abort) build, {
    bool authorized = true,
    bool asSelf = false,
    Duration timeout = _timeout,
  }) async {
    // Запам'ятовуємо до першого очікування: запит, зібраний у звичайному режимі, не може
    // піти в презентацію, і навпаки.
    final showcase = authorized && !asSelf ? showcaseUser : null;
    final session = _session;
    final token = authorized ? await _tokens.readAccessToken() : null;
    var response = await _request(build, token, timeout, showcase);

    if (response.statusCode == 401 &&
        authorized &&
        session == _session &&
        await _refreshTokens() &&
        session == _session) {
      final newToken = await _tokens.readAccessToken();
      response = await _request(build, newToken, timeout, showcase);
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

  /// Після [timeout] запит скасовується, а не лише перестає очікуватися: інакше повтор
  /// відправляв би ті самі фото поруч із ще не завершеним першим разом.
  Future<http.Response> _request(
    http.BaseRequest Function(Future<void> abort) build,
    String? token,
    Duration timeout, [
    String? showcase,
  ]) async {
    final abort = Completer<void>();
    final request = build(abort.future);
    request.headers['Accept'] = 'application/json';
    if (showcase != null) request.headers['X-Showcase-User'] = showcase;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    try {
      final streamed = await _http.send(request).timeout(timeout);
      // Обмежуємо й паузи в тілі відповіді: інакше завислий зв'язок лишив би запит (а з
      // ним і синхронізацію) незавершеним, доки застосунок не перезапустять.
      final body = BytesBuilder(copy: false);
      final chunks = StreamIterator(streamed.stream);
      while (await chunks.moveNext().timeout(timeout)) {
        body.add(chunks.current);
      }
      return http.Response.bytes(
        body.takeBytes(),
        streamed.statusCode,
        request: streamed.request,
        headers: streamed.headers,
        reasonPhrase: streamed.reasonPhrase,
      );
    } on TimeoutException {
      abort.complete();
      rethrow;
    }
  }

  Future<bool> _refreshTokens() {
    if (_refreshing case final running?) return running;
    late final Future<bool> run;
    run = _doRefresh().whenComplete(() {
      if (identical(_refreshing, run)) _refreshing = null;
    });
    return _refreshing = run;
  }

  Future<bool> _doRefresh() async {
    final session = _session;
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken != null) {
      final response = await _request(
        (abort) => _json(
          abort,
          'POST',
          'auth/refresh',
          RefreshTokenRequest(refreshToken).toJson(),
        ),
        null,
        _timeout,
      );
      // Поки чекали, людина вийшла чи увійшла інша: чужа відповідь не чіпає ні її токенів,
      // ні її черги.
      if (session != _session) return false;
      if (response.statusCode == 200) {
        final json =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, Object?>;
        final auth = AuthResponse.fromJson(json);
        await _tokens.save(
          accessToken: auth.accessToken,
          refreshToken: auth.refreshToken,
        );
        onRefreshed?.call(auth.user);
        return true;
      }
      if (response.statusCode == 403 && onSessionRevoked != null) {
        await _tokens.clear();
        await onSessionRevoked!(refreshToken);
        if (session == _session) onSessionExpired?.call();
        return false;
      }
      // Тимчасовий збій сервера сесію не завершує.
      if (response.statusCode != 401 && response.statusCode != 403) {
        return false;
      }
    }
    if (session != _session) return false;
    // Refresh-токена немає або сервер його відхилив — сесію завершено.
    await _tokens.clear();
    onSessionExpired?.call();
    return false;
  }

  /// Продовжує сесію, не чекаючи, доки закінчиться токен доступу.
  Future<bool> extendSession() => _refreshTokens();
}
