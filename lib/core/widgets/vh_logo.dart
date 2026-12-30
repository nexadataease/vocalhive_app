// Shared widget: VhLogo (hexagon mic logo + wordmark + tagline).
// Figma: 01 · Splash (2:77) logo tile 2:81, 02 · Welcome (2:104) brand row 2:106.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class VhLogo extends StatelessWidget {
  const VhLogo({
    super.key,
    this.size = 108,
    this.showWordmark = true,
    this.showTagline = true,
    this.light = false,
    this.tile = true,
    this.wordmarkSize = 21,
  });

  final double size;
  final bool showWordmark;
  final bool showTagline;
  final bool light;
  final bool tile;
  final double wordmarkSize;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final logo = CustomPaint(
      size: Size.square(size),
      painter: _HexMicPainter(
        tileColor: tile ? vh.white : vh.white.withValues(alpha: 0),
        hexStart: vh.brandBlue,
        hexEnd: vh.brandNavy,
        accent: vh.brandOrange,
      ),
    );
    if (!showWordmark && !showTagline) return logo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        SizedBox(width: size * 0.14),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showWordmark)
              Text(
                'Vocalhive',
                style: VhTypography.title(
                  light ? vh.white : vh.brandBlue,
                ).copyWith(fontSize: wordmarkSize, fontWeight: FontWeight.w800),
              ),
            if (showTagline)
              Text(
                '…unmute the future',
                style: VhTypography.caption(
                  light ? vh.brandGold : vh.textSecondary,
                ).copyWith(fontSize: size * 0.13),
              ),
          ],
        ),
      ],
    );
  }
}

class _HexMicPainter extends CustomPainter {
  _HexMicPainter({
    required this.tileColor,
    required this.hexStart,
    required this.hexEnd,
    required this.accent,
  });

  final Color tileColor;
  final Color hexStart;
  final Color hexEnd;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    final center = Offset(side / 2, side / 2);

    if (tileColor.a > 0) {
      final rr = RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(side * 0.22),
      );
      canvas.drawRRect(rr, Paint()..color = tileColor);
    }

    final radius = side * 0.33;
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (i * 60 - 30) * math.pi / 180;
      final p = center + Offset(radius * math.cos(angle), radius * math.sin(angle));
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();

    final hexPaint = Paint()
      ..shader = LinearGradient(
        colors: [hexStart, hexEnd],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawPath(hex, hexPaint);

    // Microphone capsule.
    final micW = side * 0.15;
    final micH = side * 0.27;
    final micRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center.translate(0, -side * 0.055),
        width: micW,
        height: micH,
      ),
      Radius.circular(micW),
    );
    canvas.drawRRect(micRect, Paint()..color = Colors.white);

    // Mic cradle arc, stem and base.
    final arcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.045
      ..strokeCap = StrokeCap.round;
    final arcRect = Rect.fromCircle(
      center: center.translate(0, -side * 0.03),
      radius: side * 0.15,
    );
    canvas.drawArc(arcRect, 0.15, math.pi - 0.3, false, arcPaint);
    canvas.drawLine(
      center.translate(0, side * 0.12),
      center.translate(0, side * 0.2),
      arcPaint,
    );
    canvas.drawLine(
      center.translate(-side * 0.07, side * 0.2),
      center.translate(side * 0.07, side * 0.2),
      arcPaint,
    );
    // Accent dot.
    canvas.drawCircle(
      center.translate(side * 0.23, -side * 0.2),
      side * 0.035,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _HexMicPainter oldDelegate) =>
      oldDelegate.tileColor != tileColor ||
      oldDelegate.hexStart != hexStart ||
      oldDelegate.hexEnd != hexEnd ||
      oldDelegate.accent != accent;
}
