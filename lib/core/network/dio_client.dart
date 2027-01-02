// Dio client with Bearer attach and 401 refresh-once.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/secure_store.dart';

/// Connect the network layer to the auth repository without a circular import.
class SessionBridge {
  Future<bool> Function()? onRefresh;
  void Function()? onExpired;
}

final sessionBridgeProvider = Provider<SessionBridge>((ref) => SessionBridge());

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokenStore: ref.watch(tokenStoreProvider),
      bridge: ref.watch(sessionBridgeProvider),
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (o) => debugPrint(o.toString()),
      ),
    );
  }
  return dio;
});

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStore,
    required this.bridge,
  });

  final Dio dio;
  final TokenStore tokenStore;
  final SessionBridge bridge;

  static const _publicPaths = [
    AppConfig.registerPath,
    AppConfig.loginPath,
    AppConfig.refreshPath,
  ];

  static bool isPublicPath(String path) =>
      _publicPaths.any((p) => path.endsWith(p));

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!isPublicPath(options.path)) {
      final token = await tokenStore.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final status = err.response?.statusCode;
    final alreadyRetried = request.extra['vh_retried'] == true;

    if (status != 401 ||
        alreadyRetried ||
        isPublicPath(request.path) ||
        bridge.onRefresh == null) {
      handler.next(err);
      return;
    }

    bool refreshed;
    try {
      refreshed = await bridge.onRefresh!.call();
    } catch (_) {
      refreshed = false;
    }
    if (!refreshed) {
      handler.next(err);
      return;
    }

    try {
      final token = await tokenStore.readAccessToken();
      final retry = Options(
        method: request.method,
        headers: Map<String, dynamic>.from(request.headers)
          ..['Authorization'] = 'Bearer $token',
      );
      final response = await dio.request<dynamic>(
        request.path,
        data: request.data,
        queryParameters: request.queryParameters,
        options: retry.copyWith(
          contentType: request.contentType,
          responseType: request.responseType,
          extra: {...request.extra, 'vh_retried': true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    } catch (e) {
      handler.next(
        DioException(
          requestOptions: request,
          error: e,
          message: e.toString(),
        ),
      );
    }
  }
}
