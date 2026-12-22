import '../../domain/entities/auth_session.dart';
import 'auth_user_model.dart';

/// Maps the login / sign up JSON response to [AuthSession].
///
/// Expected shape:
/// ```json
/// {
///   "access_token": "...",
///   "refresh_token": "...",
///   "user": { "id": 1, "full_name": "...", "email": "..." }
/// }
/// ```
/// Also accepts `token` instead of `access_token` and a `data` wrapper.
class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    super.refreshToken,
    required super.user,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> outer) {
    final json = outer['data'] is Map
        ? Map<String, dynamic>.from(outer['data'] as Map)
        : outer;

    final token = json['access_token'] ?? json['token'] ?? '';
    final refresh = json['refresh_token'] ?? json['refreshToken'];

    final rawUser = json['user'];
    final user = rawUser is Map
        ? AuthUserModel.fromJson(Map<String, dynamic>.from(rawUser))
        : AuthUserModel.fromJson(json);

    return AuthSessionModel(
      accessToken: token.toString(),
      refreshToken: refresh?.toString(),
      user: user,
    );
  }
}
