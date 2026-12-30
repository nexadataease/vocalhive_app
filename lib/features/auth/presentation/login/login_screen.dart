// 04 · Login — Figma frame 2:190.
// Back, logo, "Welcome Back!", email/phone, password, Remember Me, Forgot Password?,
// Log In, "or continue with", Google/Apple (visual only), Sign Up link.
// 2FA code field appears only after the backend answers TWO_FACTOR_REQUIRED.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../auth_controller.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _totp = TextEditingController();

  bool _remember = true;
  bool _loading = false;
  String? _banner;
  String? _emailError;
  String? _passwordError;
  String? _totpError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _totp.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
          context.go(Routes.home);

    // final needsTwoFactor = ref.read(twoFactorRequiredProvider);
    // setState(() {
    //   _banner = null;
    //   _emailError = null;
    //   _passwordError = null;
    //   _totpError = null;
    //   if (_email.text.trim().isEmpty) _emailError = 'Enter your e-mail address.';
    //   if (_password.text.isEmpty) _passwordError = 'Enter your password.';
    //   if (needsTwoFactor && _totp.text.trim().length != 6) {
    //     _totpError = 'Enter the 6-digit code.';
    //   }
    //   if (_emailError == null && _passwordError == null && _totpError == null) {
    //     _loading = true;
    //   }
    // });
    // if (!_loading) return;

    // try {
    //   await ref.read(authControllerProvider.notifier).login(
    //         _email.text,
    //         _password.text,
    //         totpCode: needsTwoFactor ? _totp.text.trim() : null,
    //       );
    //   if (!mounted) return;
    //   context.go(Routes.home);
    // } on TwoFactorRequiredException catch (e) {
    //   if (!mounted) return;
    //   setState(() {
    //     _password.clear();
    //     _banner = e.message;
    //   });
    // } on ApiError catch (e) {
    //   if (!mounted) return;
    //   setState(() {
    //     _password.clear();
    //     _banner = e.message;
    //   });
    // } catch (_) {
    //   if (!mounted) return;
    //   setState(() {
    //     _password.clear();
    //     _banner = 'Could not log in. Try again.';
    //   });
    // } finally {
    //   if (mounted) setState(() => _loading = false);
    // }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final needsTwoFactor = ref.watch(twoFactorRequiredProvider);
    return AuthScaffold(
      top: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Row(
          children: [
            _BackCircle(onTap: () => context.canPop() ? context.pop() : context.go(Routes.welcome)),
            const Spacer(),
            Image.asset('assets/images/logob.png', width: 60, height: 60,)
            //const VhLogo(size: 38, showWordmark: false, showTagline: false, tile: false),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          Text('Welcome Back!', style: VhTypography.h1(vh.textPrimary)),
          const SizedBox(height: 6),
          Text(
            'Your community is waiting. Log in and catch the vibe.',
            style: VhTypography.body(vh.textSecondary),
          ),
          const SizedBox(height: 24),
          if (_banner != null) AuthErrorBanner(message: _banner!),
          VhTextField(
            controller: _email,
            label: 'Email Address / Phone Number',
            hint: 'you@example.com or +234 801 234 5678',
            leadingIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _password,
            label: 'Password',
            hint: 'Enter your password',
            leadingIcon: Icons.lock_outline,
            obscure: true,
            textInputAction:
                needsTwoFactor ? TextInputAction.next : TextInputAction.done,
            errorText: _passwordError,
            onSubmitted: needsTwoFactor ? null : (_) => _submit(),
            autofillHints: const [AutofillHints.password],
          ),
          if (needsTwoFactor) ...[
            const SizedBox(height: 16),
            VhTextField(
              controller: _totp,
              label: 'Two-factor code',
              hint: '6-digit code',
              leadingIcon: Icons.verified_user_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
              errorText: _totpError,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 6),
            Text(
              'This account has two-factor authentication. Enter the code from your authenticator app.',
              style: VhTypography.caption(vh.textMuted),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _remember = !_remember),
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _remember ? vh.brandBlue : vh.bgSurfaceBlue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: _remember
                          ? Icon(Icons.check, size: 14, color: vh.white)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text('Remember Me', style: VhTypography.caption(vh.textSecondary)),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _notify(
                  'Password recovery is handled by Vocalhive support. Contact support from Settings → Help.',
                ),
                child: Text(
                  'Forgot Password?',
                  style: VhTypography.caption(vh.brandBlue).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          VhPrimaryButton(
            label: 'Log In',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Divider(color: vh.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('or continue with', style: VhTypography.caption(vh.textMuted)),
              ),
              Expanded(child: Divider(color: vh.border)),
            ],
          ),
          const SizedBox(height: 18),
          _SocialButton(
            label: 'Continue with Google',
            icon: Icons.g_mobiledata_rounded,
            onTap: () => _notify('Google sign-in is not connected yet. Use e-mail and password.'),
          ),
          const SizedBox(height: 12),
          _SocialButton(
            label: 'Continue with Apple',
            icon: Icons.apple,
            onTap: () => _notify('Apple sign-in is not connected yet. Use e-mail and password.'),
          ),
          const SizedBox(height: 20),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text("Don't have an account? ", style: VhTypography.caption(vh.textSecondary)),
                GestureDetector(
                  onTap: () => context.go(Routes.signUp),
                  child: Text(
                    'Sign Up',
                    style: VhTypography.label(vh.brandBlue).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackCircle extends StatelessWidget {
  const _BackCircle({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Back',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: vh.bgSurface, shape: BoxShape.circle),
          child: Icon(Icons.chevron_left, color: vh.textPrimary),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: vh.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: vh.brandNavy, size: 26),
              const SizedBox(width: 8),
              Text(label, style: VhTypography.bodyStrong(vh.brandNavy)),
            ],
          ),
        ),
      ),
    );
  }
}
