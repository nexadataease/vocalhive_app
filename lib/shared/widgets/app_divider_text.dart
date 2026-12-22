import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Thin line, centred label, thin line. Used as "or continue with".
class AppDividerText extends StatelessWidget {
  const AppDividerText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.border, thickness: 1, height: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.hint,
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: AppColors.border, thickness: 1, height: 1),
        ),
      ],
    );
  }
}
