import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// 40 by 40 round back button with a light border.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.mist,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
