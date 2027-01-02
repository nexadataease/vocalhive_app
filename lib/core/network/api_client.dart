// Sends requests and unwraps the backend envelope: { "data": ... }.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_error.dart';
import 'dio_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<Object?> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<Object?> post(String path, [Map<String, dynamic>? body]) =>
      _send(() => _dio.post<dynamic>(path, data: body ?? const <String, dynamic>{}));

  Future<Object?> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final body = (await call()).data;
      if (body is Map && body.containsKey('data')) return body['data'];
      throw const ApiError(code: 'BAD_RESPONSE', message: 'Unexpected server response.');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

/// Reads a JSON object. Throws [ApiError] when the server sent something else.
Map<String, dynamic> jsonObject(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const ApiError(code: 'BAD_RESPONSE', message: 'Unexpected server response.');
}

/// Reads a list of JSON objects. A missing list is empty.
List<Map<String, dynamic>> jsonList(Object? value) =>
    value is List ? value.map(jsonObject).toList(growable: false) : const [];
