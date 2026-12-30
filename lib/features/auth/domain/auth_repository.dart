// Auth repository interface. A later backend contract swap is a one-file change here
// plus in data/auth_repository_impl.dart.
import 'auth_models.dart';

abstract class AuthRepository {
  /// Stores tokens after login or refresh.
  Future<AuthTokens> login(String email, String password, {String? totpCode, String? recoveryCode});

  /// Rotates the refresh token. Throws when the token is invalid or reused.
  Future<AuthTokens> refresh();

  Future<AdminSession> me();

  Future<void> logout();

  Future<void> acceptInvitation({
    required String token,
    required String fullName,
    required String password,
  });

  Future<bool> hasAccessToken();

  Future<void> clearTokens();
}
