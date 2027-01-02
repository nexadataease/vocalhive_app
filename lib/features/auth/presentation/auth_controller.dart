// Auth state controller (Riverpod 3 AsyncNotifier).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_store.dart';
import '../data/auth_repository_impl.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(apiClientProvider),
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

/// The signed-in member, or null when signed out (including demo mode).
final currentMemberProvider = Provider<MemberUser?>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth is AuthAuthenticated ? auth.session.user : null;
});

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void>? _restoring;

  @override
  Future<AuthState> build() async {
    // The interceptor calls this when the server refuses the saved session.
    ref.read(sessionBridgeProvider).onExpired =
        () => state = const AsyncData(AuthUnauthenticated());
    return const AuthUnknown();
  }

  /// Restores the session on app start. Bootstrap and the splash screen both
  /// call this, so calls made at the same time share one run.
  Future<void> restore() => _restoring ??= _restore().whenComplete(() => _restoring = null);

  Future<void> _restore() async {
    final repo = _repo;
    try {
      if (!await repo.hasAccessToken()) {
        state = const AsyncData(AuthUnauthenticated());
        return;
      }
      // The interceptor refreshes an expired access token and retries once.
      state = AsyncData(AuthAuthenticated(await repo.me()));
    } catch (e) {
      // Keep the tokens when only the network failed, so the next start can use them.
      if (e is ApiError && isSessionRejected(e)) await repo.clearTokens();
      state = const AsyncData(AuthUnauthenticated());
    }
  }

  Future<void> login(String identifier, String password) async {
    await _repo.login(identifier, password);
    state = AsyncData(AuthAuthenticated(await _repo.me()));
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? dateOfBirth,
  }) async {
    await _repo.register(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      dateOfBirth: dateOfBirth,
    );
    state = AsyncData(AuthAuthenticated(await _repo.me()));
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (_) {
      await _repo.clearTokens();
    }
    state = const AsyncData(AuthUnauthenticated());
  }
}
