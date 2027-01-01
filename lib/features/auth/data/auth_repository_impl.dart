// AuthApi + AuthRepositoryImpl against the real backend endpoints (flutter.md 7.1).
import 'package:dio/dio.dart';
import 'package:vocalhive_app/core/network/api_client.dart';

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

// AuthRepository against the member API (/api/v1/app/auth).


/// True when the server refused the session. A network failure is not a refusal.
bool isSessionRejected(ApiError e) => e.statusCode == 401 || e.code == 'ACCOUNT_SUSPENDED';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._tokenStore, this._bridge) {
    _bridge.onRefresh = _refreshForInterceptor;
  }

  final ApiClient _api;
  final TokenStore _tokenStore;
  final SessionBridge _bridge;

  Future<AuthTokens>? _refreshing;

  @override
  Future<bool> hasAccessToken() async {
    final token = await _tokenStore.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? dateOfBirth,
  }) async {
    await _save(await _api.post(AppConfig.registerPath, {
      'fullName': fullName.trim(),
      'email': email.trim(),
      'password': password,
      if (phone != null) 'phone': phone,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
    }));
  }

  @override
  Future<AuthTokens> login(String identifier, String password) async {
    return _save(await _api.post(AppConfig.loginPath, {
      'identifier': identifier.trim(),
      'password': password,
    }));
  }

  /// The backend ends the session when a refresh token is used twice, so two
  /// requests that fail together must wait for the same refresh.
  @override
  Future<AuthTokens> refresh() {
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<AuthTokens> _refresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiError(code: 'INVALID_REFRESH_TOKEN', message: 'Session expired.', statusCode: 401);
    }
    return _save(await _api.post(AppConfig.refreshPath, {'refreshToken': refreshToken}));
  }

  /// Called by AuthInterceptor on a 401. Never throws; returns false on failure.
  Future<bool> _refreshForInterceptor() async {
    try {
      await refresh();
      return true;
    } on ApiError catch (e) {
      if (isSessionRejected(e)) {
        await _tokenStore.clear();
        _bridge.onExpired?.call();
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<MemberSession> me() async =>
      MemberSession.fromJson(jsonObject(await _api.get(AppConfig.mePath)));

  @override
  Future<void> logout() async {
    try {
      await _api.post(AppConfig.logoutPath);
    } on ApiError {
      // Sign out on this device even when the server cannot be reached.
    } finally {
      await _tokenStore.clear();
    }
  }

  @override
  Future<void> clearTokens() => _tokenStore.clear();

  Future<AuthTokens> _save(Object? data) async {
    final tokens = AuthTokens.fromJson(jsonObject(data));
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const ApiError(code: 'BAD_RESPONSE', message: 'The server did not return a session.');
    }
    await _tokenStore.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    return tokens;
  }
}

