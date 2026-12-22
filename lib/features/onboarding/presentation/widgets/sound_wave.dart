import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Animated equaliser bars. Pure Flutter, no image assets needed.
class SoundWave extends StatefulWidget {
  const SoundWave({
    super.key,
    this.barCount = 9,
    this.height = 48,
    this.color = AppColors.accent,
    this.accentIndex,
    this.accentColor = AppColors.accent,
    this.barWidth = 3,
  });

  final int barCount;
  final double height;
  final Color color;

  /// One bar shows [accentColor] instead of [color]. `null` uses [color].
  final int? accentIndex;
  final Color accentColor;
  final double barWidth;

  @override
  State<SoundWave> createState() => _SoundWaveState();
}

class _SoundWaveState extends State<SoundWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              final phase = _controller.value * 2 * math.pi + i * 0.7;
              final factor = 0.25 + 0.75 * ((math.sin(phase) + 1) / 2);
              final isAccent = widget.accentIndex == i;
              final base = isAccent ? widget.accentColor : widget.color;
              return Container(
                width: widget.barWidth,
                height: widget.height * factor,
                margin: EdgeInsets.symmetric(horizontal: widget.barWidth * 0.75),
                decoration: BoxDecoration(
                  color: isAccent
                      ? base
                      : base.withValues(alpha: 0.55 + 0.45 * factor),
                  borderRadius: BorderRadius.circular(widget.barWidth),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
