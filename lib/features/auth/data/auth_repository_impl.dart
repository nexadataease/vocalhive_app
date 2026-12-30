// AuthApi + AuthRepositoryImpl against the real backend endpoints (flutter.md 7.1).
import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_store.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? totpCode,
    String? recoveryCode,
  }) async {
    final data = await _post(AppConfig.loginPath, {
      'email': email,
      'password': password,
      if (totpCode != null && totpCode.isNotEmpty) 'totpCode': totpCode,
      if (recoveryCode != null && recoveryCode.isNotEmpty)
        'recoveryCode': recoveryCode,
    });
    return data;
  }

  Future<Map<String, dynamic>> refresh(String refreshToken) {
    return _post(AppConfig.refreshPath, {'refreshToken': refreshToken});
  }

  Future<Map<String, dynamic>> me() async {
    final data = await _request<Map<String, dynamic>>(
      () => _dio.get<dynamic>(AppConfig.mePath),
    );
    return data;
  }

  Future<void> logout() async {
    await _request<dynamic>(() => _dio.post<dynamic>(AppConfig.logoutPath));
  }

  Future<void> acceptInvitation({
    required String token,
    required String fullName,
    required String password,
  }) async {
    await _post(AppConfig.acceptInvitationPath, {
      'token': token,
      'fullName': fullName,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) {
    return _request<Map<String, dynamic>>(
      () => _dio.post<dynamic>(path, data: body),
    );
  }

  /// Unwraps the `{ "data": ... }` envelope and maps errors to [ApiError].
  Future<T> _request<T>(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final body = response.data;
      if (body is Map) {
        final data = body['data'];
        if (data is T) return data;
        if (data is Map && T == Map<String, dynamic>) {
          return Map<String, dynamic>.from(data) as T;
        }
        if (data == null && T == Map<String, dynamic>) {
          return <String, dynamic>{} as T;
        }
      }
      if (body is T) return body;
      throw const ApiError(code: 'BAD_RESPONSE', message: 'Unexpected server response.');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    Dio dio,
    this._tokenStore,
    this._bridge, {
    AuthApi? api,
  }) : _api = api ?? AuthApi(dio) {
    _bridge.onRefresh = _refreshForInterceptor;
    _bridge.onExpired = () {
      _tokenStore.clear();
    };
  }

  final TokenStore _tokenStore;
  final SessionBridge _bridge;
  final AuthApi _api;

  @override
  Future<bool> hasAccessToken() async {
    final token = await _tokenStore.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<AuthTokens> login(
    String email,
    String password, {
    String? totpCode,
    String? recoveryCode,
  }) async {
    final data = await _api.login(
      email: email.trim(),
      password: password,
      totpCode: totpCode,
      recoveryCode: recoveryCode,
    );
    final tokens = AuthTokens.fromJson(data);
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const ApiError(
        code: 'BAD_RESPONSE',
        message: 'Login response did not include tokens.',
      );
    }
    await _save(tokens);
    return tokens;
  }

  @override
  Future<AuthTokens> refresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiError(code: 'INVALID_REFRESH_TOKEN', message: 'Session expired.', statusCode: 401);
    }
    final data = await _api.refresh(refreshToken);
    final tokens = AuthTokens.fromJson(data);
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const ApiError(code: 'BAD_RESPONSE', message: 'Refresh response did not include tokens.');
    }
    await _save(tokens);
    return tokens;
  }

  /// Called by AuthInterceptor on a 401. Never throws; returns false on failure.
  Future<bool> _refreshForInterceptor() async {
    try {
      await refresh();
      return true;
    } catch (_) {
      await _tokenStore.clear();
      return false;
    }
  }

  @override
  Future<AdminSession> me() async {
    final data = await _api.me();
    return AdminSession.fromJson(data);
  }

  @override
  Future<void> logout() async {
    try {
      await _api.logout();
    } on ApiError {
      // Clear local tokens even when the call fails (for example 401).
    } finally {
      await _tokenStore.clear();
    }
  }

  @override
  Future<void> acceptInvitation({
    required String token,
    required String fullName,
    required String password,
  }) async {
    try {
      await _api.acceptInvitation(
        token: token.trim(),
        fullName: fullName.trim(),
        password: password,
      );
    } on ApiError catch (e) {
      throw _mapInvitationError(e);
    }
  }

  ApiError _mapInvitationError(ApiError e) {
    String? friendly;
    switch (e.code) {
      case 'INVITATION_INVALID':
        friendly = 'This invitation code is not valid. Check the code and try again.';
      case 'INVITATION_EXPIRED':
        friendly = 'This invitation has expired. Ask for a new invitation.';
      case 'INVITATION_REVOKED':
        friendly = 'This invitation was revoked. Ask for a new invitation.';
      case 'INVITATION_ACCEPTED':
        friendly = 'This invitation was already accepted. Log in instead.';
      case 'EMAIL_EXISTS':
        friendly = 'An account already exists for the invited e-mail. Log in instead.';
      case 'INVITATION_NOT_PENDING':
        friendly = 'This invitation is no longer active. Ask for a new invitation.';
      case 'VALIDATION_ERROR':
      case 'WEAK_PASSWORD':
        friendly = 'Password must be at least 12 characters and include upper case, lower case, a number and a symbol.';
    }
    if (friendly == null) return e;
    return ApiError(
      code: e.code,
      message: friendly,
      statusCode: e.statusCode,
      details: e.details,
      requestId: e.requestId,
    );
  }

  Future<void> _save(AuthTokens tokens) {
    return _tokenStore.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }

  @override
  Future<void> clearTokens() => _tokenStore.clear();
}
