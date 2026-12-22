import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/screen_background.dart';

/// Figma frame "02 · Welcome".
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: ScreenBackground(
        circleSize: 320,
        circleTop: -120,
        circleRight: -140,
        circleOpacity: 0.9,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                const AppLogo(size: 34, showWordmark: true),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/Hero.png',
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                    semanticLabel: 'Music studio with guitars and a mixing desk',
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Welcome to Vocalhive',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.27,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Your Community. Your Music. Your Vibe.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blue,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connect with music lovers, discover amazing creators, create '
                  'music with AI, join exciting competitions and experience a '
                  'whole new world of entertainment.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.body,
                    height: 1.54,
                  ),
                ),
                const SizedBox(height: 48),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Dot(width: 20, color: AppColors.blue),
                    SizedBox(width: 8),
                    _Dot(width: 6, color: AppColors.border),
                    SizedBox(width: 8),
                    _Dot(width: 6, color: AppColors.border),
                  ],
                ),
                const SizedBox(height: 20),
                AppButton(
                  key: const Key('welcome_get_started_button'),
                  label: 'Get Started',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push(AppRoutes.signup),
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: const Key('welcome_login_button'),
                  label: 'I Already Have an Account  –  Log In',
                  variant: AppButtonVariant.outline,
                  onPressed: () => context.push(AppRoutes.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
