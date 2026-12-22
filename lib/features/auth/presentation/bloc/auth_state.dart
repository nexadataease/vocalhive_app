part of 'auth_bloc.dart';

enum AuthStatus { idle, submitting, success, failure, signedOut }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.idle,
    this.user,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  final AuthStatus status;
  final AuthUser? user;

  /// Message from the last failure. Show it in a snack bar.
  final String? errorMessage;

  /// Field errors from the backend, keyed by field name.
  final Map<String, String> fieldErrors;

  bool get isSubmitting => status == AuthStatus.submitting;

  @override
  List<Object?> get props => [status, user, errorMessage, fieldErrors];
}
