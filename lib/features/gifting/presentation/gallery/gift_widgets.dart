// Parts shared by the gift pages, the gift sheets and chat.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../../domain/gift.dart';
import '../providers/gifting_controller.dart';

const giftGold = Color(0xFFFFD76B);
const giftGreen = Color(0xFF16A34A);
const giftRed = Color(0xFFE11D48);
const giftBlueGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [Color(0xFF1558E8), Color(0xFF2070FF)],
);
const giftGoldGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [Color(0xFFFFB54A), Color(0xFFFFD76B)],
);

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle giftText(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

/// 2500 -> "2,500 Coins".
String coinText(num coins) => '${VhFormat.thousands(coins)} Coins';

/// 25,000 and 22,500 -> "25,000 → 22,500".
String coinChange(num before, num after) =>
    '${VhFormat.thousands(before)} → ${VhFormat.thousands(after)}';

void giftNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

/// Colours of the gift pages: the app theme, or navy inside a live room.
class GiftLook {
  const GiftLook({
    required this.isLive,
    required this.background,
    required this.card,
    required this.border,
    required this.text,
    required this.subText,
    required this.chip,
    required this.round,
    required this.price,
    required this.accent,
  });

  factory GiftLook.of(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GiftLook(
      isLive: false,
      background: vh.bgBase,
      card: vh.bgBase,
      border: vh.border,
      text: vh.textPrimary,
      subText: vh.textSecondary,
      chip: vh.bgBase,
      round: vh.bgSurfaceBlue,
      price: dark ? giftGold : const Color(0xFFB45309),
      accent: vh.brandBlue,
    );
  }

  static const live = GiftLook(
    isLive: true,
    background: Color(0xFF141B3A),
    card: Color(0xFF1F2A4E),
    border: Color(0xFF2C3966),
    text: Colors.white,
    subText: Color(0xFFA7B1D0),
    chip: Color(0xFF1E294D),
    round: Color(0xFF1F2A4E),
    price: giftGold,
    accent: giftGold,
  );

  final bool isLive;
  final Color background;
  final Color card;
  final Color border;
  final Color text;
  final Color subText;
  final Color chip;

  /// Round buttons such as Close.
  final Color round;
  final Color price;

  /// Edge of the chosen gift.
  final Color accent;
}

class CoinDot extends StatelessWidget {
  const CoinDot(this.size, {super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: giftGold, shape: BoxShape.circle),
      );
}

/// The gift's symbol alone.
class GiftSymbol extends StatelessWidget {
  const GiftSymbol(this.gift, {super.key, required this.size, required this.color});
  final VhGift gift;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => switch (gift.glyph) {
        GiftGlyph.icon => Icon(gift.icon, size: size, color: color),
        GiftGlyph.hearts => SizedBox(
            width: size * 1.1,
            height: size,
            child: Stack(
              children: [
                Icon(Icons.favorite, size: size * 0.72, color: color),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Icon(
                    Icons.favorite,
                    size: size * 0.6,
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        _ => CustomPaint(
            size: Size.square(size),
            painter: _GlyphPainter(gift.glyph, color),
          ),
      };
}

/// Draws the shapes the icon fonts do not have, on a 24 x 24 grid.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);
  final GiftGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    Paint line(double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    switch (glyph) {
      case GiftGlyph.crown:
        canvas
          ..drawPath(
            Path()
              ..moveTo(3, 7)
              ..lineTo(7.8, 11)
              ..lineTo(12, 4.5)
              ..lineTo(16.2, 11)
              ..lineTo(21, 7)
              ..lineTo(19.2, 16.5)
              ..lineTo(4.8, 16.5)
              ..close(),
            fill,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(4.8, 18, 14.4, 2),
              const Radius.circular(1),
            ),
            fill,
          );
      case GiftGlyph.balloon:
        canvas
          ..drawOval(const Rect.fromLTWH(5.5, 2, 13, 15), fill)
          ..drawPath(
            Path()
              ..moveTo(12, 16)
              ..lineTo(14, 19)
              ..lineTo(10, 19)
              ..close(),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(12, 19)
              ..quadraticBezierTo(15, 20.5, 12.5, 23),
            line(1.2),
          );
      case GiftGlyph.planet:
        canvas
          ..drawCircle(const Offset(12, 12), 5.8, fill)
          ..save()
          ..translate(12, 12)
          ..rotate(-pi / 7)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 22, height: 7),
            line(1.5),
          )
          ..restore();
      case GiftGlyph.icon || GiftGlyph.hearts:
        break;
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}

/// Shiny ball with the gift's symbol.
class GiftOrb extends StatelessWidget {
  const GiftOrb(
    this.gift, {
    super.key,
    required this.size,
    this.ring = 0,
    this.gold = false,
    this.shine = true,
    this.ringColor,
  });
  final VhGift gift;

  /// Width of the ball, without the ring.
  final double size;

  /// Width of the pale ring around the ball.
  final double ring;

  /// Live rooms show every gift in gold.
  final bool gold;

  /// The light spot on the ball. Gold gifts have none.
  final bool shine;
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final style = gold ? GiftStyle.gold : gift.style;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ball = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [style.light, style.dark],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!gold && shine)
            Positioned(
              left: size * 0.2,
              top: size * 0.12,
              child: Container(
                width: size * 0.3,
                height: size * 0.2,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.all(
                    Radius.elliptical(size * 0.15, size * 0.1),
                  ),
                ),
              ),
            ),
          GiftSymbol(gift, size: size * 0.52, color: style.onBall),
        ],
      ),
    );
    if (ring == 0) return ball;
    return Container(
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ringColor ??
            (gold || dark ? style.light.withValues(alpha: 0.2) : style.glow),
      ),
      child: ball,
    );
  }
}

/// Round photo, or the person's initials when there is none.
class GiftFace extends StatelessWidget {
  const GiftFace({super.key, required this.person, required this.size});
  final GiftPerson person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = person.photo;
    Widget letters() => Center(
          child: Text(
            person.initials,
            textScaler: TextScaler.noScaling,
            style: giftText(Colors.white, size * 0.33, FontWeight.w700),
          ),
        );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF9F70FF), Color(0xFF471A8E)],
        ),
      ),
      child: photo == null
          ? letters()
          : Image.asset(
              photo,
              width: size,
              height: size,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => letters(),
            ),
    );
  }
}

class RoundGiftButton extends StatelessWidget {
  const RoundGiftButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.look,
    this.size = 32,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final GiftLook look;
  final double size;

  @override
  Widget build(BuildContext context) => Material(
        color: look.round,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: label,
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(width: size, height: size),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(icon, size: 17, color: look.text),
        ),
      );
}

/// Blue card with the person's coins and "+ Add Coins".
class GiftWalletCard extends ConsumerWidget {
  const GiftWalletCard({super.key, required this.onAdd, this.goldButton = false});
  final VoidCallback onAdd;
  final bool goldButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: goldButton
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B36CC), Color(0xFF1558E8)],
              )
            : giftBlueGradient,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Coin Wallet',
                  style: giftText(const Color(0xFFDCE7FF), 8.5, FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const CoinDot(14),
                    const SizedBox(width: 6),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          coinText(coins),
                          style: giftText(Colors.white, 16, FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                color: goldButton ? null : Colors.white,
                gradient: goldButton ? giftGoldGradient : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Text(
                    '+ Add Coins',
                    style: giftText(
                      const Color(0xFF0B1B3F),
                      8.8,
                      FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The eight category buttons.
class GiftTabs extends StatelessWidget {
  const GiftTabs({
    super.key,
    required this.look,
    required this.selected,
    required this.onSelected,
  });
  final GiftLook look;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final category in GiftSeed.categories)
          Semantics(
            button: true,
            selected: category == selected,
            child: GestureDetector(
              onTap: () => onSelected(category),
              child: Container(
                constraints: const BoxConstraints(minHeight: 28),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: category == selected ? null : look.chip,
                  gradient: category == selected ? giftBlueGradient : null,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: category == selected || look.isLive
                        ? Colors.transparent
                        : look.border,
                  ),
                ),
                child: Text(
                  look.isLive
                      ? GiftSeed.info[category]!.short
                      : GiftSeed.info[category]!.title,
                  style: giftText(
                    category == selected ? Colors.white : look.subText,
                    8.5,
                    category == selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class GiftCard extends StatelessWidget {
  const GiftCard({
    super.key,
    required this.look,
    required this.gift,
    required this.onTap,
    this.selected = false,
  });
  final GiftLook look;
  final VhGift gift;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    Widget line(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
    return Semantics(
      button: true,
      selected: selected,
      label: '${gift.name}, ${coinText(gift.coins)}',
      child: ExcludeSemantics(
        child: Material(
          color: look.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: selected
                ? BorderSide(color: look.accent, width: 1.5)
                : BorderSide(
                    color: look.isLive ? Colors.transparent : look.border,
                  ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      GiftOrb(gift, size: 40, ring: 5, gold: look.isLive),
                      const SizedBox(height: 2),
                      line(
                        Text(
                          gift.name,
                          style: giftText(look.text, 8.3, FontWeight.w700),
                        ),
                      ),
                      const Spacer(),
                      line(
                        Text(
                          gift.tag,
                          style: giftText(
                            look.isLive ? gift.style.light : gift.style.label,
                            6.3,
                            FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      line(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CoinDot(8),
                            const SizedBox(width: 3),
                            Text(
                              coinText(gift.coins),
                              style: giftText(look.price, 8.3, FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 5,
                    right: 4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: look.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: look.isLive
                            ? const Color(0xFF3A2600)
                            : Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four gifts in a row.
class GiftGrid extends StatelessWidget {
  const GiftGrid({
    super.key,
    required this.look,
    required this.gifts,
    required this.onTap,
    this.selectedId,
    this.rowGap = 16,
  });
  final GiftLook look;
  final List<VhGift> gifts;
  final ValueChanged<VhGift> onTap;
  final String? selectedId;
  final double rowGap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: gifts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 7,
        mainAxisSpacing: rowGap,
        // Room for larger text sizes.
        mainAxisExtent: 62 + MediaQuery.textScalerOf(context).scale(50),
      ),
      itemBuilder: (context, index) => GiftCard(
        look: look,
        gift: gifts[index],
        selected: gifts[index].id == selectedId,
        onTap: () => onTap(gifts[index]),
      ),
    );
  }
}

class GiftWideButton extends StatelessWidget {
  const GiftWideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.gradient = giftBlueGradient,
    this.color = Colors.white,
    this.height = 46,
    this.icon,
  });
  final String label;
  final VoidCallback onPressed;
  final Gradient gradient;
  final Color color;
  final double height;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(height / 2),
            child: _ButtonText(label: label, color: color, icon: icon),
          ),
        ),
      );
}

/// Button with a plain background and, if given, an edge.
class GiftPlainButton extends StatelessWidget {
  const GiftPlainButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.look,
    this.outlined = false,
    this.height = 42,
  });
  final String label;
  final VoidCallback onPressed;
  final GiftLook look;
  final bool outlined;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
        color: outlined ? look.card : look.round,
        shape: StadiumBorder(
          side: outlined ? BorderSide(color: look.border) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: height,
            child: _ButtonText(label: label, color: look.text),
          ),
        ),
      );
}

class _ButtonText extends StatelessWidget {
  const _ButtonText({required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon case final symbol?) ...[
            Icon(symbol, size: 15, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: giftText(color, 11.5, FontWeight.w700),
            ),
          ),
        ],
      );
}

/// Lines with a name on the left and its value on the right.
class GiftLines extends StatelessWidget {
  const GiftLines({super.key, required this.look, required this.rows});
  final GiftLook look;

  /// Name, value, colour of the value (null for normal) and bold name or not.
  final List<(String, String, Color?, bool)> rows;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final (index, (name, value, color, bold)) in rows.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: look.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Text(
                    name,
                    style: giftText(
                      bold ? look.text : look.subText,
                      9.3,
                      bold ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: giftText(
                        color ?? look.text,
                        10,
                        FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
}

/// What happened when a gift was sent.
enum GiftResult { sent, needCoins, refused }

/// Sends the gift and takes the coins. On success the second value is set.
(GiftResult, SentGift?) sendGiftNow(
  WidgetRef ref, {
  required VhGift gift,
  required GiftPerson to,
  int quantity = 1,
  String note = '',
}) {
  final before = ref.read(walletControllerProvider).coins;
  final ok = ref
      .read(giftingControllerProvider.notifier)
      .sendGift(gift.id, to.name, note: note, quantity: quantity);
  if (ok) {
    return (
      GiftResult.sent,
      SentGift(gift: gift, quantity: quantity, to: to, before: before, note: note),
    );
  }
  final status = ref.read(giftingControllerProvider).status;
  return (
    status == GiftSendStatus.insufficient
        ? GiftResult.needCoins
        : GiftResult.refused,
    null,
  );
}

Widget _dialogFrame(BuildContext context, List<Widget> children) => Dialog(
      backgroundColor: context.vh.bgBase,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 35, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );

Widget _costPanel(
  BuildContext context,
  List<(String, String, Color?, bool)> rows,
) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: BoxDecoration(
        color: context.vh.bgSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: GiftLines(look: GiftLook.of(context), rows: rows),
    );

/// G11 · "Confirm Gift". True when the person agrees.
Future<bool> confirmGift(
  BuildContext context, {
  required VhGift gift,
  required int quantity,
  required GiftPerson to,
  required num balance,
}) async {
  final cost = gift.coins * quantity;
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) {
      final look = GiftLook.of(dialog);
      return _dialogFrame(dialog, [
        GiftOrb(gift, size: 56),
        const SizedBox(height: 11),
        Text('Confirm Gift', style: giftText(look.text, 15, FontWeight.w700)),
        const SizedBox(height: 5),
        Text(
          'Send ${gift.name} × $quantity to ${to.name}?',
          textAlign: TextAlign.center,
          style: giftText(look.subText, 9.5, FontWeight.w400),
        ),
        const SizedBox(height: 14),
        _costPanel(dialog, [
          ('Current Balance', coinText(balance), null, false),
          ('Gift Cost', '−${coinText(cost)}', look.price, false),
          ('Remaining Balance', coinText(balance - cost), look.accent, true),
        ]),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GiftPlainButton(
                label: 'Cancel',
                look: look,
                onPressed: () => Navigator.of(dialog).pop(false),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: GiftWideButton(
                label: 'Confirm & Send',
                height: 42,
                onPressed: () => Navigator.of(dialog).pop(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          'No Coins are deducted until the gift is sent.',
          textAlign: TextAlign.center,
          style: giftText(look.subText, 8, FontWeight.w400),
        ),
      ]);
    },
  );
  return sure ?? false;
}

enum LowCoinsChoice { addCoins, anotherGift }

/// G12 · "Insufficient Balance". Null when the person cancels.
Future<LowCoinsChoice?> showLowCoins(
  BuildContext context, {
  required num balance,
  required int cost,
}) =>
    showDialog<LowCoinsChoice>(
      context: context,
      builder: (dialog) {
        final look = GiftLook.of(dialog);
        void close([LowCoinsChoice? choice]) =>
            Navigator.of(dialog).pop(choice);
        return _dialogFrame(dialog, [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_rounded, size: 24, color: giftRed),
          ),
          const SizedBox(height: 11),
          Text(
            'Insufficient Balance',
            style: giftText(look.text, 15, FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            "You don't have enough Coins for this gift.",
            textAlign: TextAlign.center,
            style: giftText(look.subText, 9.5, FontWeight.w400),
          ),
          const SizedBox(height: 13),
          _costPanel(dialog, [
            ('Current Balance', coinText(balance), null, false),
            ('Gift Cost', coinText(cost), look.price, false),
            ('Coins Needed', coinText(max(0, cost - balance)), giftRed, true),
          ]),
          const SizedBox(height: 14),
          GiftWideButton(
            label: 'Add Coins',
            icon: Icons.add_rounded,
            height: 44,
            gradient: const LinearGradient(
              colors: [Color(0xFFFF8A3D), Color(0xFFF5A624)],
            ),
            onPressed: () => close(LowCoinsChoice.addCoins),
          ),
          const SizedBox(height: 8),
          GiftPlainButton(
            label: 'Choose Another Gift',
            look: look,
            onPressed: () => close(LowCoinsChoice.anotherGift),
          ),
          TextButton(
            onPressed: close,
            child: Text(
              'Cancel',
              style: giftText(look.subText, 9.5, FontWeight.w600),
            ),
          ),
        ]);
      },
    );
