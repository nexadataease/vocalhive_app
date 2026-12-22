import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Filter pill from the community screens, for example "Reels", "All", "DJs".
///
/// Selected: blue fill with white text. Not selected: white fill with a soft
/// border, or a soft mist fill when [soft] is true.
class AppPillChip extends StatelessWidget {
  const AppPillChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.soft = false,
    this.height = 34,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final bool soft;
  final double height;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.blue
                : soft
                    ? AppColors.mist
                    : Colors.white,
            borderRadius: BorderRadius.circular(height / 2),
            border: selected
                ? null
                : Border.all(
                    color: soft ? Colors.transparent : AppColors.border,
                  ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.blue.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
