// Shared widgets: VhSearchBar, VhChip, VhBadge, VhAvatar.
// Figma: 05 · Community Home (2:243) search bar 2:287, filter chips 2:355, LIVE badge 2:303, avatars 2:299.
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class VhSearchBar extends StatelessWidget {
  const VhSearchBar({
    super.key,
    this.hint = 'Search',
    this.controller,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.readOnly = false,
  });

  final String hint;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              readOnly: readOnly,
              style: VhTypography.body(vh.textPrimary),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: hint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                hintStyle: VhTypography.label(vh.textSecondary),
                prefixIcon: Icon(
                  Icons.search,
                  size: VhSizes.iconMd,
                  color: vh.textSecondary,
                ),
              ),
            ),
          ),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: trailing,
            ),
        ],
      ),
    );
  }
}

class VhChip extends StatelessWidget {
  const VhChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final fg = selected ? vh.white : vh.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: selected ? vh.brandBlue : vh.bgSurfaceBlue,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 16,
              vertical: compact ? 5 : 7,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: fg),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: VhTypography.caption(fg).copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VhBadge extends StatelessWidget {
  const VhBadge({
    super.key,
    this.text,
    this.count,
    this.live = false,
    this.color,
    this.compact = false,
  });

  final String? text;
  final int? count;
  final bool live;
  final Color? color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final bg = color ?? (live ? vh.liveRed : vh.brandBlue);
    final label = live ? (text ?? 'LIVE') : (text ?? '$count');
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VhRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: vh.white, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: VhTypography.badge(vh.white).copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class VhAvatar extends StatelessWidget {
  const VhAvatar({
    super.key,
    this.image,
    this.initials,
    this.size = VhSizes.avatarMd,
    this.ring = false,
    this.ringColors,
    this.verified = false,
    this.badge,
    this.onTap,
    this.semanticLabel,
  });

  final String? image;
  final String? initials;
  final double size;
  final bool ring;
  final List<Color>? ringColors;
  final bool verified;
  final Widget? badge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final avatar = ClipOval(
      child: Container(
        width: size,
        height: size,
        color: vh.bgSurfaceBlue,
        alignment: Alignment.center,
        child: image != null
            ? Image.asset(
                image!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) => _initials(vh),
              )
            : _initials(vh),
      ),
    );

    Widget result = avatar;
    if (ring) {
      final colors = ringColors ?? vh.storyRing;
      result = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(color: vh.bgBase, shape: BoxShape.circle),
          child: avatar,
        ),
      );
    }

    if (verified) {
      result = Stack(
        clipBehavior: Clip.none,
        children: [
          result,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: vh.brandBlue,
                shape: BoxShape.circle,
                border: Border.all(color: vh.bgBase, width: 1.5),
              ),
              child: Icon(Icons.check, size: size * 0.22, color: vh.white),
            ),
          ),
        ],
      );
    }

    if (badge != null) {
      result = Stack(
        clipBehavior: Clip.none,
        children: [
          result,
          Positioned(right: -4, bottom: -2, child: badge!),
        ],
      );
    }

    if (onTap != null) {
      result = Semantics(
        button: true,
        label: semanticLabel ?? 'Avatar',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: result,
        ),
      );
    }
    return result;
  }

  Widget _initials(VhColors vh) {
    final text = (initials ?? '?').trim();
    final short = text.isEmpty
        ? '?'
        : text.split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();
    return Text(
      short,
      style: VhTypography.cardTitle(vh.brandBlue).copyWith(fontSize: size * 0.36),
    );
  }
}

/// Gradient container used for icons, hero tiles and avatars.
class VhGradientBox extends StatelessWidget {
  const VhGradientBox({
    super.key,
    required this.colors,
    required this.child,
    this.radius = VhRadii.lg,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  final List<Color> colors;
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(colors: colors, begin: begin, end: end),
      ),
      child: child,
    );
  }
}
