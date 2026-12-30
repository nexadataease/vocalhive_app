// Typography: Inter variable (400-800) + Kaushan Script accent.
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

class VhTypography {
  static const String family = 'Inter';
  static const String scriptFamily = 'KaushanScript';

  static TextStyle _style(
    Color color, {
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle display(Color c) =>
      _style(c, size: VhTextSizes.display, weight: FontWeight.w800, height: 1.15);
  static TextStyle h1(Color c) =>
      _style(c, size: VhTextSizes.h1, weight: FontWeight.w700, height: 32 / 26);
  static TextStyle h2(Color c) =>
      _style(c, size: VhTextSizes.h2, weight: FontWeight.w700, height: 1.25);
  static TextStyle title(Color c) =>
      _style(c, size: VhTextSizes.title, weight: FontWeight.w700, height: 1.3);
  static TextStyle cardTitle(Color c) =>
      _style(c, size: VhTextSizes.cardTitle, weight: FontWeight.w600, height: 1.3);
  static TextStyle body(Color c) =>
      _style(c, size: VhTextSizes.body, weight: FontWeight.w400, height: 1.45);
  static TextStyle bodyStrong(Color c) =>
      _style(c, size: VhTextSizes.body, weight: FontWeight.w600, height: 1.4);
  static TextStyle label(Color c) =>
      _style(c, size: VhTextSizes.label, weight: FontWeight.w500, height: 1.35);
  static TextStyle caption(Color c) =>
      _style(c, size: VhTextSizes.caption, weight: FontWeight.w400, height: 1.35);
  static TextStyle badge(Color c) =>
      _style(c, size: VhTextSizes.badge, weight: FontWeight.w700, height: 1.3);
  static TextStyle script(Color c) => TextStyle(
        fontFamily: scriptFamily,
        fontSize: 22,
        color: c,
        height: 1.1,
      );

  static TextTheme textTheme(VhColors c) {
    return TextTheme(
      displayLarge: display(c.textPrimary),
      displayMedium: h1(c.textPrimary),
      displaySmall: h2(c.textPrimary),
      headlineLarge: h1(c.textPrimary),
      headlineMedium: h2(c.textPrimary),
      headlineSmall: title(c.textPrimary),
      titleLarge: title(c.textPrimary),
      titleMedium: cardTitle(c.textPrimary),
      titleSmall: cardTitle(c.textPrimary),
      bodyLarge: body(c.textPrimary),
      bodyMedium: body(c.textPrimary),
      bodySmall: caption(c.textSecondary),
      labelLarge: _style(c.textPrimary, size: 14, weight: FontWeight.w600),
      labelMedium: label(c.textPrimary),
      labelSmall: badge(c.textSecondary),
    );
  }
}
