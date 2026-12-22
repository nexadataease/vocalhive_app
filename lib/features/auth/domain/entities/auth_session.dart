import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// Result of a successful login, sign up or social sign in.
class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String? refreshToken;
  final AuthUser user;

  @override
  List<Object?> get props => [accessToken, refreshToken, user];
}
