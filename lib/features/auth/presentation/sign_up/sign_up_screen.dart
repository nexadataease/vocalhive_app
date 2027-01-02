// 03 · Sign Up — Figma frame 2:132.
// Back, logo, "Step 1 of 2", Full Name, Email Address, Phone Number, Date of Birth,
// Password, terms checkbox, Create Account, Log In link.
// Creates a member account (POST /api/v1/app/auth/register) and signs in.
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

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _terms = false;
  bool _loading = false;
  String? _banner;
  final Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [_fullName, _email, _phone, _dob, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  static bool _validEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());

  static bool _validPhone(String v) =>
      RegExp(r'^(\+?234|0)?[789]\d{9}$').hasMatch(v.replaceAll(RegExp(r'[\s().-]'), ''));

  /// "05 / 09 / 1999" -> "1999-09-05". Null when it is not a real past date.
  static String? _isoDate(String v) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(v.replaceAll(' ', ''));
    if (m == null) return null;
    final day = int.parse(m[1]!);
    final month = int.parse(m[2]!);
    final date = DateTime(int.parse(m[3]!), month, day);
    final real = date.day == day && date.month == month;
    if (!real || date.year < 1900 || date.isAfter(DateTime.now())) return null;
    return '${m[3]}-${m[2]}-${m[1]}';
  }

  bool _validate() {
    _errors.clear();
    if (_fullName.text.trim().length < 2) {
      _errors['name'] = 'Enter your full name.';
    }
    if (!_validEmail(_email.text)) {
      _errors['email'] = 'Enter a valid e-mail address.';
    }
    if (_phone.text.trim().isNotEmpty && !_validPhone(_phone.text)) {
      _errors['phone'] = 'Enter a valid phone number.';
    }
    if (_dob.text.trim().isNotEmpty && _isoDate(_dob.text) == null) {
      _errors['dob'] = 'Use the DD/MM/YYYY format.';
    }
    if (!PasswordStrengthHint.isValid(_password.text)) {
      _errors['password'] = 'Password does not meet the policy.';
    }
    if (_confirm.text != _password.text) {
      _errors['confirm'] = 'Passwords do not match.';
    }
    if (!_terms) {
      _errors['terms'] = 'You must accept the Terms & Conditions and Privacy Policy.';
    }
    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _submit() async {
    setState(() => _banner = null);
    if (!_validate()) return;
    setState(() => _loading = true);
    final phone = _phone.text.trim();
    try {
      await ref.read(authControllerProvider.notifier).register(
            fullName: _fullName.text,
            email: _email.text,
            password: _password.text,
            phone: phone.isEmpty ? null : phone,
            dateOfBirth: _isoDate(_dob.text),
          );
      if (!mounted) return;
      context.go(Routes.home);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _banner = e.userMessage);
    } catch (e) {
      if (!mounted) return;
      setState(() => _banner = 'Could not create the account. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AuthScaffold(
      top: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Row(
          children: [
            _BackButton(onTap: () => context.canPop() ? context.pop() : context.go(Routes.welcome)),
            const Spacer(),
            Image.asset('assets/images/logob.png', width: 60, height: 60,),

            //const VhLogo(size: 38, showWordmark: false, showTagline: false, tile: false),
            const Spacer(),
            Text('Step 1 of 2', style: VhTypography.caption(vh.textMuted)),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Text('Create Your Account', style: VhTypography.h1(vh.brandNavy)),
          const SizedBox(height: 6),
          Text(
            'Join the Vocalhive community and unmute your world.',
            style: VhTypography.body(vh.textSecondary),
          ),
          const SizedBox(height: 22),
          if (_banner != null) AuthErrorBanner(message: _banner!),
          VhTextField(
            controller: _fullName,
            label: 'Full Name',
            hint: 'Enter your full name',
            errorText: _errors['name'],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _email,
            label: 'Email Address',
            hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            errorText: _errors['email'],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _phone,
            label: 'Phone Number',
            hint: '801 234 5678',
            prefixText: '+234  ',
            errorText: _errors['phone'],
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _dob,
            label: 'Date of Birth',
            hint: 'DD / MM / YYYY',
            errorText: _errors['dob'],
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.next,
            trailing: Icon(Icons.calendar_today_outlined, size: 18, color: vh.textMuted),
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _password,
            label: 'Password',
            hint: 'Create a password',
            obscure: true,
            errorText: _errors['password'],
            onChanged: (_) => setState(() {}),
          ),
          PasswordStrengthHint(password: _password.text),
          const SizedBox(height: 12),
          VhTextField(
            controller: _confirm,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            obscure: true,
            errorText: _errors['confirm'],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => setState(() {
              _terms = !_terms;
              if (_terms) _errors.remove('terms');
            }),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _terms ? vh.brandBlue : vh.bgSurfaceBlue,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _terms ? vh.brandBlue : vh.border),
                    ),
                    child: _terms
                        ? Icon(Icons.check, size: 16, color: vh.white)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 13),
                        children: [
                          const TextSpan(text: "I agree to Vocalhive's "),
                          TextSpan(
                            text: 'Terms & Conditions',
                            style: VhTypography.caption(vh.brandBlue).copyWith(fontWeight: FontWeight.w600),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: VhTypography.caption(vh.brandBlue).copyWith(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: ' *', style: TextStyle(color: vh.liveRed)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_errors['terms'] != null) ...[
            const SizedBox(height: 4),
            Text(_errors['terms']!, style: VhTypography.caption(vh.liveRed)),
          ],
          const SizedBox(height: 20),
          VhPrimaryButton(
            label: 'Create Account',
            trailingIcon: Icons.arrow_forward,
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 18),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Already have an account? ', style: VhTypography.caption(vh.textSecondary)),
                GestureDetector(
                  onTap: () => context.go(Routes.login),
                  child: Text(
                    'Log In',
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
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
