// Shared widgets: VhCard, VhSectionHeader, VhEmptyState, VhErrorState,
// VhLoading, VhAsyncBuilder, VhDivider, VhListTile, VhStatTile.
// Figma: 05 · Community Home (2:243) post cards 2:387, Featured Groups header 2:320.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class VhCard extends StatelessWidget {
  const VhCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(VhSpacing.cardPad),
    this.margin,
    this.radius = VhRadii.xl,
    this.onTap,
    this.gradient,
    this.color,
    this.border = true,
    this.width,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final double radius;
  final VoidCallback? onTap;
  final List<Color>? gradient;
  final Color? color;
  final bool border;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ? BorderSide(color: vh.border) : BorderSide.none,
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: gradient == null ? (color ?? vh.bgBase) : Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: width,
          decoration: gradient == null
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: LinearGradient(
                    colors: gradient!,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class VhSectionHeader extends StatelessWidget {
  const VhSectionHeader({
    super.key,
    required this.title,
    this.actionLabel = 'See All',
    this.onAction,
    this.trailing,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: VhTypography.cardTitle(vh.textPrimary)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (trailing != null) trailing!,
        if (onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(VhRadii.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel,
                    style: VhTypography.caption(vh.brandBlue)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: vh.brandBlue),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class VhEmptyState extends StatelessWidget {
  const VhEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(VhSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: vh.bgSurfaceBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: vh.brandBlue),
            ),
            const SizedBox(height: VhSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: VhTypography.title(vh.textPrimary),
            ),
            if (message != null) ...[
              const SizedBox(height: VhSpacing.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: VhTypography.body(vh.textSecondary),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: VhSpacing.md),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class VhErrorState extends StatelessWidget {
  const VhErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(VhSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: vh.liveRed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline, size: 34, color: vh.liveRed),
            ),
            const SizedBox(height: VhSpacing.md),
            Text(title, style: VhTypography.title(vh.textPrimary)),
            const SizedBox(height: VhSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: VhTypography.body(vh.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: VhSpacing.md),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton loader with a pulse animation.
class VhLoading extends StatefulWidget {
  const VhLoading({super.key, this.lines = 3, this.padding = const EdgeInsets.all(16)});

  final int lines;
  final EdgeInsets padding;

  @override
  State<VhLoading> createState() => _VhLoadingState();
}

class _VhLoadingState extends State<VhLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: widget.padding,
      child: Semantics(
        label: 'Loading',
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final color = Color.lerp(
              vh.bgSurfaceBlue,
              vh.border,
              _controller.value,
            )!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(VhRadii.lg),
                  ),
                ),
                for (var i = 0; i < widget.lines; i++) ...[
                  const SizedBox(height: 12),
                  FractionallySizedBox(
                    widthFactor: i.isEven ? 0.85 : 0.6,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class VhAsyncBuilder<T> extends StatelessWidget {
  const VhAsyncBuilder({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget? loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => loading ?? const VhLoading(),
      error: (error, _) => VhErrorState(
        message: error.toString(),
        onRetry: onRetry,
      ),
    );
  }
}

class VhDivider extends StatelessWidget {
  const VhDivider({super.key, this.height = 16, this.indent = 0, this.endIndent = 0});

  final double height;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Divider(height: 1, indent: indent, endIndent: endIndent),
      ),
    );
  }
}

class VhListTile extends StatelessWidget {
  const VhListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.icon,
    this.danger = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final IconData? icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final fg = danger ? vh.liveRed : vh.textPrimary;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(VhRadii.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                if (leading != null) ...[
                  SizedBox(width: 44, child: Center(child: leading)),
                  const SizedBox(width: 8),
                ] else if (icon != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: danger
                          ? vh.liveRed.withValues(alpha: 0.12)
                          : vh.bgSurfaceBlue,
                      borderRadius: BorderRadius.circular(VhRadii.md),
                    ),
                    child: Icon(icon, size: 20, color: danger ? vh.liveRed : vh.brandBlue),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VhTypography.bodyStrong(fg),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (showChevron && onTap != null)
                  Icon(Icons.chevron_right, color: vh.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VhStatTile extends StatelessWidget {
  const VhStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final accent = color ?? vh.brandBlue;
    return VhCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      radius: VhRadii.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(VhRadii.sm),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VhTypography.title(vh.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: VhTypography.caption(vh.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Inline message banner (errors, info, success).
class VhBanner extends StatelessWidget {
  const VhBanner({
    super.key,
    required this.message,
    this.isError = true,
    this.onAction,
    this.actionLabel,
  });

  final String message;
  final bool isError;
  final VoidCallback? onAction;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = isError ? vh.liveRed : vh.successGreen;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(VhRadii.md),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: VhTypography.label(isError ? vh.liveRed : vh.textPrimary),
              ),
            ),
            if (onAction != null && actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}
