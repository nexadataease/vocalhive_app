// Illustrations for Splash 2-7 (Figma "illus-card", 326 x 214 at x 32, y 216).
// Every x / y below is the exact position on the 390 x 844 Figma frame.
import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

enum SplashArt { community, create, entertainment, wallet, studio, contest }

class SplashIllustration extends StatelessWidget {
  const SplashIllustration(this.art, {super.key});
  final SplashArt art;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 326 / 214,
        child: FittedBox(
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              width: 326,
              height: 214,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: _line),
                  gradient: _diag(
                    const Color(0xFF0A1A47),
                    const Color(0xFF2547B8),
                    aspect: 326 / 214,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: switch (art) {
                    SplashArt.community => _community(),
                    SplashArt.create => _create(),
                    SplashArt.entertainment => _entertainment(),
                    SplashArt.wallet => _wallet(),
                    SplashArt.studio => _studio(),
                    SplashArt.contest => _contest(),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Pages

List<Widget> _community() => [
      _box(54, 242, 124, 158, color: _white, r: 20),
      _box(88, 258, 58, 58, gradient: _diag(_purple, _blueSoft)),
      _glyph(104, 274, 26, _Glyph.person, _white),
      _box(131, 300, 14, 14, color: _green, border: _white, borderWidth: 2),
      _box(77, 330, 78, 9, color: _name),
      _box(92, 345, 48, 7, color: _role),
      _box(73, 360, 42, 16, color: _blueTint),
      _text(81, 362.5, 'Music', 7.7, _blue),
      _box(120, 360, 44, 16, color: _orangeTint),
      _text(126.5, 362.5, 'Creator', 7.6, _brown),
      _box(70, 384, 92, 24, gradient: _gold),
      _text(95.8, 389.5, '+ Follow', 8.5, _onGold),
      _box(196, 234, 116, 36, color: _white, r: 14),
      _text(207, 244.5, 'Hey! Love your sound', 8.6, _ink, w: 600),
      _box(228, 278, 102, 32, gradient: _gold, r: 14),
      _text(237, 287.5, 'Join our community!', 8.4, _onGold),
      _box(162, 242, 26, 26, color: _pink),
      _icon(169, 249, 12, Icons.favorite, _white),
      _box(206, 326, 122, 94, color: _white, r: 18),
      _text(217, 336, 'Creators Hub', 10.2, _ink),
      _box(216, 352, 24, 24, color: _blueSoft, border: _white, borderWidth: 1.5),
      _glyph(221, 357, 14, _Glyph.person, _white),
      _box(233, 352, 24, 24, color: _purple, border: _white, borderWidth: 1.5),
      _glyph(238, 357, 14, _Glyph.person, _white),
      _box(250, 352, 24, 24, color: _amber, border: _white, borderWidth: 1.5),
      _glyph(255, 357, 14, _Glyph.person, _white),
      _box(270, 352, 24, 24, color: _blueTint),
      _text(274, 359.5, '+9k', 7.2, _blue),
      _text(217, 384, '12.4k members', 8, _grey, w: 500),
      _box(217, 398, 46, 15, color: _greenTint),
      _text(223, 400.75, 'Active now', 6.8, _greenDark),
      _glyph(52, 222, 14, _Glyph.sparkle, _goldTop),
      _icon(334, 238, 12, Icons.star_rounded, _white),
      _box(330, 330, 8, 8, color: _dot),
      _box(48, 400, 34, 34, color: _glass),
      _icon(58, 410, 14, Icons.people_rounded, _white),
    ];

List<Widget> _create() => [
      _box(50, 238, 148, 164, color: _white, r: 20),
      _box(60, 248, 128, 84, gradient: _diag(_violet, _blue, aspect: 128 / 84), r: 14),
      _box(106, 272, 36, 36, color: _whiteSoft),
      _icon(115.5, 281.5, 17, Icons.play_arrow_rounded, _blue),
      _box(148, 307, 36, 15, color: _pillDark),
      _text(154, 310.6, '0:30', 7.3, _white),
      _text(62, 338, 'Neon Nights', 10.6, _ink),
      _text(62, 353, 'Official Visual', 7.5, _grey, w: 500),
      _eq(62, 377, 22, 5.565, 3.1, 18, _blue),
      _box(204, 230, 124, 84, color: _white, r: 16),
      _box(214, 240, 40, 40, gradient: _diag(_red, _amber), r: 10),
      _glyph(224, 250, 20, _Glyph.notes, _white),
      _text(262, 242, 'Recording', 9.2, _ink),
      _text(262, 256, 'Track 03 · 2:48', 7, _grey, w: 500),
      _eq(262, 279, 12, 4.667, 2.6, 14, _blue),
      _box(210, 322, 122, 90, color: _white, r: 16),
      _box(220, 332, 18, 18, gradient: _diag(_blueSoft, _purple)),
      _glyph(224, 336, 10, _Glyph.person, _white),
      _text(244, 334.5, 'Maya K.', 8.1, _ink),
      _box(220, 355, 102, 38, gradient: _diag(_purple, _sky, aspect: 102 / 38), r: 10),
      _icon(222, 400, 9.4, Icons.favorite, _redSoft),
      _text(236, 400, '2.4k', 7.7, _grey, w: 600),
      _icon(308.5, 399.5, 10, Icons.share, _greySoft),
      _box(46, 390, 36, 36, gradient: _gold),
      _icon(57.5, 401.5, 13, Icons.edit, _onGold),
      _glyph(336, 238, 15, _Glyph.sparkle, _goldTop),
      _glyph(66, 220, 14, _Glyph.notes, _white),
      _box(336, 342, 8, 8, color: _dot),
    ];

List<Widget> _entertainment() => [
      _box(46, 238, 162, 164, color: _white, r: 20),
      _box(58, 250, 58, 58, color: _navy),
      _box(65, 257, 44, 44, color: _navySoft),
      _box(75, 267, 24, 24, gradient: _gold),
      _box(84, 276, 6, 6, color: _white),
      _box(140, 250, 58, 58, color: _navy),
      _box(147, 257, 44, 44, color: _indigo),
      _box(157, 267, 24, 24, gradient: _diag(_blueSoft, _cyan)),
      _box(166, 276, 6, 6, color: _white),
      _box(62, 322, 4, 24, color: _track),
      _box(58, 328, 12, 6, gradient: _gold),
      _box(78, 322, 4, 24, color: _track),
      _box(74, 332, 12, 6, gradient: _gold),
      _box(94, 322, 4, 24, color: _track),
      _box(90, 336, 12, 6, gradient: _gold),
      _box(116, 322, 78, 4, color: _track),
      _box(140, 316, 14, 8, gradient: _blueFade),
      _text(118, 332, 'Mixhive Deck', 7.4, _grey, w: 600),
      _eq(58, 374, 24, 5.774, 3.2, 20, _blue),
      _box(218, 232, 120, 88, color: _white, r: 16),
      _box(228, 242, 44, 44, gradient: _diag(_pink, _violet)),
      _icon(239, 253, 22, Icons.headphones_rounded, _white),
      _text(280, 244, 'Live DJ Set', 9.4, _ink),
      _text(280, 258, 'Mixhive', 8, _grey, w: 500),
      _box(280, 272, 48, 17, color: _redTint),
      _box(286, 277.5, 6, 6, color: _redSoft),
      _text(295, 275.4, 'LIVE', 7.3, _redDark),
      _box(224, 332, 112, 84, gradient: _night, r: 16, border: _line),
      _text(236, 342, 'Now playing', 7.4, _pale, w: 500),
      _text(236, 354, 'Midnight Set', 10.2, _white),
      _eq(236, 383, 20, 4.5, 2.5, 20, _white),
      _box(46, 392, 36, 36, color: _navy),
      _box(56, 402, 16, 16, gradient: _gold),
      _glyph(338, 236, 15, _Glyph.sparkle, _goldTop),
      _glyph(60, 220, 14, _Glyph.notes, _white),
      _icon(336, 404, 14, Icons.bolt, _goldTop),
    ];

List<Widget> _wallet() => [
      _box(48, 236, 152, 162, color: _white, r: 20),
      _text(60, 248, 'V-Coin Wallet', 8.8, _grey, w: 500),
      _text(60, 262, '12,500', 24.5, _ink),
      _box(160, 248, 28, 28, gradient: _gold),
      _box(168, 256, 12, 12, color: _coin),
      _box(64, 372, 12, 14, color: _bar, r: 4),
      _box(82, 362, 12, 24, color: _bar, r: 4),
      _box(100, 366, 12, 20, color: _bar, r: 4),
      _box(118, 354, 12, 32, color: _bar, r: 4),
      _box(136, 342, 12, 44, gradient: _gold, r: 4),
      _box(154, 336, 38, 17, color: _greenTint),
      _text(160, 339.6, '+24%', 7.1, _greenDark),
      _box(216, 230, 122, 92, color: _white, r: 16),
      _box(226, 240, 46, 46, gradient: _diag(_rose, _pink)),
      _glyph(238.5, 252.5, 21, _Glyph.gift, _white),
      _text(280, 244, 'Gift Received', 8.7, _ink),
      _text(280, 258, '+ 250 V-Coins', 8.1, _orange),
      _text(280, 272, 'from Ada', 7.2, _grey, w: 500),
      _box(212, 334, 124, 86, color: _white, r: 16),
      _text(224, 344, 'Creator Earnings', 7.9, _grey, w: 500),
      _text(224, 357, '48,500', 18.2, _ink),
      _text(224, 388, 'V-Coins this week', 7.2, _grey, w: 500),
      _box(294, 342, 34, 16, color: _greenTint),
      _text(300, 345.2, '+18%', 6.8, _greenDark),
      _box(46, 396, 38, 38, gradient: _gold),
      _box(58, 408, 14, 14, color: _coin),
      _box(88, 412, 24, 24, color: _coinPale, border: _amber),
      _glyph(338, 238, 15, _Glyph.sparkle, _goldTop),
      _icon(60, 222, 14, Icons.signal_cellular_alt_rounded, _white),
    ];

List<Widget> _studio() => [
      _box(52, 236, 150, 168, color: _white, r: 20),
      _box(62, 246, 28, 28, gradient: _diag(_blueSoft, _purple), r: 8),
      _glyph(69, 253, 14, _Glyph.sparkle, _white),
      _text(96, 247.5, 'AI Songwriter', 9.6, _ink),
      _text(96, 262, 'Lyrics · Melody · Beat', 6.8, _grey, w: 500),
      _box(62, 282, 130, 44, color: _blueTint, r: 10),
      _text(70, 288, 'City lights, I hear the crowd,', 6.9, _slate, w: 500),
      _text(70, 299.5, 'turn the silence into sound.', 6.9, _slate, w: 500),
      _eq(62, 347, 22, 5.933, 3.2, 18, _blue),
      _box(62, 368, 82, 24, gradient: _gold),
      _glyph(70, 375, 10, _Glyph.sparkle, _onGold),
      _text(83, 375.5, 'Generate', 8.4, _onGold),
      _box(150, 370, 42, 20, color: _blueTint),
      _text(158.5, 375.2, 'Studio', 7.2, _blue),
      _box(208, 230, 126, 86, color: _white, r: 16),
      _box(218, 240, 40, 40, gradient: _diag(_violet, _pink)),
      _icon(229, 251, 18, Icons.mic, _white),
      _text(266, 241, 'My Voice', 9.4, _ink),
      _text(266, 255, 'Voice model', 7, _grey, w: 500),
      _box(266, 270, 54, 17, color: _greenTint),
      _text(273, 273.6, 'Ready · AI', 6.8, _greenDark),
      _box(212, 328, 122, 88, gradient: _night, r: 16, border: _line),
      _text(224, 338, 'Beat Studio', 7.4, _pale, w: 500),
      _text(224, 350, 'Afrobeats', 9.9, _white),
      _text(224, 363.5, '104 BPM · 4 bars', 6.8, _pale, w: 500),
      _eq(224, 385, 20, 4.5, 2.5, 20, _white),
      _box(46, 394, 36, 36, gradient: _gold),
      _glyph(56, 404, 16, _Glyph.sliders, _onGold),
      _glyph(338, 236, 15, _Glyph.sparkle, _goldTop),
      _glyph(60, 220, 14, _Glyph.notes, _white),
      _box(340, 420, 8, 8, color: _dot),
    ];

List<Widget> _contest() => [
      _box(48, 236, 152, 166, color: _white, r: 20),
      _clip(58, 246, 132, 78, 14, [
        _box(58, 246, 132, 78, gradient: _diag(_violet, _blue, aspect: 132 / 78), r: 0),
        _box(72, 262, 68, 68, color: _bokeh),
        _box(114, 246, 78, 78, color: _bokeh),
      ]),
      _box(104, 265, 40, 40, color: _whiteSoft),
      _icon(115, 276, 18, Icons.mic, _blue),
      _box(64, 254, 54, 15, color: _pillDark),
      _text(70.5, 257.8, 'STAGE 2/8', 6.7, _goldTop),
      _text(60, 332, 'Season 1 Auditions', 9.7, _ink),
      _text(60, 346, 'Vocalhive VR Music Contest', 6.8, _grey, w: 500),
      _box(60, 361, 128, 6, color: _track),
      _box(60, 361, 34, 6, gradient: _gold),
      _icon(60.8, 374.8, 9.4, Icons.favorite, _redSoft),
      _text(75, 375.5, '48,210 votes', 7.7, _grey, w: 600),
      _box(210, 232, 124, 86, color: _white, r: 16),
      _text(220, 242, 'Judges\' score', 7.3, _grey, w: 500),
      _text(220, 254, '9.4', 20, _ink),
      _icon(268, 262, 10, Icons.star_rounded, _amber),
      _icon(279, 262, 10, Icons.star_rounded, _amber),
      _icon(290, 262, 10, Icons.star_rounded, _amber),
      _icon(301, 262, 10, Icons.star_rounded, _amber),
      _icon(312, 262, 10, Icons.star_rounded, _amber),
      _box(220, 288, 18, 18, color: _blueSoft, border: _white, borderWidth: 1.5),
      _glyph(224, 292, 10, _Glyph.person, _white),
      _box(237, 288, 18, 18, color: _violet, border: _white, borderWidth: 1.5),
      _glyph(241, 292, 10, _Glyph.person, _white),
      _box(254, 288, 18, 18, color: _amber, border: _white, borderWidth: 1.5),
      _glyph(258, 292, 10, _Glyph.person, _white),
      _text(278, 291.5, '5 judges', 6.8, _grey, w: 500),
      _box(214, 328, 120, 88, gradient: _night, r: 16, border: _line),
      _text(226, 338, 'Leaderboard', 7.3, _pale, w: 500),
      _glyph(226, 351, 12, _Glyph.crown, _goldTop),
      _text(242, 351.5, '#1 · Maya K.', 8.9, _white),
      _text(242, 365, '2,480 votes', 7, _pale, w: 500),
      _box(226, 382, 96, 5, color: _trackDark),
      _box(226, 382, 66, 5, gradient: _gold),
      _box(46, 396, 36, 36, gradient: _gold),
      _icon(56.5, 406.5, 15, Icons.emoji_events, _onGold),
      _glyph(340, 236, 15, _Glyph.sparkle, _goldTop),
      _icon(60, 220, 13, Icons.star_rounded, _white),
      _box(340, 336, 8, 8, color: _dot),
    ];

// ----------------------------------------------------------------- Colours

const _white = Color(0xFFFFFFFF);
const _whiteSoft = Color(0xF0FFFFFF);
const _ink = Color(0xFF101B3E);
const _name = Color(0xFF1B2559);
const _role = Color(0xFFB8C4DC);
const _slate = Color(0xFF3A4A72);
const _grey = Color(0xFF5B6785);
const _greySoft = Color(0xFF8A94B3);
const _pale = Color(0xFFBFD2FF);
const _line = Color(0xFF7FA6FF);
const _dot = Color(0xFF87B8F4);
const _glass = Color(0x29FFFFFF);
const _bokeh = Color(0x1AFFFFFF);
const _pillDark = Color(0xD90B1033);
const _navy = Color(0xFF0B1F4B);
const _navySoft = Color(0xFF1B3566);
const _indigo = Color(0xFF1E3A8A);
const _blue = Color(0xFF1B57D0);
const _blueSoft = Color(0xFF3B82F6);
const _blueTint = Color(0xFFEEF3FF);
const _sky = Color(0xFF0EA5E9);
const _cyan = Color(0xFF22D3EE);
const _purple = Color(0xFF6D3EE8);
const _violet = Color(0xFF7C3AED);
const _pink = Color(0xFFEC4899);
const _rose = Color(0xFFF43F5E);
const _red = Color(0xFFEF4444);
const _redSoft = Color(0xFFEF4444);
const _redDark = Color(0xFFDC2626);
const _redTint = Color(0xFFFDECEC);
const _green = Color(0xFF22C55E);
const _greenDark = Color(0xFF0B815A);
const _greenTint = Color(0xFFE7F7EF);
const _amber = Color(0xFFF59E0B);
const _orange = Color(0xFFD97706);
const _orangeTint = Color(0xFFFFF4E5);
const _brown = Color(0xFFB45309);
const _coin = Color(0xFF5B3400);
const _coinPale = Color(0xFFFDE68A);
const _bar = Color(0xFFC7D5F5);
const _track = Color(0xFFE5E9F5);
const _trackDark = Color(0x33FFFFFF);
const _goldTop = Color(0xFFFFC24B);
const _eqGold = Color(0xFFFFB020);
const _onGold = Color(0xFF1B1300);

final _gold = _vertical(_goldTop, _amber);
final _blueFade = _vertical(_blueSoft, _blue);
final _night = _diag(_navy, const Color(0xFF1E40AF), aspect: 4 / 3);

LinearGradient _vertical(Color top, Color bottom) => LinearGradient(
      colors: [top, bottom],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

/// Figma's bottom-left to top-right fill. Pass the box's width / height as
/// [aspect] so the colour bands follow the box's own diagonal.
LinearGradient _diag(Color from, Color to, {double aspect = 1}) {
  final square = aspect * aspect;
  final x = 1.54 / (1 + square);
  final y = 1.54 * square / (1 + square);
  return LinearGradient(
    colors: [from, to],
    begin: Alignment(-x, y),
    end: Alignment(x, -y),
  );
}

// ----------------------------------------------------------------- Helpers

const _originX = 32.0;
const _originY = 216.0;

Widget _at(double x, double y, Widget child, {double? w, double? h}) =>
    Positioned(
      left: x - _originX,
      top: y - _originY,
      width: w,
      height: h,
      child: child,
    );

/// Rounded box. With the default radius it is a pill or a circle.
Widget _box(
  double x,
  double y,
  double w,
  double h, {
  Color? color,
  Gradient? gradient,
  double? r,
  Color? border,
  double borderWidth = 1,
}) =>
    _at(
      x,
      y,
      w: w,
      h: h,
      DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: BorderRadius.circular(r ?? h / 2),
          border: border == null
              ? null
              : Border.all(color: border, width: borderWidth),
        ),
      ),
    );

Widget _text(
  double x,
  double y,
  String text,
  double size,
  Color color, {
  int w = 700,
}) =>
    _at(
      x,
      y,
      Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontFamily: VhTypography.family,
          fontSize: size,
          fontWeight: FontWeight.values[w ~/ 100 - 1],
          fontVariations: [FontVariation('wght', w.toDouble())],
          color: color,
          height: 1.21,
          letterSpacing: 0,
        ),
      ),
    );

Widget _icon(double x, double y, double size, IconData icon, Color color) =>
    _at(x, y, Icon(icon, size: size, color: color));

Widget _glyph(double x, double y, double size, _Glyph glyph, Color color) =>
    _at(x, y, w: size, h: size, CustomPaint(painter: _GlyphPainter(glyph, color)));

/// Equaliser: [count] ovals centred on [centerY]; every third one is gold.
Widget _eq(
  double x,
  double centerY,
  int count,
  double pitch,
  double barWidth,
  double maxHeight,
  Color color,
) =>
    _at(
      x,
      centerY - maxHeight / 2,
      w: pitch * count,
      h: maxHeight,
      CustomPaint(painter: _EqPainter(count, pitch, barWidth, color)),
    );

/// Clips [children] (still in frame coordinates) to a rounded rectangle.
Widget _clip(
  double x,
  double y,
  double w,
  double h,
  double r,
  List<Widget> children,
) =>
    Positioned.fill(
      child: ClipRRect(
        clipper: _RectClipper(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - _originX, y - _originY, w, h),
            Radius.circular(r),
          ),
        ),
        child: Stack(children: children),
      ),
    );

class _RectClipper extends CustomClipper<RRect> {
  const _RectClipper(this.rect);
  final RRect rect;

  @override
  RRect getClip(Size size) => rect;

  @override
  bool shouldReclip(covariant _RectClipper oldClipper) =>
      oldClipper.rect != rect;
}

class _EqPainter extends CustomPainter {
  const _EqPainter(this.count, this.pitch, this.barWidth, this.color);
  final int count;
  final double pitch;
  final double barWidth;
  final Color color;

  /// Bar heights from Figma as a fraction of the tallest bar.
  static const _levels = <double>[
    .63, .99, .81, .32, .87, .97, .55, .63, .99, .81, .33, .88, //
    .96, .54, .64, .99, .80, .34, .88, .96, .53, .65, .99, .79,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < count; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i * pitch + barWidth / 2, size.height / 2),
          width: barWidth,
          height: size.height * _levels[i % _levels.length],
        ),
        Paint()..color = i % 3 == 0 ? _eqGold : color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EqPainter oldDelegate) => false;
}

/// Icons that differ from Material Icons, on a 24-unit grid.
enum _Glyph { person, sparkle, notes, gift, sliders, crown }

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);
  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (glyph) {
      case _Glyph.person:
        final path = Path()
          ..moveTo(4.4, 20)
          ..cubicTo(4.4, 16, 7.8, 13.4, 12, 13.4)
          ..cubicTo(16.2, 13.4, 19.6, 16, 19.6, 20)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawCircle(const Offset(12, 7.9), 3.9, fill);
      case _Glyph.sparkle:
        final path = Path()
          ..moveTo(12, 2.4)
          ..cubicTo(12.9, 8.6, 15.4, 11.1, 21.6, 12)
          ..cubicTo(15.4, 12.9, 12.9, 15.4, 12, 21.6)
          ..cubicTo(11.1, 15.4, 8.6, 12.9, 2.4, 12)
          ..cubicTo(8.6, 11.1, 11.1, 8.6, 12, 2.4)
          ..close();
        canvas.drawPath(path, fill);
      case _Glyph.notes:
        final path = Path()
          ..moveTo(9, 18)
          ..lineTo(9, 6)
          ..lineTo(19.5, 4)
          ..lineTo(19.5, 16);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(6.6, 18), 2.9, fill);
        canvas.drawCircle(const Offset(17.1, 16), 2.9, fill);
      case _Glyph.gift:
        final path = Path()
          ..moveTo(12, 6.6)
          ..cubicTo(10.5, 2.4, 6, 2.6, 7, 6.6)
          ..moveTo(12, 6.6)
          ..cubicTo(13.5, 2.4, 18, 2.6, 17, 6.6);
        canvas.drawPath(path, stroke);
        canvas.drawRRect(
          RRect.fromLTRBR(2.6, 6.6, 21.4, 10.4, const Radius.circular(1)),
          fill,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(4, 8.6, 20, 20.8, const Radius.circular(1.6)),
          fill,
        );
      case _Glyph.sliders:
        final path = Path()
          ..moveTo(4, 6.5)
          ..lineTo(20, 6.5)
          ..moveTo(4, 12)
          ..lineTo(20, 12)
          ..moveTo(4, 17.5)
          ..lineTo(20, 17.5);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(9, 6.5), 2.3, fill);
        canvas.drawCircle(const Offset(15, 12), 2.3, fill);
        canvas.drawCircle(const Offset(8, 17.5), 2.3, fill);
      case _Glyph.crown:
        final path = Path()
          ..moveTo(3, 7)
          ..lineTo(7.5, 11)
          ..lineTo(12, 5)
          ..lineTo(16.5, 11)
          ..lineTo(21, 7)
          ..lineTo(19.2, 17.5)
          ..lineTo(4.8, 17.5)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawRect(const Rect.fromLTRB(4.8, 19, 19.2, 21), fill);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
