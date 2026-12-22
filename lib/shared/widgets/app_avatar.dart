import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Round avatar used by the community screens.
///
/// Shows a photo when [imageAsset] or [imageUrl] is given. Otherwise it shows
/// the initials on a soft gradient. Supports an outer ring, a green online
/// dot and a blue verified badge.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.size = 44,
    this.initials = '?',
    this.imageAsset,
    this.imageUrl,
    this.ringColor,
    this.ringWidth = 0,
    this.online = false,
    this.verified = false,
    this.background,
    this.semanticLabel,
  });

  final double size;
  final String initials;
  final String? imageAsset;
  final String? imageUrl;
  final Color? ringColor;
  final double ringWidth;
  final bool online;
  final bool verified;
  final Color? background;
  final String? semanticLabel;

  Widget _photo() {
    if (imageAsset != null) {
      return Image.asset(
        imageAsset!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    final upper = initials.trim().toUpperCase();
    final letters = upper.isEmpty
        ? '?'
        : upper.length <= 2
            ? upper
            : upper.substring(0, 2);
    final base = background ??
        (upper.codeUnitAt(0).isEven ? AppColors.blue : AppColors.violet);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, Color.lerp(base, AppColors.navy, 0.35)!],
        ),
      ),
      child: Text(
        letters,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = ClipOval(
      child: SizedBox(width: size, height: size, child: _photo()),
    );

    final ringed = ringWidth > 0
        ? Container(
            padding: EdgeInsets.all(ringWidth),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: ringColor ?? AppColors.warmRing,
                width: ringWidth,
              ),
            ),
            child: photo,
          )
        : photo;

    return SizedBox(
      width: size + ringWidth * 2,
      height: size + ringWidth * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ringed,
          if (online)
            Positioned(
              right: ringWidth,
              bottom: ringWidth,
              child: Container(
                width: size * 0.26,
                height: size * 0.26,
                decoration: BoxDecoration(
                  color: AppColors.positive,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          if (verified)
            Positioned(
              right: ringWidth - 2,
              bottom: ringWidth - 2,
              child: const VerifiedBadge(),
            ),
        ],
      ),
    );
  }
}

/// Small blue circle with a white check mark.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 15});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.blue,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.check_rounded, size: size * 0.72, color: Colors.white),
    );
  }
}
