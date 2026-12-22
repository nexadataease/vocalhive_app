import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum AppButtonVariant {
  /// Filled blue pill with the soft blue shadow. Used for the main action.
  primary,

  /// White pill with a light border. Used for the second action.
  outline,
}

/// The pill button from the Figma file.
///
/// Primary: 56 high, radius 28. Outline: 54 high, radius 27.
/// Shows a spinner while [isLoading] is true and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isOutline = variant == AppButtonVariant.outline;
    final enabled = onPressed != null && !isLoading;
    final height = isOutline ? 54.0 : 56.0;
    final radius = height / 2;

    final Widget content;
    if (isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          valueColor: AlwaysStoppedAnimation<Color>(
            isOutline ? AppColors.blue : Colors.white,
          ),
        ),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isOutline ? 13 : 15,
                fontWeight: isOutline ? FontWeight.w600 : FontWeight.w700,
                color: isOutline ? AppColors.ink : Colors.white,
                height: 1.2,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, size: 18, color: Colors.white),
          ],
        ],
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: Opacity(
          opacity: enabled || isLoading ? 1 : 0.55,
          child: Container(
            height: height,
            width: expand ? double.infinity : null,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: isOutline ? 16 : 24),
            decoration: BoxDecoration(
              color: isOutline ? AppColors.white : AppColors.blue,
              borderRadius: BorderRadius.circular(radius),
              border: isOutline
                  ? Border.all(color: AppColors.border, width: 1.5)
                  : null,
              boxShadow: isOutline || !enabled
                  ? null
                  : const [
                      BoxShadow(
                        color: AppColors.primaryShadow,
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
