import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Section title with an optional "See All" link on the right.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.titleSize = 17,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.25,
            ),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blue,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: AppColors.blue,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Round 38 by 38 soft icon button used in the top bars.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 38,
    this.background = AppColors.mist,
    this.iconColor = AppColors.ink,
    this.badgeCount,
    this.badgeColor = AppColors.danger,
    this.translucent = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color iconColor;
  final String? badgeCount;
  final Color badgeColor;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: translucent
                ? Colors.white.withValues(alpha: 0.18)
                : background,
            shape: BoxShape.circle,
            border: translucent
                ? Border.all(color: Colors.white.withValues(alpha: 0.25))
                : null,
          ),
          child: Icon(icon, size: size * 0.52, color: iconColor),
        ),
      ),
    );

    if (badgeCount == null) return button;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: -3,
            top: -3,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16),
              height: 16,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                badgeCount!,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
