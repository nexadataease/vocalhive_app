import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../onboarding/presentation/widgets/sound_wave.dart';
import '../cubit/splash_cubit.dart';

/// Figma frame "01 · Splash".
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashCubit>()..init(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          switch (state) {
            case SplashState.showOnboarding:
              context.go(AppRoutes.welcome);
            case SplashState.showAuth:
              context.go(AppRoutes.login);
            case SplashState.showHome:
              context.go(AppRoutes.home);
            case SplashState.loading:
              break;
          }
        },
        child: const _SplashView(),
      ),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.splashGradient),
            ),
          ),
          // Decorative circles from the Figma frame.
          const Positioned(
            left: -140,
            top: -180,
            child: _GlowCircle(size: 540, color: Color(0xFF2F8BFF)),
          ),
          const Positioned(
            right: -160,
            top: 470,
            child: _GlowCircle(size: 380, color: Color(0xFFFF7A00)),
          ),
          const Positioned(
            left: -90,
            bottom: -36,
            child: _GlowCircle(size: 260, color: Color(0xFF1558E8)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 150),
                  const Center(child: AppLogo(size: 84)),
                  const SizedBox(height: 28),
                  const Text(
                    'Vocalhive',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '…unmute the future',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentLight,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(),
                  const Center(
                    child: SoundWave(
                      barCount: 13,
                      height: 38,
                      color: Colors.white,
                      accentIndex: 4,
                      accentColor: AppColors.accent,
                      barWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 46),
                  const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SplashDot(opacity: 1),
                        SizedBox(width: 8),
                        _SplashDot(opacity: 0.5),
                        SizedBox(width: 8),
                        _SplashDot(opacity: 0.5),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Center(
                    child: Text(
                      'CONNECT  •  CREATE  •  COMPETE  •  EARN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.3,
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _SplashDot extends StatelessWidget {
  const _SplashDot({required this.opacity});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}
