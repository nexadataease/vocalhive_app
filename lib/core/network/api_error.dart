// Typed API failure mapped from the backend error envelope:
// { "error": { "code", "message", "details", "requestId" } }
import 'package:dio/dio.dart';

class ApiError implements Exception {
  const ApiError({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
    this.requestId,
  });

  final String code;
  final String message;
  final int? statusCode;
  final Object? details;
  final String? requestId;

  /// The first field message of a VALIDATION_ERROR, otherwise [message].
  String get userMessage {
    final list = details;
    if (code == 'VALIDATION_ERROR' && list is List && list.isNotEmpty) {
      final first = list.first;
      if (first is Map && first['message'] is String) return first['message'] as String;
    }
    return message;
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isNetwork =>
      code == 'NETWORK_ERROR' || code == 'TIMEOUT_ERROR' || code == 'NETWORK';

  factory ApiError.fromJson(
    Map<String, dynamic> body, {
    int? statusCode,
  }) {
    final raw = body['error'];
    if (raw is Map<String, dynamic>) {
      final details = raw['details'];
      return ApiError(
        code: _str(raw['code'], 'UNKNOWN'),
        message: _str(raw['message'], 'Request failed'),
        statusCode: statusCode,
        details: details is Map ? Map<String, dynamic>.from(details) : details,
        requestId: raw['requestId'] is String ? raw['requestId'] as String : null,
      );
    }
    return ApiError(
      code: 'UNKNOWN',
      message: _str(body['message'], 'Request failed'),
      statusCode: statusCode,
    );
  }

  factory ApiError.fromDioException(DioException e) {
    final response = e.response;
    final data = response?.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['error'] is Map || map['error'] is String) {
        if (map['error'] is Map) {
          return ApiError.fromJson(map, statusCode: response?.statusCode);
        }
        return ApiError(
          code: map['error'].toString(),
          message: _str(map['message'], map['error'].toString()),
          statusCode: response?.statusCode,
        );
      }
      if (map['code'] != null) {
        return ApiError(
          code: _str(map['code'], 'UNKNOWN'),
          message: _str(map['message'], 'Request failed'),
          statusCode: response?.statusCode,
          requestId: map['requestId'] is String ? map['requestId'] as String : null,
        );
      }
    }
    final text = data is String ? data : null;
    if (text != null && text.isNotEmpty && response?.statusCode != null) {
      return ApiError(
        code: 'HTTP_${response!.statusCode}',
        message: text.length > 200 ? text.substring(0, 200) : text,
        statusCode: response.statusCode,
      );
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiError(
          code: 'TIMEOUT_ERROR',
          message: 'The server took too long to respond. Check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiError(
          code: 'NETWORK_ERROR',
          message: 'Cannot reach the server. Check your connection and the API address.',
        );
      case DioExceptionType.cancel:
        return const ApiError(code: 'CANCELLED', message: 'Request cancelled.');
      default:
        final status = response?.statusCode;
        return ApiError(
          code: status != null ? 'HTTP_$status' : 'UNKNOWN',
          message: status != null
              ? 'Request failed with status $status.'
              : 'Something went wrong. Try again.',
          statusCode: status,
        );
    }
  }

  static String _str(Object? value, String fallback) {
    if (value == null) return fallback;
    final s = value.toString();
    return s.isEmpty ? fallback : s;
  }

  @override
  String toString() => message;
}
