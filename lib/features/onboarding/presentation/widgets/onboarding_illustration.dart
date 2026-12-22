import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import 'sound_wave.dart';

/// Maps a domain [OnboardingIllustration] to a visual.
///
/// When the designer delivers artwork, swap the icon for
/// `Image.asset(...)` or a Lottie file here; nothing else needs to change.
class OnboardingIllustrationView extends StatelessWidget {
  const OnboardingIllustrationView({super.key, required this.illustration});

  final OnboardingIllustration illustration;

  IconData get _icon => switch (illustration) {
        OnboardingIllustration.contest => Icons.mic_rounded,
        OnboardingIllustration.aiStudio => Icons.auto_awesome_rounded,
        OnboardingIllustration.rewards => Icons.emoji_events_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width * 0.62;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow rings
            _Ring(size: size, opacity: 0.08),
            _Ring(size: size * 0.78, opacity: 0.14),
            // Core circle
            Container(
              width: size * 0.56,
              height: size * 0.56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.45),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(_icon, size: size * 0.26, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SoundWave(),
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryLight.withValues(alpha: opacity * 3),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}
