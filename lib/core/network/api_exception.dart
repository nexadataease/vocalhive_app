/// Error thrown by [ApiClient] for every failed request.
///
/// [message] is safe to show to the user. [errors] holds field errors when the
/// backend returns a validation map, for example:
/// `{ "email": ["The email has already been taken."] }`.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  bool get isUnauthorized => statusCode == 401;

  /// First error for each field. Use it under form inputs.
  Map<String, String> get firstErrors => {
        for (final entry in errors.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.first,
      };

  factory ApiException.fromResponse(int statusCode, Object? body) {
    var message = _defaultMessage(statusCode);
    final errors = <String, List<String>>{};

    if (body is Map) {
      final rawMessage = body['message'] ?? body['detail'] ?? body['error'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage;
      }
      final rawErrors = body['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          final list = value is List
              ? value.map((item) => item.toString()).toList()
              : <String>[value.toString()];
          errors[key.toString()] = list;
        });
      }
    }

    return ApiException(message, statusCode: statusCode, errors: errors);
  }

  static String _defaultMessage(int statusCode) => switch (statusCode) {
        400 => 'Invalid request. Check your details and try again.',
        401 => 'The email/phone or password is not correct.',
        403 => 'You do not have access to this action.',
        404 => 'The server could not find this resource.',
        409 => 'This account already exists.',
        422 => 'Some fields are not valid. Check them and try again.',
        >= 500 => 'The server had a problem. Try again later.',
        _ => 'Something went wrong. Try again.',
      };

  @override
  String toString() => 'ApiException($statusCode): $message';
}
