import '../../../../core/network/api_client.dart';
import '../../domain/entities/social_provider.dart';
import '../models/auth_session_model.dart';
import '../models/auth_user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
  });

  Future<AuthSessionModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String password,
    required bool acceptedTerms,
  });

  Future<AuthSessionModel> socialLogin({
    required SocialProvider provider,
    String? providerToken,
  });

  Future<AuthUserModel> getCurrentUser();

  Future<void> logout();
}

/// Talks to the Vocalhive backend auth endpoints.
///
/// Endpoints (relative to `API_BASE_URL`):
/// - `POST /auth/login`
/// - `POST /auth/register`
/// - `POST /auth/social/{google|apple}`
/// - `GET  /auth/me`
/// - `POST /auth/logout`
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _client.post(
      '/auth/login',
      body: {'identifier': identifier, 'password': password},
    );
    return AuthSessionModel.fromJson(json);
  }

  @override
  Future<AuthSessionModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String password,
    required bool acceptedTerms,
  }) async {
    final json = await _client.post(
      '/auth/register',
      body: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'date_of_birth': dateOfBirth, // YYYY-MM-DD
        'password': password,
        'accepted_terms': acceptedTerms,
      },
    );
    return AuthSessionModel.fromJson(json);
  }

  @override
  Future<AuthSessionModel> socialLogin({
    required SocialProvider provider,
    String? providerToken,
  }) async {
    final json = await _client.post(
      '/auth/social/${provider.name}',
      body: {'token': ?providerToken},
    );
    return AuthSessionModel.fromJson(json);
  }

  @override
  Future<AuthUserModel> getCurrentUser() async {
    final json = await _client.get('/auth/me');
    final data = json['user'] ?? json['data'] ?? json;
    return AuthUserModel.fromJson(
      data is Map ? Map<String, dynamic>.from(data) : json,
    );
  }

  @override
  Future<void> logout() async {
    await _client.post('/auth/logout');
  }
}
