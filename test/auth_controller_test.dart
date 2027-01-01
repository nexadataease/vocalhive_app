import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/core/network/api_error.dart';
import 'package:vocalhive_app/features/auth/domain/auth_models.dart';
import 'package:vocalhive_app/features/auth/domain/auth_repository.dart';
import 'package:vocalhive_app/features/auth/presentation/auth_controller.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.hasToken = false, this.meError});
  bool hasToken;
  ApiError? meError;
  bool loggedOut = false;
  bool cleared = false;

  @override
  Future<bool> hasAccessToken() async => hasToken;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? dateOfBirth,
  }) async {
    hasToken = true;
  }

  @override
  Future<AuthTokens> login(String identifier, String password) async {
    hasToken = true;
    return const AuthTokens(accessToken: 'access', refreshToken: 'refresh');
  }

  // @override
  // Future<MemberSession> me() async {
  //   final error = meError;
  //   if (error != null) throw error;
  //   return const MemberSession(
  //     user: MemberUser(id: 'u1', email: 'ada@vocalhive.test', fullName: 'Ada Obi', handle: 'ada', status: ''),
  //     sessionId: 's1', member: "null",
  //   );
  // }

  @override
  Future<AuthTokens> refresh() async =>
      const AuthTokens(accessToken: 'access2', refreshToken: 'refresh2');

  @override
  Future<void> logout() async {
    loggedOut = true;
    hasToken = false;
  }

  @override
  Future<void> clearTokens() async {
    cleared = true;
    hasToken = false;
  }

  @override
  Future<MemberSession> me() {
    // TODO: implement me
    throw UnimplementedError();
  }
}

ProviderContainer containerWith(FakeAuthRepository repo) {
  final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('session parses the member API response', () {
    final session = MemberSession.fromJson({
      'user': {
        'id': '1',
        'email': 'ada@x.test',
        'phone': '+2348012345678',
        'handle': 'adaobi_1',
        'fullName': 'Ada Obi',
        'avatarUrl': null,
        'kycTier': 2,
        'status': 'active',
      },
      'sessionId': 'sid',
    });
    expect(session.user.fullName, 'Ada Obi');
    expect(session.user.email, '+2348012345678');
    expect(session.user.id, 2);
    expect(session.sessionId, 'sid');
  });

  test('restore keeps the tokens when the network is down', () async {
    final repo = FakeAuthRepository(
      hasToken: true,
      meError: const ApiError(code: 'NETWORK_ERROR', message: 'offline'),
    );
    final c = containerWith(repo);
    c.listen(authStateProvider, (_, _) {});
    await c.read(authControllerProvider.notifier).restore();
    expect(c.read(authStateProvider), isA<AuthUnauthenticated>());
    expect(repo.cleared, isFalse);
  });

  test('restore without a token gives Unauthenticated', () async {
    final c = containerWith(FakeAuthRepository());
    c.listen(authStateProvider, (_, _) {});
    await c.read(authControllerProvider.notifier).restore();
    expect(c.read(authStateProvider), isA<AuthUnauthenticated>());
  });

  test('restore with a valid token gives Authenticated', () async {
    final c = containerWith(FakeAuthRepository(hasToken: true));
    c.listen(authStateProvider, (_, _) {});
    await c.read(authControllerProvider.notifier).restore();
    final state = c.read(authStateProvider);
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).session.user.email, 'ada@vocalhive.test');
  });

  test('login authenticates and logout clears the session', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    c.listen(authStateProvider, (_, _) {});
    await c.read(authControllerProvider.notifier).login('ada@vocalhive.test', 'secret123');
    expect(c.read(authStateProvider), isA<AuthAuthenticated>());

    await c.read(authControllerProvider.notifier).logout();
    expect(c.read(authStateProvider), isA<AuthUnauthenticated>());
    expect(repo.loggedOut, isTrue);
    expect(repo.hasToken, isFalse);
  });
}
