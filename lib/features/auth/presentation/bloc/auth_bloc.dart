import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/social_provider.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/social_login.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Handles login, sign up, social sign in and logout for the auth screens.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this.login,
    required this.register,
    required this.socialLogin,
    required this.logout,
  }) : super(const AuthState()) {
    on<AuthLoginSubmitted>(_onLogin);
    on<AuthRegisterSubmitted>(_onRegister);
    on<AuthSocialLoginSubmitted>(_onSocialLogin);
    on<AuthLogoutRequested>(_onLogout);
  }

  final Login login;
  final Register register;
  final SocialLogin socialLogin;
  final Logout logout;

  Future<void> _onLogin(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) {
    return _run(
      () => login(
        LoginParams(
          identifier: event.identifier,
          password: event.password,
          rememberMe: event.rememberMe,
        ),
      ),
      emit,
    );
  }

  Future<void> _onRegister(
    AuthRegisterSubmitted event,
    Emitter<AuthState> emit,
  ) {
    return _run(
      () => register(
        RegisterParams(
          fullName: event.fullName,
          email: event.email,
          phone: event.phone,
          dateOfBirth: event.dateOfBirth,
          password: event.password,
          acceptedTerms: event.acceptedTerms,
        ),
      ),
      emit,
    );
  }

  Future<void> _onSocialLogin(
    AuthSocialLoginSubmitted event,
    Emitter<AuthState> emit,
  ) {
    return _run(
      () => socialLogin(
        SocialLoginParams(
          provider: event.provider,
          providerToken: event.providerToken,
        ),
      ),
      emit,
    );
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(const AuthState(status: AuthStatus.submitting));
    await logout(const NoParams());
    emit(const AuthState(status: AuthStatus.signedOut));
  }

  Future<void> _run(
    Future<AuthSession> Function() action,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final session = await action();
      emit(AuthState(status: AuthStatus.success, user: session.user));
    } on ApiException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: error.message,
          fieldErrors: error.firstErrors,
        ),
      );
    } catch (_) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
