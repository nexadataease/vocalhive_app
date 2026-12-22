import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Inline blue text link, for example "Log In" or "Forgot Password?".
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.text,
    required this.onTap,
    this.fontSize = 13,
  });

  final String text;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: AppColors.blue,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}
