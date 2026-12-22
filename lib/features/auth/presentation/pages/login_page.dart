import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_checkbox.dart';
import '../../../../shared/widgets/app_divider_text.dart';
import '../../../../shared/widgets/app_social_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_text_link.dart';
import '../../../../shared/widgets/auth_scaffold.dart';
import '../../domain/entities/social_provider.dart';
import '../bloc/auth_bloc.dart';

/// Figma frame "04 · Login".
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _rememberMe = false;
  Map<String, String> _localErrors = {};

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearError(String field) {
    if (!_localErrors.containsKey(field)) return;
    setState(() => _localErrors.remove(field));
  }

  Map<String, String> _validate() {
    final errors = <String, String>{};
    if (_identifier.text.trim().isEmpty) {
      errors['identifier'] = 'Enter your email address or phone number.';
    }
    if (_password.text.isEmpty) {
      errors['password'] = 'Enter your password.';
    }
    return errors;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final errors = _validate();
    setState(() => _localErrors = errors);
    if (errors.isNotEmpty) return;

    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            identifier: _identifier.text.trim(),
            password: _password.text,
            rememberMe: _rememberMe,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.success) {
          context.go(AppRoutes.home);
        } else if (state.status == AuthStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final errors = {...state.fieldErrors, ..._localErrors};
        final busy = state.isSubmitting;

        return AuthScaffold(
          title: 'Welcome Back!',
          titleFontSize: 28,
          subtitle: 'Your community is waiting. Log in and catch the vibe.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                key: const Key('login_identifier_field'),
                label: 'Email Address / Phone Number',
                hintText: 'you@example.com or +234 801 234 5678',
                controller: _identifier,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                errorText: errors['identifier'],
                onChanged: (_) => _clearError('identifier'),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 18),
              AppTextField(
                key: const Key('login_password_field'),
                label: 'Password',
                hintText: '••••••••',
                controller: _password,
                focusNode: _passwordFocus,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                errorText: errors['password'],
                onChanged: (_) => _clearError('password'),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  AppCheckbox(
                    value: _rememberMe,
                    size: 20,
                    onChanged: (value) => setState(() => _rememberMe = value),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: const Text(
                      'Remember Me',
                      style: TextStyle(fontSize: 13, color: AppColors.body),
                    ),
                  ),
                  const Spacer(),
                  AppTextLink(
                    text: 'Forgot Password?',
                    onTap: () => _showInfo(
                      'Password reset is not connected yet.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              AppButton(
                key: const Key('login_submit_button'),
                label: 'Log In',
                isLoading: busy,
                onPressed: _submit,
              ),
              const SizedBox(height: 26),
              const AppDividerText(text: 'or continue with'),
              const SizedBox(height: 14),
              AppSocialButton(
                label: 'Continue with Google',
                icon: SocialIcon.google,
                isLoading: busy && state.user == null,
                onPressed: busy
                    ? null
                    : () => context.read<AuthBloc>().add(
                          const AuthSocialLoginSubmitted(
                            provider: SocialProvider.google,
                          ),
                        ),
              ),
              const SizedBox(height: 10),
              AppSocialButton(
                label: 'Continue with Apple',
                icon: SocialIcon.apple,
                onPressed: busy
                    ? null
                    : () => context.read<AuthBloc>().add(
                          const AuthSocialLoginSubmitted(
                            provider: SocialProvider.apple,
                          ),
                        ),
              ),
              const SizedBox(height: 34),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(fontSize: 13, color: AppColors.body),
                    ),
                    const SizedBox(width: 5),
                    AppTextLink(
                      text: 'Sign Up',
                      onTap: () => context.pushReplacement(AppRoutes.signup),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
