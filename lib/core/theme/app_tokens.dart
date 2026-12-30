// Design tokens from Figma "Design Tokens" collection (see flutter.md section 5.2).
import 'package:flutter/widgets.dart';

class VhRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double sheet = 26;
  static const double pill = 999;
}

class VhSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screenH = 16;
  static const double cardPad = 16;
  static const double cardGap = 12;
}

class VhSizes {
  static const double designWidth = 390;
  static const double maxContentWidth = 480;
  static const double minTouch = 44;
  static const double buttonHeight = 56;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double avatarSm = 32;
  static const double avatarMd = 44;
  static const double avatarLg = 60;
}

class VhDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 450);
}

class VhTextSizes {
  static const double badge = 11;
  static const double caption = 12;
  static const double label = 13;
  static const double body = 14;
  static const double cardTitle = 16;
  static const double title = 18;
  static const double h2 = 20;
  static const double screenTitle = 24;
  static const double h1 = 26;
  static const double display = 34;
}

/// Convenience access to the theme extension without repeating imports.
extension VhBuildContext on BuildContext {
  TextScaler get clampedTextScaler => MediaQuery.textScalerOf(this);
}
