import '../entities/auth_session.dart';
import '../entities/auth_user.dart';
import '../entities/social_provider.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  });

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String password,
    required bool acceptedTerms,
  });

  Future<AuthSession> socialLogin({
    required SocialProvider provider,
    String? providerToken,
  });

  /// Returns the signed-in user, or `null` when there is no valid session.
  Future<AuthUser?> currentUser();

  Future<bool> isLoggedIn();

  Future<void> logout();
}
