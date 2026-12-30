// Auth state controller (Riverpod 3 AsyncNotifier).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_store.dart';
import '../data/auth_repository_impl.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepositoryImpl(
    dio,
    ref.watch(tokenStoreProvider),
    ref.watch(sessionBridgeProvider),
  );
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

/// Derived, override-friendly auth state for the router and UI.
final authStateProvider = Provider<AuthState>((ref) {
  final async = ref.watch(authControllerProvider);
  return switch (async) {
    AsyncData(:final value) => value,
    _ => const AuthUnknown(),
  };
});

/// True after the backend answers TWO_FACTOR_REQUIRED for the current login attempt.
final twoFactorRequiredProvider =
    NotifierProvider<TwoFactorController, bool>(TwoFactorController.new);

class TwoFactorController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

class TwoFactorRequiredException implements Exception {
  const TwoFactorRequiredException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async => const AuthUnknown();

  /// Restores the session on app start.
  Future<void> restore() async {
    final repo = _repo;
    try {
      if (!await repo.hasAccessToken()) {
        state = const AsyncData(AuthUnauthenticated());
        return;
      }
      try {
        final session = await repo.me();
        state = AsyncData(AuthAuthenticated(session));
        return;
      } on ApiError catch (e) {
        if (!e.isUnauthorized) rethrow;
      }
      // 401: try refresh once.
      try {
        await repo.refresh();
        final session = await repo.me();
        state = AsyncData(AuthAuthenticated(session));
      } catch (_) {
        await repo.clearTokens();
        state = const AsyncData(AuthUnauthenticated());
      }
    } catch (_) {
      await repo.clearTokens();
      state = const AsyncData(AuthUnauthenticated());
    }
  }

  Future<void> login(String email, String password, {String? totpCode}) async {
    ref.read(twoFactorRequiredProvider.notifier).set(false);
    try {
      await _repo.login(email, password, totpCode: totpCode);
      final session = await _repo.me();
      state = AsyncData(AuthAuthenticated(session));
    } on ApiError catch (e) {
      if (e.code == 'TWO_FACTOR_REQUIRED') {
        ref.read(twoFactorRequiredProvider.notifier).set(true);
        throw TwoFactorRequiredException(e.message);
      }
      rethrow;
    }
  }

  Future<void> acceptInvitation({
    required String token,
    required String fullName,
    required String password,
  }) {
    return _repo.acceptInvitation(
      token: token,
      fullName: fullName,
      password: password,
    );
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (_) {
      await _repo.clearTokens();
    }
    ref.read(twoFactorRequiredProvider.notifier).set(false);
    state = const AsyncData(AuthUnauthenticated());
  }
}
