import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Vocalhive microphone logo. Optionally shows the wordmark on the right.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 34, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Vocalhive logo',
    );
    if (!showWordmark) return logo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 8),
        const Text(
          'Vocalhive',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.blue,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}
