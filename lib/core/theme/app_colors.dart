// Colour tokens from Figma variable collection "Design Tokens".
// Light values are captured from Figma. Dark values are defined in flutter.md section 5.1.
import 'package:flutter/material.dart';

class VhColors extends ThemeExtension<VhColors> {
  const VhColors({
    required this.brandBlue,
    required this.brandBlueDark,
    required this.brandElectric,
    required this.brandNavy,
    required this.brandNavyDeep,
    required this.brandOrange,
    required this.brandGold,
    required this.bgBase,
    required this.bgSurface,
    required this.bgSurfaceBlue,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.liveRed,
    required this.successGreen,
    required this.white,
    required this.headerGradient,
    required this.groupNavy,
    required this.groupOrange,
    required this.groupBlue,
    required this.groupGreen,
    required this.storyRing,
    required this.primaryButton,
    required this.composeGradient,
    required this.splashGradient,
    required this.scrim,
  });

  final Color brandBlue;
  final Color brandBlueDark;
  final Color brandElectric;
  final Color brandNavy;
  final Color brandNavyDeep;
  final Color brandOrange;
  final Color brandGold;
  final Color bgBase;
  final Color bgSurface;
  final Color bgSurfaceBlue;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color liveRed;
  final Color successGreen;
  final Color white;

  final List<Color> headerGradient;
  final List<Color> groupNavy;
  final List<Color> groupOrange;
  final List<Color> groupBlue;
  final List<Color> groupGreen;
  final List<Color> storyRing;
  final List<Color> primaryButton;
  final List<Color> composeGradient;
  final List<Color> splashGradient;
  final List<Color> scrim;

  static const light = VhColors(
    brandBlue: Color(0xFF1558E8),
    brandBlueDark: Color(0xFF0B3FB5),
    brandElectric: Color(0xFF2F8BFF),
    brandNavy: Color(0xFF0B1F4B),
    brandNavyDeep: Color(0xFF071431),
    brandOrange: Color(0xFFFF7A00),
    brandGold: Color(0xFFF7B231),
    bgBase: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFF4F6FC),
    bgSurfaceBlue: Color(0xFFEDF3FF),
    border: Color(0xFFE3E9F7),
    textPrimary: Color(0xFF0B1B3F),
    textSecondary: Color(0xFF5B6B8C),
    textMuted: Color(0xFF98A4BD),
    liveRed: Color(0xFFF0293A),
    successGreen: Color(0xFF12B76A),
    white: Color(0xFFFFFFFF),
    headerGradient: [Color(0xFFD9E8FF), Color(0xFFEEF4FF), Color(0xFFFFFFFF)],
    groupNavy: [Color(0xFF0B1F4B), Color(0xFF1558E8)],
    groupOrange: [Color(0xFFFF8A1F), Color(0xFFF25A00)],
    groupBlue: [Color(0xFF1558E8), Color(0xFF2F8BFF)],
    groupGreen: [Color(0xFF12B76A), Color(0xFF0B7A4B)],
    storyRing: [Color(0xFFFF7A00), Color(0xFF1558E8)],
    primaryButton: [Color(0xFF1558E8), Color(0xFF0B3FB5)],
    composeGradient: [Color(0xFF1558E8), Color(0xFFFF7A00)],
    splashGradient: [Color(0xFF2F8BFF), Color(0xFF1558E8), Color(0xFF071431)],
    scrim: [Color(0x00000000), Color(0xCC071431)],
  );

  static const dark = VhColors(
    brandBlue: Color(0xFF2F8BFF),
    brandBlueDark: Color(0xFF1558E8),
    brandElectric: Color(0xFF5AA5FF),
    brandNavy: Color(0xFF0B1F4B),
    brandNavyDeep: Color(0xFF050D24),
    brandOrange: Color(0xFFFF8A1F),
    brandGold: Color(0xFFF7B231),
    bgBase: Color(0xFF0A1836),
    bgSurface: Color(0xFF0F2148),
    bgSurfaceBlue: Color(0xFF132A5C),
    border: Color(0xFF1E3566),
    textPrimary: Color(0xFFF2F6FF),
    textSecondary: Color(0xFFA9B9DA),
    textMuted: Color(0xFF7386B0),
    liveRed: Color(0xFFFF4757),
    successGreen: Color(0xFF22C55E),
    white: Color(0xFFFFFFFF),
    headerGradient: [Color(0xFF12306B), Color(0xFF0B1F4B), Color(0xFF0A1836)],
    groupNavy: [Color(0xFF0B1F4B), Color(0xFF1558E8)],
    groupOrange: [Color(0xFFFF8A1F), Color(0xFFF25A00)],
    groupBlue: [Color(0xFF1558E8), Color(0xFF2F8BFF)],
    groupGreen: [Color(0xFF12B76A), Color(0xFF0B7A4B)],
    storyRing: [Color(0xFFFF8A1F), Color(0xFF2F8BFF)],
    primaryButton: [Color(0xFF2F8BFF), Color(0xFF1558E8)],
    composeGradient: [Color(0xFF2F8BFF), Color(0xFFFF8A1F)],
    splashGradient: [Color(0xFF2F8BFF), Color(0xFF1558E8), Color(0xFF050D24)],
    scrim: [Color(0x00000000), Color(0xCC050D24)],
  );

  /// Navy scaffold background in dark mode, light surface in light mode.
  Color get scaffold => bgSurface;

  @override
  VhColors copyWith({
    Color? brandBlue,
    Color? brandBlueDark,
    Color? brandElectric,
    Color? brandNavy,
    Color? brandNavyDeep,
    Color? brandOrange,
    Color? brandGold,
    Color? bgBase,
    Color? bgSurface,
    Color? bgSurfaceBlue,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? liveRed,
    Color? successGreen,
    Color? white,
  }) {
    return VhColors(
      brandBlue: brandBlue ?? this.brandBlue,
      brandBlueDark: brandBlueDark ?? this.brandBlueDark,
      brandElectric: brandElectric ?? this.brandElectric,
      brandNavy: brandNavy ?? this.brandNavy,
      brandNavyDeep: brandNavyDeep ?? this.brandNavyDeep,
      brandOrange: brandOrange ?? this.brandOrange,
      brandGold: brandGold ?? this.brandGold,
      bgBase: bgBase ?? this.bgBase,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceBlue: bgSurfaceBlue ?? this.bgSurfaceBlue,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      liveRed: liveRed ?? this.liveRed,
      successGreen: successGreen ?? this.successGreen,
      white: white ?? this.white,
      headerGradient: headerGradient,
      groupNavy: groupNavy,
      groupOrange: groupOrange,
      groupBlue: groupBlue,
      groupGreen: groupGreen,
      storyRing: storyRing,
      primaryButton: primaryButton,
      composeGradient: composeGradient,
      splashGradient: splashGradient,
      scrim: scrim,
    );
  }

  @override
  VhColors lerp(ThemeExtension<VhColors>? other, double t) {
    if (other is! VhColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    List<Color> l(List<Color> a, List<Color> b) => [
          for (var i = 0; i < a.length; i++)
            Color.lerp(a[i], b[i % b.length], t) ?? a[i],
        ];
    return VhColors(
      brandBlue: c(brandBlue, other.brandBlue),
      brandBlueDark: c(brandBlueDark, other.brandBlueDark),
      brandElectric: c(brandElectric, other.brandElectric),
      brandNavy: c(brandNavy, other.brandNavy),
      brandNavyDeep: c(brandNavyDeep, other.brandNavyDeep),
      brandOrange: c(brandOrange, other.brandOrange),
      brandGold: c(brandGold, other.brandGold),
      bgBase: c(bgBase, other.bgBase),
      bgSurface: c(bgSurface, other.bgSurface),
      bgSurfaceBlue: c(bgSurfaceBlue, other.bgSurfaceBlue),
      border: c(border, other.border),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textMuted: c(textMuted, other.textMuted),
      liveRed: c(liveRed, other.liveRed),
      successGreen: c(successGreen, other.successGreen),
      white: c(white, other.white),
      headerGradient: l(headerGradient, other.headerGradient),
      groupNavy: l(groupNavy, other.groupNavy),
      groupOrange: l(groupOrange, other.groupOrange),
      groupBlue: l(groupBlue, other.groupBlue),
      groupGreen: l(groupGreen, other.groupGreen),
      storyRing: l(storyRing, other.storyRing),
      primaryButton: l(primaryButton, other.primaryButton),
      composeGradient: l(composeGradient, other.composeGradient),
      splashGradient: l(splashGradient, other.splashGradient),
      scrim: l(scrim, other.scrim),
    );
  }
}

/// Shorthand: `context.vh` returns the active [VhColors].
extension VhColorsContext on BuildContext {
  VhColors get vh => Theme.of(this).extension<VhColors>() ?? VhColors.light;
  ColorScheme get cs => Theme.of(this).colorScheme;
}
