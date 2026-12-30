// 02 · Welcome — Figma frame 2:104.
// Brand row, hero photo, badge, headline, subtitle, dots, two buttons.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../widgets/auth_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Image.asset('assets/images/logow.png', width: 20, height: 20,),

          //const VhLogo(size: 34, showTagline: false, tile: false, wordmarkSize: 21),
          const SizedBox(height: 34),
          _Hero(vh: vh),
          const SizedBox(height: 30),
          Text(
            'Welcome to Vocalhive',
            style: VhTypography.h1(vh.textPrimary).copyWith(fontSize: 27),
          ),
          const SizedBox(height: 14),
          Text(
            'Your Community. Your Music. Your Vibe.',
            style: VhTypography.cardTitle(vh.brandBlue).copyWith(fontSize: 14),
          ),
          const SizedBox(height: 10),
          Text(
            'Connect with music lovers, discover amazing creators, create music with AI, join exciting competitions and experience a whole new world of entertainment.',
            style: VhTypography.body(vh.textSecondary),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 6,
                decoration: BoxDecoration(
                  color: vh.brandBlue,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              for (var i = 0; i < 2; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    color: vh.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          VhPrimaryButton(
            label: 'Get Started',
            trailingIcon: Icons.arrow_forward,
            onPressed: () => context.push(Routes.signUp),
          ),
          const SizedBox(height: 12),
          VhSecondaryButton(
            label: 'I Already Have an Account – Log In',
            onPressed: () => context.push(Routes.login),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.vh});
  final VhColors vh;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: vh.bgSurfaceBlue),
            Image.asset(
              'assets/images/welcome-singer.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: vh.groupNavy),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    vh.brandNavyDeep.withValues(alpha: 0.55),
                    vh.brandNavyDeep.withValues(alpha: 0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: vh.brandNavy.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, size: 14, color: vh.brandGold),
                    const SizedBox(width: 4),
                    Text(
                      'Live DJs · AI Music · VR Contests',
                      style: VhTypography.caption(vh.white).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
