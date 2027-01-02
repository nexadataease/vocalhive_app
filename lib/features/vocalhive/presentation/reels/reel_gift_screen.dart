// Reels Gifting — Figma: G23 (390 x 844). Shown over the reel once a gift is
// sent. Tap anywhere, or "Reels", to go back to the reel.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../gifting/domain/gift.dart';
import '../../../gifting/presentation/gallery/gift_widgets.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import 'reels_screen.dart' show reelLikesProvider;

/// Shows the gift over [reel]. True when the person wants to send another one.
Future<bool> showReelGift(
  BuildContext context, {
  required Reel reel,
  required SentGift sent,
}) async {
  final again = await Navigator.of(context, rootNavigator: true).push<bool>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (_, _, _) => _ReelGiftPage(reel: reel, sent: sent),
    ),
  );
  return again ?? false;
}

class _ReelGiftPage extends ConsumerWidget {
  const _ReelGiftPage({required this.reel, required this.sent});
  final Reel reel;
  final SentGift sent;

  static const _white = Colors.white;
  static const _sub = Color(0xFFC3CBE3);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gift = sent.gift;
    final tag = '@${reel.author.replaceAll(' ', '')}';
    final article = 'AEIOU'.contains(gift.name[0]) ? 'an' : 'a';
    final liked = ref.watch(reelLikesProvider).contains(reel.id);
    void back() => Navigator.of(context).pop(false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Scaffold(
          backgroundColor: const Color(0xFF05070F),
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                reel.imageAsset ?? HomeSeed.welcomeSinger,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
              // The reel stays faintly visible behind the gift.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xF005070F), Color(0xE61D1344)],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: back,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 9, 20),
                  child: Column(
                    children: [
                      _top(context, back),
                      Expanded(
                        child: Stack(
                          children: [
                            // Taps between the texts go back to the reel.
                            Positioned.fill(
                              child: IgnorePointer(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: const Alignment(0, -0.5),
                                  child: _gift(
                                    'You sent $article ${gift.name}',
                                    'to $tag',
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 104,
                              child: _rail(context, ref, liked),
                            ),
                            Positioned(
                              left: 0,
                              right: 60,
                              bottom: 36,
                              child: IgnorePointer(child: _about(tag)),
                            ),
                          ],
                        ),
                      ),
                      _commentBar(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context, VoidCallback back) => Row(
        children: [
          Semantics(
            button: true,
            label: 'Back to Reels',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: back,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 24, 10),
                child: Text(
                  'Reels',
                  style: giftText(_white, 15.5, FontWeight.w700),
                ),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(Routes.search),
            icon: const Icon(Icons.search_rounded, size: 24, color: _white),
          ),
        ],
      );

  /// The ball in its rings with stars around it, the texts and the wallet.
  Widget _gift(String headline, String to) {
    Widget ring(double size, Color color, [Widget? child]) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: child,
        );
    // Left, top, size, sparkle (or star) and colour of each light.
    const lights = [
      (22.0, 156.0, 22.0, true, giftGold),
      (210.0, 180.0, 22.0, true, giftGold),
      (48.0, 284.0, 18.0, true, _white),
      (194.0, 266.0, 16.0, false, giftGold),
    ];
    return SizedBox(
      width: 270,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 340,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                ring(270, const Color(0xFF7A4DFF).withValues(alpha: 0.16)),
                Positioned(
                  top: 148,
                  // 10 to the left of the middle, as in the design.
                  left: 45,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.5, end: 1),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: ring(
                      160,
                      giftGold.withValues(alpha: 0.16),
                      GiftOrb(sent.gift, size: 104, gold: true),
                    ),
                  ),
                ),
                for (final (left, top, size, sparkle, color) in lights)
                  Positioned(
                    left: left,
                    top: top,
                    child: Icon(
                      sparkle ? Icons.auto_awesome : Icons.star_rounded,
                      size: size,
                      color: color,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: giftText(_white, 15.5, FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Text(
            to,
            textAlign: TextAlign.center,
            style: giftText(_sub, 10.8, FontWeight.w500),
          ),
          const SizedBox(height: 22),
          Container(
            constraints: const BoxConstraints(minHeight: 30),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: giftBlueGradient,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinDot(12),
                const SizedBox(width: 6),
                Text(
                  'Wallet ${coinText(sent.after)}',
                  style: giftText(_white, 9.2, FontWeight.w700),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rail(BuildContext context, WidgetRef ref, bool liked) {
    Widget action(
      IconData icon,
      String label,
      String hint,
      VoidCallback onTap, {
      Color color = _white,
    }) =>
        Semantics(
          button: true,
          label: '$hint, $label',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 50,
              child: Column(
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(label, style: giftText(_white, 7.6, FontWeight.w700)),
                ],
              ),
            ),
          ),
        );

    return Column(
      children: [
        Semantics(
          button: true,
          label: '${reel.author}, open profile',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => context.push(
              '${Routes.creatorGifts}?name='
              '${Uri.encodeQueryComponent(reel.author)}',
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration:
                  const BoxDecoration(color: _white, shape: BoxShape.circle),
              child: GiftFace(person: sent.to, size: 32),
            ),
          ),
        ),
        const SizedBox(height: 23),
        action(
          Icons.favorite,
          VhFormat.compact(reel.likes + (liked ? 1 : 0)),
          liked ? 'Unlike' : 'Like',
          () => ref.read(reelLikesProvider.notifier).toggle(reel.id),
          color: liked ? const Color(0xFFFF4D67) : _white,
        ),
        action(
          CupertinoIcons.chat_bubble_fill,
          VhFormat.thousands(reel.comments),
          'Comments',
          () => giftNotice(context, 'Comments are coming soon.'),
        ),
        action(
          Icons.send_rounded,
          'Share',
          'Share',
          () => giftNotice(context, 'Sharing is coming soon.'),
        ),
        const SizedBox(height: 2),
        ReelGiftButton(onTap: () => Navigator.of(context).pop(true)),
      ],
    );
  }

  Widget _about(String tag) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${tag.toLowerCase()} · ${reel.title}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: giftText(_white, 9.8, FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.album, size: 16, color: _sub),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Original audio · ${reel.music}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: giftText(_sub, 8.6, FontWeight.w400),
                ),
              ),
            ],
          ),
        ],
      );

  Widget _commentBar(BuildContext context) {
    void soon() => giftNotice(context, 'Comments are coming soon.');
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            child: GestureDetector(
              onTap: soon,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFF141B2F),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF2C3966)),
                ),
                child: Row(
                  children: [
                    const GiftFace(
                      person: GiftPerson('You', photo: HomeSeed.userAvatar),
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Add a comment...',
                      style: giftText(_sub, 9.3, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: 'Send comment',
          child: GestureDetector(
            onTap: soon,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                gradient: giftBlueGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded, size: 23, color: _white),
            ),
          ),
        ),
        const SizedBox(width: 21),
      ],
    );
  }
}

/// Gold gift button for the side of a reel.
class ReelGiftButton extends StatelessWidget {
  const ReelGiftButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Send a gift',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: giftGoldGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.gift_fill,
                  size: 23,
                  color: Color(0xFF0B1B3F),
                ),
              ),
              const SizedBox(height: 5),
              Text('Gift', style: giftText(giftGold, 7.8, FontWeight.w700)),
            ],
          ),
        ),
      );
}
