// 01 · Splash — Figma frame 2:77.
// Gradient deep-blue -> navy, logo tile, wordmark, gold tagline, waveform bars.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }
static const _minSplashTime = Duration(seconds: 20);

Future<void> _boot() async {
  if (_started) return;
  _started = true;

  // Wait for both: the login check and the minimum splash time.
  await Future.wait<void>([
    ref.read(authControllerProvider.notifier).restore(),
    Future<void>.delayed(_minSplashTime),
  ]);

  if (!mounted) return;
  final state = ref.read(authStateProvider);
  final target = state is AuthAuthenticated ? Routes.home : Routes.welcome;
  context.go(target);
}
  // Future<void> _boot() async {
  //   if (_started) return;
  //   _started = true;
  //   await ref.read(authControllerProvider.notifier).restore();
  //   if (!mounted) return;
  //   final state = ref.read(authStateProvider);
  //   final target = state is AuthAuthenticated ? Routes.home : Routes.welcome;
  //   context.go(target);
  // }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: vh.splashGradient,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.5, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: -140,
                top: -180,
                child: _Glow(color: vh.brandElectric.withValues(alpha: 0.55), size: 540),
              ),
              Positioned(
                right: -100,
                top: 470,
                child: _Glow(color: vh.brandOrange.withValues(alpha: 0.45), size: 380),
              ),
              Positioned(
                left: -90,
                top: 620,
                child: _Glow(color: vh.brandGold.withValues(alpha: 0.3), size: 260),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    Image.asset('assets/images/logob.jpeg', width: 60, height: 60,),
                    // const VhLogo(
                    //   size: 108,
                    //   showWordmark: false,
                    //   showTagline: false,
                    //   light: true,
                    // ),
                    const SizedBox(height: 24),
                    Text(
                      'Vocalhive',
                      style: VhTypography.display(vh.white).copyWith(fontSize: 40),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppConfig.appTagline,
                      style: VhTypography.cardTitle(vh.brandGold).copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    const _WaveBars(),
                    const SizedBox(height: 28),
                    Text(
                      'CONNECT • CREATE • COMPETE • EARN',
                      style: VhTypography.badge(
                        vh.white.withValues(alpha: 0.85),
                      ).copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Version ${AppConfig.appVersion}',
                      style: VhTypography.caption(vh.white.withValues(alpha: 0.6)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

/// Waveform bars from frame 2:77 (rectangles 2:89-2:99).
class _WaveBars extends StatelessWidget {
  const _WaveBars();

  static const _heights = <double>[14, 26, 40, 22, 54, 34, 60, 30, 44, 24, 16];
  static const _goldIndex = 5;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < _heights.length; i++)
          Container(
            width: 4,
            height: _heights[i],
            margin: const EdgeInsets.symmetric(horizontal: 4.5),
            decoration: BoxDecoration(
              color: i == _goldIndex ? vh.brandGold : vh.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
