import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_checkbox.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_text_link.dart';
import '../../../../shared/widgets/auth_scaffold.dart';
import '../bloc/auth_bloc.dart';

/// Figma frame "03 · Sign Up".
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: const SignUpView(),
    );
  }
}

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  bool _agreed = false;
  Map<String, String> _localErrors = {};

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _dob.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select your date of birth',
    );
    if (picked == null || !mounted) return;

    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    setState(() {
      _dob.text = '$dd / $mm / ${picked.year}';
      _localErrors.remove('dob');
    });
  }

  DateTime? _parsedDob() {
    final parts = _dob.text.split(' / ');
    if (parts.length != 3) return null;
    return DateTime.tryParse('${parts[2]}-${parts[1]}-${parts[0]}');
  }

  String _isoDob() {
    final parts = _dob.text.split(' / ');
    if (parts.length != 3) return _dob.text;
    return '${parts[2]}-${parts[1]}-${parts[0]}';
  }

  String _internationalPhone() {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    final national = digits.startsWith('0') ? digits.substring(1) : digits;
    return '+234$national';
  }

  Map<String, String> _validate() {
    final errors = <String, String>{};

    if (_fullName.text.trim().length < 2) {
      errors['full_name'] = 'Enter your full name.';
    }
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      errors['email'] = 'Enter a valid email address.';
    }
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    final validPhone = digits.length == 10 ||
        (digits.length == 11 && digits.startsWith('0'));
    if (!validPhone) {
      errors['phone'] = 'Enter a valid phone number.';
    }
    if (_parsedDob() == null) {
      errors['dob'] = 'Select your date of birth.';
    }
    if (_password.text.length < 8) {
      errors['password'] = 'Use at least 8 characters.';
    }
    if (!_agreed) {
      errors['terms'] = 'You must accept the Terms & Conditions.';
    }
    return errors;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final errors = _validate();
    setState(() => _localErrors = errors);
    if (errors.isNotEmpty) return;

    context.read<AuthBloc>().add(
          AuthRegisterSubmitted(
            fullName: _fullName.text.trim(),
            email: _email.text.trim(),
            phone: _internationalPhone(),
            dateOfBirth: _isoDob(),
            password: _password.text,
            acceptedTerms: _agreed,
          ),
        );
  }

  Widget _phonePrefix() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '+234',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 2),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 16,
          color: AppColors.ink,
        ),
        const SizedBox(width: 10),
        Container(width: 1, height: 22, color: AppColors.border),
        const SizedBox(width: 10),
      ],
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
          title: 'Create Your Account',
          subtitle: 'Join the Vocalhive community and unmute your world.',
          stepLabel: 'Step 1 of 2',
          boxedLogo: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                key: const Key('signup_full_name_field'),
                label: 'Full Name',
                hintText: 'Enter your full name',
                controller: _fullName,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                errorText: errors['full_name'],
                onChanged: (_) => _clearError('full_name'),
                onSubmitted: (_) => _emailFocus.requestFocus(),
              ),
              const SizedBox(height: 8),
              AppTextField(
                key: const Key('signup_email_field'),
                label: 'Email Address',
                hintText: 'you@example.com',
                controller: _email,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                errorText: errors['email'],
                onChanged: (_) => _clearError('email'),
                onSubmitted: (_) => _phoneFocus.requestFocus(),
              ),
              const SizedBox(height: 8),
              AppTextField(
                key: const Key('signup_phone_field'),
                label: 'Phone Number',
                hintText: '801 234 5678',
                controller: _phone,
                focusNode: _phoneFocus,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumber],
                prefix: _phonePrefix(),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                errorText: errors['phone'],
                onChanged: (_) => _clearError('phone'),
              ),
              const SizedBox(height: 8),
              AppTextField(
                key: const Key('signup_dob_field'),
                label: 'Date of Birth',
                hintText: 'DD / MM / YYYY',
                controller: _dob,
                readOnly: true,
                onTap: _pickDate,
                suffixIcon: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickDate,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.body,
                      ),
                    ),
                  ),
                ),
                errorText: errors['dob'],
              ),
              const SizedBox(height: 8),
              AppTextField(
                key: const Key('signup_password_field'),
                label: 'Password',
                hintText: 'Create a password',
                controller: _password,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                errorText: errors['password'],
                onChanged: (_) => _clearError('password'),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: AppCheckbox(
                      key: const Key('signup_terms_checkbox'),
                      value: _agreed,
                      onChanged: (value) {
                        setState(() {
                          _agreed = value;
                          _localErrors.remove('terms');
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "I agree to Vocalhive's",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.body,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AppTextLink(
                              text: 'Terms & Conditions',
                              onTap: () => _showInfo(
                                'Terms & Conditions page is not connected yet.',
                              ),
                            ),
                            const Text(
                              ' and ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.body,
                              ),
                            ),
                            AppTextLink(
                              text: 'Privacy Policy',
                              onTap: () => _showInfo(
                                'Privacy Policy page is not connected yet.',
                              ),
                            ),
                            const Text(
                              ' *',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (errors['terms'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 34),
                  child: Text(
                    errors['terms']!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              AppButton(
                key: const Key('signup_submit_button'),
                label: 'Create Account',
                trailingIcon: Icons.arrow_forward_rounded,
                isLoading: busy,
                onPressed: _submit,
              ),
              const SizedBox(height: 18),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(fontSize: 13, color: AppColors.body),
                    ),
                    const SizedBox(width: 5),
                    AppTextLink(
                      text: 'Log In',
                      onTap: () => context.pushReplacement(AppRoutes.login),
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
