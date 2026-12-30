import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/auth/domain/auth_models.dart';
import 'package:vocalhive_app/features/auth/domain/auth_repository.dart';
import 'package:vocalhive_app/features/auth/presentation/auth_controller.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.hasToken = false});
  bool hasToken;
  bool loggedOut = false;
  bool cleared = false;

  @override
  Future<bool> hasAccessToken() async => hasToken;

  @override
  Future<AuthTokens> login(String email, String password, {String? totpCode, String? recoveryCode}) async {
    hasToken = true;
    return const AuthTokens(accessToken: 'access', refreshToken: 'refresh');
  }

  @override
  Future<AdminSession> me() async => const AdminSession(
        admin: AdminUser(id: 'a1', email: 'admin@vocalhive.test', fullName: 'Ada Admin', status: 'active'),
        permissions: ['read'],
        sessionId: 's1',
      );

  @override
  Future<AuthTokens> refresh() async => const AuthTokens(accessToken: 'access2', refreshToken: 'refresh2');

  @override
  Future<void> logout() async {
    loggedOut = true;
    hasToken = false;
  }

  @override
  Future<void> acceptInvitation({required String token, required String fullName, required String password}) async {}

  @override
  Future<void> clearTokens() async {
    cleared = true;
    hasToken = false;
  }
}

ProviderContainer containerWith(FakeAuthRepository repo) {
  final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('auth models parse the backend contract defensively', () {
    final tokens = AuthTokens.fromJson({
      'accessToken': 'a',
      'refreshToken': 'r',
      'accessTokenExpiresIn': 900,
      'admin': {'id': '1', 'email': 'e@x.test', 'fullName': 'E', 'roles': [{'key': 'super_admin'}]},
    });
    expect(tokens.accessToken, 'a');
    expect(tokens.admin!.roles, ['super_admin']);
    final session = AdminSession.fromJson({
      'admin': {'id': '1', 'email': 'e@x.test', 'fullName': 'E'},
      'permissions': ['iam.read'],
      'sessionId': 'sid',
      'twoFactorEnabled': true,
    });
    expect(session.permissions, ['iam.read']);
    expect(session.twoFactorEnabled, isTrue);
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
    expect((state as AuthAuthenticated).session.admin.email, 'admin@vocalhive.test');
  });

  test('login authenticates and logout clears the session', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    c.listen(authStateProvider, (_, _) {});
    await c.read(authControllerProvider.notifier).login('admin@vocalhive.test', 'secret123');
    expect(c.read(authStateProvider), isA<AuthAuthenticated>());

    await c.read(authControllerProvider.notifier).logout();
    expect(c.read(authStateProvider), isA<AuthUnauthenticated>());
    expect(repo.loggedOut, isTrue);
    expect(repo.hasToken, isFalse);
  });
}
