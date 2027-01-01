// Auth repository interface.
import 'auth_models.dart';

abstract class AuthRepository {
  /// Creates the account and stores its tokens.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? dateOfBirth,
  });

  /// [identifier] is an e-mail address or a phone number.
  Future<AuthTokens> login(String identifier, String password);

  /// Rotates the refresh token. Calls made at the same time share one request.
  Future<AuthTokens> refresh();

  Future<MemberSession> me();

  Future<void> logout();

  Future<bool> hasAccessToken();

  Future<void> clearTokens();
}
