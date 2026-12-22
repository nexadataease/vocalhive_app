import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// White screen with the soft blue circle at the top-right corner.
class ScreenBackground extends StatelessWidget {
  const ScreenBackground({
    super.key,
    required this.child,
    this.circleSize = 320,
    this.circleTop = -150,
    this.circleRight = -180,
    this.circleOpacity = 0.85,
  });

  final Widget child;
  final double circleSize;
  final double circleTop;
  final double circleRight;
  final double circleOpacity;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.page,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            top: circleTop,
            right: circleRight,
            child: IgnorePointer(
              child: Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: AppColors.blueSoft.withValues(alpha: circleOpacity),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
