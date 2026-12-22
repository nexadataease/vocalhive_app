part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// The user tapped "Log In".
final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({
    required this.identifier,
    required this.password,
    this.rememberMe = false,
  });

  final String identifier;
  final String password;
  final bool rememberMe;

  @override
  List<Object?> get props => [identifier, password, rememberMe];
}

/// The user tapped "Create Account".
final class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.password,
    required this.acceptedTerms,
  });

  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String password;
  final bool acceptedTerms;

  @override
  List<Object?> get props => [
        fullName,
        email,
        phone,
        dateOfBirth,
        password,
        acceptedTerms,
      ];
}

/// The user tapped "Continue with Google" or "Continue with Apple".
final class AuthSocialLoginSubmitted extends AuthEvent {
  const AuthSocialLoginSubmitted({required this.provider, this.providerToken});

  final SocialProvider provider;
  final String? providerToken;

  @override
  List<Object?> get props => [provider, providerToken];
}

/// The user tapped "Log Out".
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
