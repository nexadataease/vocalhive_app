import 'package:flutter/material.dart';

/// Vocalhive brand colours.
///
/// The "Figma" tokens come from the light "Vocalhive New UI" file.
/// The legacy tokens stay for the old dark onboarding screens.
abstract final class AppColors {
  // ---- Figma light UI ----
  /// Headings and strong text.
  static const Color ink = Color(0xFF0B1F4B);

  /// Body text and field labels.
  static const Color body = Color(0xFF5B6B8C);

  /// Placeholders and muted captions.
  static const Color hint = Color(0xFF98A4BD);

  /// Input borders and dividers.
  static const Color border = Color(0xFFE3E9F7);

  /// Primary brand blue (buttons, links, focus).
  static const Color blue = Color(0xFF1558E8);

  /// Soft blue fill (checkbox, decorative circle).
  static const Color blueSoft = Color(0xFFEDF3FF);

  /// Soft blue-white fill (back button, logo box).
  static const Color mist = Color(0xFFF4F6FC);

  static const Color page = Color(0xFFFFFFFF);
  static const Color white = Colors.white;
  static const Color danger = Color(0xFFF0293A);
  static const Color positive = Color(0xFF00C896);

  // ---- Community frames (Home, Music, Story, Messages) ----
  /// Deep navy used for story screens, live cards and hero headers.
  static const Color navy = Color(0xFF0B1F4B);
  static const Color navyDeep = Color(0xFF081840);

  /// Warm accent for badges, highlights and live buttons.
  static const Color orange = Color(0xFFFF8A1C);
  static const Color amber = Color(0xFFFFB020);

  /// Explore card colours.
  static const Color purple = Color(0xFF6C4CF1);
  static const Color violet = Color(0xFF7B4DFF);
  static const Color green = Color(0xFF10B981);

  /// Soft red for unfollow and live badges.
  static const Color redSoft = Color(0xFFFFE9EC);
  static const Color orangeSoft = Color(0xFFFFF1E6);
  static const Color warmRing = Color(0xFFFF9F1C);

  // ---- Wallet frames ----
  /// Teal transfer tile and soft green / gold fills.
  static const Color teal = Color(0xFF0FA3B1);
  static const Color gold = Color(0xFFF5B51B);
  static const Color goldSoft = Color(0xFFFFF6E0);
  static const Color greenSoft = Color(0xFFE6F8F0);
  static const Color warningSoft = Color(0xFFFFF5E6);

  /// Shadow under primary buttons: rgba(21, 88, 232, 0.25).
  static const Color primaryShadow = Color(0x401558E8);

  /// Splash background: bright blue to deep navy, top-right to bottom-left.
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment(0.9, -0.42),
    end: Alignment(-0.9, 0.42),
    colors: [Color(0xFF2F8BFF), Color(0xFF1558E8), Color(0xFF07143F)],
    stops: [0, 0.5, 1],
  );

  // ---- Legacy dark tokens (old onboarding) ----
  static const Color primary = Color(0xFF0B1F5C); // deep blue
  static const Color primaryLight = Color(0xFF1E3A8A);
  static const Color accent = Color(0xFFFF7A1A); // orange
  static const Color accentLight = Color(0xFFFFA45C);

  static const Color background = Color(0xFF060F2E);
  static const Color surface = Color(0xFF0F1D4A);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB8C1E0);

  static const Color indicatorInactive = Color(0xFF34457A);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, background],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentLight, accent],
  );
}
