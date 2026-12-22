import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/theme/app_colors.dart';
import 'app_back_button.dart';
import 'app_logo.dart';
import 'screen_background.dart';

/// Shared layout for the Figma auth screens (Sign Up, Login).
///
/// Top row: back button, centred logo, optional step label on the right.
/// Below: title, subtitle and the form content.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.stepLabel,
    this.onBack,
    this.boxedLogo = false,
    this.titleFontSize = 26,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final String? stepLabel;
  final VoidCallback? onBack;

  /// Puts the logo in the 38 by 38 soft blue rounded box (Sign Up screen).
  final bool boxedLogo;
  final double titleFontSize;

  void _goBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      resizeToAvoidBottomInset: true,
      body: ScreenBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppBackButton(
                          key: const Key('auth_back_button'),
                          onPressed: () => _goBack(context),
                        ),
                      ),
                      boxedLogo
                          ? Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF1FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const AppLogo(size: 32),
                            )
                          : const AppLogo(size: 38),
                      if (stepLabel != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            stepLabel!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.hint,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.23,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.body,
                    height: 1.46,
                  ),
                ),
                const SizedBox(height: 24),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
