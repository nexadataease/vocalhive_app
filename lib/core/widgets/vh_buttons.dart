// Shared widgets: buttons (VhPrimaryButton, VhSecondaryButton, VhIconButton).
// Figma: 02 · Welcome (2:104) btn/primary 2:127, ghost button; 05 · Community Home (2:243) icon buttons.
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class VhPrimaryButton extends StatelessWidget {
  const VhPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.fullWidth = true,
    this.height = VhSizes.buttonHeight,
    this.gradient = true,
    this.semanticLabel,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool fullWidth;
  final double height;
  final bool gradient;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(height / 2);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: vh.white,
            ),
          )
        else if (icon != null)
          Icon(icon, size: VhSizes.iconMd, color: vh.white),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: VhTypography.bodyStrong(vh.white),
          ),
        ),
        if (trailingIcon != null && !loading) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: VhSizes.iconSm, color: vh.white),
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: enabled ? onPressed : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            child: Ink(
              height: height,
              width: fullWidth ? double.infinity : null,
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: gradient
                    ? LinearGradient(colors: vh.primaryButton)
                    : null,
                color: gradient ? null : vh.brandBlue,
                boxShadow: [
                  BoxShadow(
                    color: vh.brandBlue.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class VhSecondaryButton extends StatelessWidget {
  const VhSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.fullWidth = true,
    this.height = 52,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool fullWidth;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onPressed : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: vh.bgBase,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: vh.border),
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            child: Container(
              height: height,
              width: fullWidth ? double.infinity : null,
              padding: padding,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: vh.brandBlue,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, size: VhSizes.iconMd, color: vh.brandBlue),
                  if (loading || icon != null) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: VhTypography.bodyStrong(vh.brandBlue),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: VhSizes.iconSm, color: vh.brandBlue),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VhIconButton extends StatelessWidget {
  const VhIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
    this.badge,
    this.filled = true,
    this.color,
    this.size = VhSizes.minTouch,
    this.iconSize = VhSizes.iconLg,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final int? badge;
  final bool filled;
  final Color? color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final fg = color ?? vh.textPrimary;
    final button = Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: size < VhSizes.minTouch ? VhSizes.minTouch : size,
        height: size < VhSizes.minTouch ? VhSizes.minTouch : size,
        child: Material(
          color: filled ? vh.bgSurfaceBlue : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Icon(icon, size: iconSize, color: fg),
          ),
        ),
      ),
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            constraints: const BoxConstraints(minWidth: 18),
            decoration: BoxDecoration(
              color: vh.liveRed,
              borderRadius: BorderRadius.circular(VhRadii.pill),
              border: Border.all(color: vh.bgBase, width: 1.5),
            ),
            child: Text(
              badge! > 99 ? '99+' : '$badge',
              textAlign: TextAlign.center,
              style: VhTypography.badge(vh.white).copyWith(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}
