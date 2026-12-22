import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// Returns the current access token, or `null` when nobody is signed in.
typedef TokenProvider = Future<String?> Function();

/// Small JSON client around `package:http`.
///
/// It adds the JSON headers, the `Bearer` token and a timeout. Every error
/// becomes an [ApiException] with a user-safe message.
class ApiClient {
  ApiClient({
    required http.Client httpClient,
    required String baseUrl,
    this.tokenProvider,
    this.timeout = ApiConfig.timeout,
  })  : _http = httpClient,
        _baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl;

  final http.Client _http;
  final String _baseUrl;
  final TokenProvider? tokenProvider;
  final Duration timeout;

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';

    final token = await tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    try {
      final streamed = await _http.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);
      final decoded = _tryDecode(response.body);

      final isOk = response.statusCode >= 200 && response.statusCode < 300;
      if (!isOk) {
        throw ApiException.fromResponse(response.statusCode, decoded);
      }

      if (decoded == null) return {};
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return {'data': decoded};
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The server took too long to respond. Try again.');
    } on http.ClientException {
      throw const ApiException(
        'Cannot reach the server. Check your internet connection.',
      );
    } catch (_) {
      throw const ApiException(
        'Cannot reach the server. Check your internet connection.',
      );
    }
  }

  static Object? _tryDecode(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
}
