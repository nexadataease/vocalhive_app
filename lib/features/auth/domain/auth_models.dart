// Auth domain models. Fields are parsed defensively (see flutter.md 7.2).

/// The person's details, whichever name the server gives them.
MemberUser? _memberFrom(Map<String, dynamic> json) {
  for (final key in const ['member', 'user', 'admin']) {
    final value = json[key];
    if (value is Map) {
      return MemberUser.fromJson(Map<String, dynamic>.from(value));
    }
  }
  return null;
}

class MemberUser {
  const MemberUser({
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

  factory MemberUser.fromJson(Map<String, dynamic> json) {
    return MemberUser(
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
    this.member,
  });

  final String accessToken;
  final String refreshToken;
  final int? accessTokenExpiresIn;
  final int? refreshTokenExpiresIn;

  /// Null when the server sends tokens without the person's details.
  final MemberUser? member;

  // Other names for [member], so older code keeps working.
  MemberUser? get user => member;
  MemberUser? get admin => member;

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
      member: _memberFrom(json),
    );
  }
}

class MemberSession {
  const MemberSession({
    required this.member,
    this.permissions = const [],
    this.sessionId,
    this.twoFactorEnabled = false,
  });

  /// Always present: this class is only for someone who is signed in.
  final MemberUser member;
  final List<String> permissions;
  final String? sessionId;
  final bool twoFactorEnabled;

  // Other names for [member], so older code keeps working.
  MemberUser get user => member;
  MemberUser get admin => member;

  factory MemberSession.fromJson(Map<String, dynamic> json) {
    final permissions = json['permissions'] is List
        ? (json['permissions'] as List).map((e) => e.toString()).toList()
        : const <String>[];
    return MemberSession(
      // Some servers send the details directly, without a wrapper.
      member: _memberFrom(json) ?? MemberUser.fromJson(json),
      permissions: permissions,
      sessionId: json['sessionId'] is String ? json['sessionId'] as String : null,
      twoFactorEnabled: json['twoFactorEnabled'] == true,
    );
  }
}

// The old class names, so files that still use them keep working.
typedef AdminUser = MemberUser;
typedef AdminSession = MemberSession;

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
  final MemberSession session;
}