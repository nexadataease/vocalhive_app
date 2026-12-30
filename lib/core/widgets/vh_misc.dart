// Shared widgets: VhProgress, VhWaveform (decorative painter), VhGradientScaffold.
// Figma: 01 · Splash (2:77) waveform bars 2:89-2:99, 05 · Community Home (2:243) header gradient 2:245.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class VhProgress extends StatelessWidget {
  const VhProgress({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.trackColor,
  });

  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      label: 'Progress',
      value: '${(value.clamp(0, 1) * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: value.clamp(0, 1),
          minHeight: height,
          backgroundColor: trackColor ?? vh.bgSurfaceBlue,
          valueColor: AlwaysStoppedAnimation<Color>(color ?? vh.brandBlue),
        ),
      ),
    );
  }
}

/// Decorative waveform built from rounded bars.
class VhWaveform extends StatelessWidget {
  const VhWaveform({
    super.key,
    this.bars = 28,
    this.height = 48,
    this.color,
    this.activeFraction = 1,
    this.seed = 7,
  });

  final int bars;
  final double height;
  final Color? color;
  final double activeFraction;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _WaveformPainter(
          bars: bars,
          color: color ?? vh.brandBlue,
          inactive: vh.border,
          activeFraction: activeFraction,
          seed: seed,
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.bars,
    required this.color,
    required this.inactive,
    required this.activeFraction,
    required this.seed,
  });

  final int bars;
  final Color color;
  final Color inactive;
  final double activeFraction;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars <= 0) return;
    final gap = 3.0;
    final barW = (size.width - gap * (bars - 1)) / bars;
    final activeCount = (bars * activeFraction.clamp(0, 1)).round();
    final rnd = math.Random(seed);
    for (var i = 0; i < bars; i++) {
      final amp = 0.25 + rnd.nextDouble() * 0.75;
      final h = size.height * amp;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          i * (barW + gap),
          (size.height - h) / 2,
          barW,
          h,
        ),
        Radius.circular(barW / 2),
      );
      canvas.drawRRect(rect, Paint()..color = i < activeCount ? color : inactive);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.activeFraction != activeFraction ||
      oldDelegate.bars != bars ||
      oldDelegate.color != color;
}

/// Scaffold body with the Community Home header gradient (frame 2:243).
class VhGradientBackground extends StatelessWidget {
  const VhGradientBackground({
    super.key,
    required this.child,
    this.gradient,
    this.height,
  });

  final Widget child;
  final List<Color>? gradient;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient ?? vh.headerGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.6, 1],
        ),
      ),
      child: child,
    );
  }
}

class VhLoadingDots extends StatelessWidget {
  const VhLoadingDots({super.key, this.count = 3, this.activeIndex = 0});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == activeIndex ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == activeIndex ? vh.brandBlue : vh.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
