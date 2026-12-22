import '../../../../core/network/api_exception.dart';
import '../../../../core/network/token_storage.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/social_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._tokens);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  Future<void> _remember(AuthSession session) => _tokens.saveTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) async {
    final session = await _remote.login(
      identifier: identifier,
      password: password,
    );
    await _remember(session);
    return session;
  }

  @override
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String password,
    required bool acceptedTerms,
  }) async {
    final session = await _remote.register(
      fullName: fullName,
      email: email,
      phone: phone,
      dateOfBirth: dateOfBirth,
      password: password,
      acceptedTerms: acceptedTerms,
    );
    await _remember(session);
    return session;
  }

  @override
  Future<AuthSession> socialLogin({
    required SocialProvider provider,
    String? providerToken,
  }) async {
    final session = await _remote.socialLogin(
      provider: provider,
      providerToken: providerToken,
    );
    await _remember(session);
    return session;
  }

  @override
  Future<AuthUser?> currentUser() async {
    if (!await isLoggedIn()) return null;
    try {
      return await _remote.getCurrentUser();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _tokens.clear();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _tokens.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Local sign-out must still work when the server call fails.
    } finally {
      await _tokens.clear();
    }
  }
}
