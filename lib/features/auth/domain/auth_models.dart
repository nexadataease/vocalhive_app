// Auth domain models. Fields are parsed defensively (see flutter.md 7.2).
// Backend contract: apps/api/src/modules/iam (admin auth).

class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.status,
    this.avatarUrl,
    this.roles = const [],
    this.permissions = const [],
  });

  final String id;
  final String email;
  final String fullName;
  final String status;
  final String? avatarUrl;
  final List<String> roles;
  final List<String> permissions;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: _str(json['id']),
      email: _str(json['email']),
      fullName: _str(json['fullName'], fallback: 'Vocalhive member'),
      status: _str(json['status'], fallback: 'active'),
      avatarUrl: json['avatarUrl'] is String ? json['avatarUrl'] as String : null,
      roles: _roleKeys(json['roles']),
      permissions: _strList(json['permissions']),
    );
  }

  static String _str(Object? v, {String fallback = ''}) =>
      v == null ? fallback : v.toString();

  static List<String> _strList(Object? v) {
    if (v is! List) return const [];
    return v.map((e) => e.toString()).toList(growable: false);
  }

  static List<String> _roleKeys(Object? v) {
    if (v is! List) return const [];
    return v.map((e) {
      if (e is Map) return (e['key'] ?? e['name'] ?? '').toString();
      return e.toString();
    }).where((e) => e.isNotEmpty).toList(growable: false);
  }
}

class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    this.accessTokenExpiresIn,
    this.refreshTokenExpiresIn,
    this.admin,
  });

  final String accessToken;
  final String refreshToken;
  final int? accessTokenExpiresIn;
  final int? refreshTokenExpiresIn;
  final AdminUser? admin;

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: (json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      accessTokenExpiresIn: json['accessTokenExpiresIn'] is num
          ? (json['accessTokenExpiresIn'] as num).toInt()
          : null,
      refreshTokenExpiresIn: json['refreshTokenExpiresIn'] is num
          ? (json['refreshTokenExpiresIn'] as num).toInt()
          : null,
      admin: json['admin'] is Map
          ? AdminUser.fromJson(Map<String, dynamic>.from(json['admin'] as Map))
          : null,
    );
  }
}

class AdminSession {
  const AdminSession({
    required this.admin,
    this.permissions = const [],
    this.sessionId,
    this.twoFactorEnabled = false,
  });

  final AdminUser admin;
  final List<String> permissions;
  final String? sessionId;
  final bool twoFactorEnabled;

  factory AdminSession.fromJson(Map<String, dynamic> json) {
    final permissions = json['permissions'] is List
        ? (json['permissions'] as List).map((e) => e.toString()).toList()
        : const <String>[];
    return AdminSession(
      admin: json['admin'] is Map
          ? AdminUser.fromJson(Map<String, dynamic>.from(json['admin'] as Map))
          : const AdminUser(id: '', email: '', fullName: 'Vocalhive member', status: 'active'),
      permissions: permissions,
      sessionId: json['sessionId'] is String ? json['sessionId'] as String : null,
      twoFactorEnabled: json['twoFactorEnabled'] == true,
    );
  }
}

sealed class AuthState {
  const AuthState();
}

class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);
  final AdminSession session;
}
