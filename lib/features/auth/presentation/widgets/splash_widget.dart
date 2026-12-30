// Shared pieces of Splash 1-7: background, logo, Back, Skip, dots, Next.
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

const splashGold = LinearGradient(
  colors: [Color(0xFFFFC24B), Color(0xFFF59E0B)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
const splashOnGold = Color(0xFF1B1300);
const splashSoftText = Color(0xFFDCE5FF);

/// Inter at an exact Figma size. The bundled font is a variable font, so the
/// weight axis is set explicitly to get the real Medium and Bold.
TextStyle splashText(
  Color color,
  double size, {
  FontWeight weight = FontWeight.w500,
  double height = 1.21,
}) {
  return TextStyle(
    fontFamily: VhTypography.family,
    color: color,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    height: height,
    letterSpacing: 0,
  );
}

class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.firstPage});

  /// In Figma the gradient tilts one way on page 1 and the other on pages 2-7.
  final bool firstPage;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final tilt = firstPage ? -0.105 : 0.105;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: vh.splashGradient,
          begin: Alignment(1.0544, tilt),
          end: Alignment(-1.0544, -tilt),
          stops: const [0, 0.5, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -140,
            top: -180,
            child: _Circle(vh.brandElectric.withValues(alpha: 0.22), 540),
          ),
          Positioned(
            right: -160,
            bottom: -6,
            child: _Circle(vh.brandOrange.withValues(alpha: 0.16), 380),
          ),
          Positioned(
            left: -90,
            bottom: -36,
            child: _Circle(vh.brandGold.withValues(alpha: 0.10), 260),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle(this.color, this.size);
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class SplashLogoTile extends StatelessWidget {
  const SplashLogoTile({
    super.key,
    this.size = 108,
    this.radius = 24,
    this.padding = 0,
  });

  final double size;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/logow.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

class SplashSkipButton extends StatelessWidget {
  const SplashSkipButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          // Grows the 56 x 28 pill to a 44 px high touch target.
          padding: const EdgeInsets.fromLTRB(16, 5, 30, 11),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 28),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: vh.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                'Skip',
                style: splashText(vh.white, 11.5, weight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SplashBackButton extends StatelessWidget {
  const SplashBackButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Back',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 3, 9, 9),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: vh.white.withValues(alpha: 0.16),
            ),
            child: Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: vh.white,
            ),
          ),
        ),
      ),
    );
  }
}

class SplashDots extends StatelessWidget {
  const SplashDots({
    super.key,
    required this.count,
    required this.index,
    required this.onTap,
  });

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: 'Page ${i + 1} of $count',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 7, 4, 7),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == index ? null : vh.white.withValues(alpha: 0.35),
                    gradient: i == index ? splashGold : null,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SplashNextButton extends StatelessWidget {
  const SplashNextButton({
    super.key,
    required this.label,
    required this.onTap,
    this.arrowGap = 7.4,
    this.loading = false,
  });

  final String label;
  final VoidCallback onTap;
  final double arrowGap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 44,
          decoration: BoxDecoration(gradient: splashGold, borderRadius: radius),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Center(
              child: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: splashOnGold,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: splashText(
                            splashOnGold,
                            13.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: arrowGap),
                        const CustomPaint(
                          size: Size.square(14),
                          painter: _ArrowPainter(),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Thin rounded arrow (nav-next-ic), drawn on a 24-unit grid.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = splashOnGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(5, 12)
      ..lineTo(19, 12)
      ..moveTo(13, 6)
      ..lineTo(19, 12)
      ..lineTo(13, 18);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) => false;
}