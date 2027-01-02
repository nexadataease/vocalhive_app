// Gift sheets that open over a live room, a DJ room or a chat (G14, G16, G17,
// G20), the page shown after a gift is sent in a live room (G15, G21), and the
// question asked over a story (G24).
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../../domain/gift.dart';
import 'gift_widgets.dart';

Future<T?> _openSheet<T>(
  BuildContext context,
  GiftLook look,
  Widget child, {
  double height = 0.78,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: look.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => FractionallySizedBox(heightFactor: height, child: child),
    );

/// Opens the gift gallery over the page. Returns the gift once it is sent.
/// [live] uses the navy look of a live room. For DJ rooms use [showDjGiftSheet].
Future<SentGift?> showGiftSheet(
  BuildContext context, {
  required GiftPerson to,
  bool live = false,
  String category = 'All',
  String giftId = 'g1',
}) {
  final look = live ? GiftLook.live : GiftLook.of(context);
  return _openSheet<SentGift>(
    context,
    look,
    _GiftSheet(look: look, to: to, category: category, giftId: giftId),
  );
}

/// G20 · Gift gallery of a live DJ room, three large gifts in a row.
Future<SentGift?> showDjGiftSheet(
  BuildContext context, {
  required GiftPerson to,
}) =>
    _openSheet<SentGift>(
      context,
      GiftLook.live,
      _GiftSheet(
        look: GiftLook.live,
        to: to,
        category: 'VH Specials',
        giftId: 'vh4',
        dj: true,
      ),
      height: 0.91,
    );

class _SheetTop extends StatelessWidget {
  const _SheetTop({
    required this.look,
    required this.title,
    required this.subtitle,
  });
  final GiftLook look;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: look.isLive ? const Color(0xFF3A4670) : look.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: giftText(look.text, 17, FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: giftText(look.subText, 9.2, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                RoundGiftButton(
                  icon: Icons.close_rounded,
                  label: 'Close',
                  look: look,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      );
}

class _GiftSheet extends ConsumerStatefulWidget {
  const _GiftSheet({
    required this.look,
    required this.to,
    required this.category,
    required this.giftId,
    this.dj = false,
  });
  final GiftLook look;
  final GiftPerson to;
  final String category;
  final String giftId;
  final bool dj;

  @override
  ConsumerState<_GiftSheet> createState() => _GiftSheetState();
}

class _GiftSheetState extends ConsumerState<_GiftSheet> {
  late var _category = widget.category;
  late var _gift = GiftSeed.byId(widget.giftId);

  /// Stops a second tap from sending the gift twice.
  var _sending = false;

  void _openWallet() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(Routes.wallet);
  }

  void _showCategory(String category) {
    final gifts =
        widget.dj ? GiftSeed.forDj(category) : GiftSeed.inCategory(category);
    setState(() {
      _category = category;
      if (!gifts.contains(_gift)) _gift = gifts.first;
    });
  }

  Future<void> _send() async {
    if (_sending) return;
    _sending = true;
    final balance = ref.read(walletControllerProvider).coins;
    final (result, sent) = sendGiftNow(ref, gift: _gift, to: widget.to);
    switch (result) {
      case GiftResult.sent:
        Navigator.of(context).pop(sent);
      case GiftResult.refused:
        // The app shows why at the bottom of the page under this sheet.
        Navigator.of(context).pop();
      case GiftResult.needCoins:
        final choice = await showLowCoins(
          context,
          balance: balance,
          cost: _gift.coins,
        );
        _sending = false;
        if (choice == LowCoinsChoice.addCoins && mounted) _openWallet();
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final after = coins - _gift.coins;
    if (widget.dj) return _djGallery(coins, after);

    return Column(
      children: [
        _SheetTop(
          look: look,
          title: 'Send a Gift',
          subtitle: "Make someone's moment special.",
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            children: [
              GiftWalletCard(onAdd: _openWallet),
              const SizedBox(height: 8),
              GiftTabs(
                look: look,
                selected: _category,
                onSelected: _showCategory,
              ),
              const SizedBox(height: 10),
              GiftGrid(
                look: look,
                gifts: GiftSeed.inCategory(_category),
                selectedId: _gift.id,
                rowGap: 8,
                onTap: (gift) => setState(() => _gift = gift),
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          indent: 16,
          endIndent: 16,
          color: look.border,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 16, 10),
          child: Row(
            children: [
              GiftOrb(_gift, size: 36, ring: 4, gold: look.isLive),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_gift.name} × 1',
                      style: giftText(look.text, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'To ${widget.to.name} · virtual gift',
                      style: giftText(look.subText, 8.5, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    coinText(_gift.coins),
                    style: giftText(look.price, 11, FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    after < 0
                        ? 'You have ${coinText(coins)}'
                        : 'Wallet ${coinChange(coins, after)}',
                    style: giftText(
                      after < 0 ? giftRed : look.subText,
                      8.5,
                      FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                GiftWideButton(
                  label: 'Send Gift · ${coinText(_gift.coins)}',
                  gradient: look.isLive ? giftGoldGradient : giftBlueGradient,
                  color: look.isLive ? const Color(0xFF0B1B3F) : Colors.white,
                  onPressed: _send,
                ),
                const SizedBox(height: 8),
                Text(
                  'Coins are never cash. Gifts are virtual items.',
                  style: giftText(look.subText, 8, FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _djGallery(num coins, num after) {
    const look = GiftLook.live;
    final info = GiftSeed.info[_category]!;
    final gifts = GiftSeed.forDj(_category);
    return Column(
      children: [
        _SheetTop(
          look: look,
          title: 'Send a Gift',
          subtitle: 'Live DJ room · ${widget.to.name} set',
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 10),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GiftWalletCard(onAdd: _openWallet),
              ),
              const SizedBox(height: 14),
              _DjTabs(selected: _category, onSelected: _showCategory),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 22, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        info.title,
                        style: giftText(look.text, 13, FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${gifts.length} gifts',
                      style: giftText(look.subText, 8.5, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: gifts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 11,
                  mainAxisSpacing: 4,
                  // Room for larger text sizes.
                  mainAxisExtent:
                      70 + MediaQuery.textScalerOf(context).scale(54),
                ),
                itemBuilder: (context, index) => _DjGiftCard(
                  gift: gifts[index],
                  selected: gifts[index] == _gift,
                  onTap: () => setState(() => _gift = gifts[index]),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                Container(
                  constraints: const BoxConstraints(minHeight: 76),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: look.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: look.border),
                  ),
                  child: Row(
                    children: [
                      GiftOrb(_gift, size: 44, shine: false),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_gift.name} × 1',
                              style: giftText(look.text, 10.8, FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Live DJ gift · virtual item',
                              style:
                                  giftText(look.subText, 8.5, FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            coinText(_gift.coins).split(' ').first,
                            style: giftText(look.price, 12.5, FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Coins',
                            style: giftText(look.subText, 8.5, FontWeight.w400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'Wallet balance',
                      style: giftText(look.subText, 9.3, FontWeight.w400),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        after < 0
                            ? 'You have ${coinText(coins)}'
                            : '${coinChange(coins, after)} Coins',
                        textAlign: TextAlign.end,
                        style: giftText(
                          after < 0 ? const Color(0xFFFF8FA3) : look.text,
                          9.3,
                          FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const SizedBox(height: 16),
                GiftWideButton(
                  label: 'Send Gift · ${coinText(_gift.coins)}',
                  gradient: giftGoldGradient,
                  color: const Color(0xFF0B1B3F),
                  height: 48,
                  onPressed: _send,
                ),
                const SizedBox(height: 14),
                Text(
                  'Coins are never cash. Gifts are virtual items.',
                  textAlign: TextAlign.center,
                  style: giftText(look.subText, 8.3, FontWeight.w400),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One row of categories that scrolls sideways.
class _DjTabs extends StatelessWidget {
  const _DjTabs({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 6,
          children: [
            for (final category in GiftSeed.categories.skip(1))
              Semantics(
                button: true,
                selected: category == selected,
                child: GestureDetector(
                  onTap: () => onSelected(category),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 28),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
                    decoration: BoxDecoration(
                      color: category == selected ? null : GiftLook.live.chip,
                      gradient: category == selected ? giftBlueGradient : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      GiftSeed.info[category]!.short,
                      style: giftText(
                        category == selected
                            ? Colors.white
                            : GiftLook.live.subText,
                        8.5,
                        category == selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

class _DjGiftCard extends StatelessWidget {
  const _DjGiftCard({
    required this.gift,
    required this.selected,
    required this.onTap,
  });
  final VhGift gift;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget line(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
    return Semantics(
      button: true,
      selected: selected,
      label: '${gift.name}, ${coinText(gift.coins)}',
      child: ExcludeSemantics(
        child: Material(
          color: selected ? const Color(0xFF26335F) : GiftLook.live.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: selected
                ? const BorderSide(color: giftGold, width: 2)
                : BorderSide.none,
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
                      GiftOrb(
                        gift,
                        size: 46,
                        ring: 7.5,
                        shine: false,
                        ringColor: giftGold.withValues(alpha: 0.22),
                      ),
                      line(
                        Text(
                          gift.name,
                          style: giftText(Colors.white, 9.2, FontWeight.w700),
                        ),
                      ),
                      const Spacer(),
                      line(
                        Text(
                          gift.tag,
                          style: giftText(giftGold, 6.6, FontWeight.w700),
                        ),
                      ),
                      const Spacer(),
                      line(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CoinDot(9),
                            const SizedBox(width: 4),
                            Text(
                              coinText(gift.coins),
                              style: giftText(giftGold, 9.2, FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 11),
                    ],
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 7,
                    right: 5,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: giftGold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Color(0xFF3A2600),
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

/// G16 · Gift leaderboard over a live room. True for "Send a Gift".
Future<bool> showGiftLeaderboard(
  BuildContext context, {
  required GiftPerson host,
}) async {
  const look = GiftLook.live;
  final send = await _openSheet<bool>(
    context,
    look,
    Builder(
      builder: (sheet) => Column(
        children: [
          _SheetTop(
            look: look,
            title: 'Gift Leaderboard',
            subtitle: 'Top gifters in ${host.name} live room',
          ),
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: GiftLeaders(look: look, limit: 8),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                children: [
                  GiftWideButton(
                    label: 'Send a Gift',
                    gradient: giftGoldGradient,
                    color: const Color(0xFF0B1B3F),
                    onPressed: () => Navigator.of(sheet).pop(true),
                  ),
                  TextButton(
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.of(sheet).pop(false);
                      router.push(Routes.giftLeaderboard);
                    },
                    child: Text(
                      'View All Gifters',
                      style: giftText(look.subText, 9.8, FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return send ?? false;
}

/// The number one card and the list under it.
class GiftLeaders extends StatelessWidget {
  const GiftLeaders({super.key, required this.look, this.limit});
  final GiftLook look;

  /// Shows everyone when null.
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final leaders = GiftSeed.leaderboard.take(limit ?? 1000).toList();
    final top = leaders.first;
    return Column(
      children: [
        Container(
          height: 84,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [Color(0xFF0B36CC), Color(0xFF2070FF)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: GiftSymbol(
                    GiftSeed.gifts.first,
                    size: 28,
                    color: giftGold,
                  ),
                ),
              ),
              Positioned.fill(
                right: 84,
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: giftGold,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '1',
                          style: giftText(
                            const Color(0xFF0B1B3F),
                            15,
                            FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GiftFace(person: GiftPerson(top.name), size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              top.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: giftText(
                                Colors.white,
                                12,
                                FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Top gifter · ${top.gifts} gifts sent',
                              style: giftText(
                                const Color(0xFFDCE7FF),
                                8.8,
                                FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
          decoration: BoxDecoration(
            color: look.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: look.border),
          ),
          child: Column(
            children: [
              for (final (index, person) in leaders.skip(1).indexed) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 66,
                    color: look.border,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${index + 2}',
                          textAlign: TextAlign.center,
                          style: giftText(look.price, 10, FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [person.style.light, person.style.dark],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          person.name,
                          style: giftText(look.text, 9.8, FontWeight.w700),
                        ),
                      ),
                      const CoinDot(9),
                      SizedBox(
                        width: 50,
                        child: Text(
                          coinText(person.coins).split(' ').first,
                          textAlign: TextAlign.end,
                          style: giftText(look.price, 9.8, FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// G15 · Shows the gift over the live room. True when the person wants to send
/// another one. [dj] is for DJ rooms (G21), where gifts keep their own colours.
Future<bool> showLiveGift(
  BuildContext context, {
  required SentGift sent,
  required String room,
  required String viewers,
  bool dj = false,
}) async {
  final again = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          _LiveGiftPage(sent: sent, room: room, viewers: viewers, dj: dj),
    ),
  );
  return again ?? false;
}

class _LiveGiftPage extends ConsumerWidget {
  const _LiveGiftPage({
    required this.sent,
    required this.room,
    required this.viewers,
    required this.dj,
  });
  final SentGift sent;
  final String room;
  final String viewers;
  final bool dj;

  static const _sub = Color(0xFFA7B1D0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sender =
        ref.watch(currentMemberProvider)?.fullName.split(' ').first ?? 'You';
    final gift = sent.gift;
    final article = 'AEIOU'.contains(gift.name[0]) ? 'an' : 'a';
    final headline = '$sender sent $article ${gift.name}';

    Future<void> leaderboard() async {
      final again = await showGiftLeaderboard(context, host: sent.to);
      if (again && context.mounted) Navigator.of(context).pop(true);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D1226),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: giftRed,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    'LIVE',
                    style: giftText(Colors.white, 9, FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    room,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: giftText(Colors.white, 10.5, FontWeight.w600),
                  ),
                ),
                Text(viewers, style: giftText(_sub, 8.8, FontWeight.w400)),
              ],
            ),
            const SizedBox(height: 60),
            Center(child: _GiftBurst(gift, gold: !dj)),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: giftText(Colors.white, 15, FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              'to ${sent.to.name}',
              textAlign: TextAlign.center,
              style: giftText(_sub, 11.5, FontWeight.w400),
            ),
            const SizedBox(height: 20),
            _box(
              Row(
                children: [
                  GiftOrb(gift, size: 36, gold: !dj, shine: false),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gift activity',
                          style: giftText(_sub, 8.5, FontWeight.w400),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$headline to ${sent.to.name}',
                          style: giftText(Colors.white, 9.3, FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Text('now', style: giftText(_sub, 8.5, FontWeight.w400)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _box(
              Row(
                children: [
                  const SizedBox(
                    width: 36,
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 29,
                      color: giftGold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gift sent successfully',
                          style: giftText(Colors.white, 10.5, FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Balance ${coinChange(sent.before, sent.after)} Coins',
                          style: giftText(_sub, 9, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            GiftWideButton(
              label: dj ? 'Back to Live DJ' : 'Back to Live',
              height: 48,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: leaderboard,
              child: Text(
                'View Gift Leaderboard',
                style: giftText(giftGold, 10, FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            _box(
              Row(
                children: [
                  const Icon(CupertinoIcons.gift_fill, size: 18, color: _sub),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Live gifts appear to everyone in the room.',
                      style: giftText(_sub, 8.8, FontWeight.w400),
                    ),
                  ),
                ],
              ),
              color: const Color(0xFF141B3A),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(Widget child, {Color color = const Color(0xFF1E294D)}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2C3966)),
        ),
        child: child,
      );
}

/// The gift grows into place with stars around it.
class _GiftBurst extends StatelessWidget {
  const _GiftBurst(this.gift, {required this.gold});
  final VhGift gift;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    Widget ring(double size, Color color, Widget? child) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: child,
        );
    // Left, top, size, sparkle (or star) and colour of each light.
    const lights = [
      (43.0, 36.0, 22.0, true, giftGold),
      (251.0, 62.0, 24.0, true, giftGold),
      (21.0, 112.0, 18.0, false, Colors.white),
      (273.0, 168.0, 18.0, false, giftGold),
      (59.0, 194.0, 18.0, true, Colors.white),
      (229.0, 20.0, 16.0, false, giftGold),
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (context, value, _) => SizedBox(
        width: 300,
        height: 240,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Behind the text too, so it is taller than this box.
            Positioned(top: 0, child: ring(300, const Color(0xFF0E1A3D), null)),
            Positioned(
              top: 28,
              child: Transform.scale(
                scale: 0.4 + 0.6 * Curves.elasticOut.transform(value),
                child: ring(
                  178,
                  giftGold.withValues(alpha: 0.11),
                  ring(
                    134,
                    giftGold.withValues(alpha: 0.16),
                    GiftOrb(gift, size: 100, gold: gold, shine: false),
                  ),
                ),
              ),
            ),
            for (final (left, top, size, sparkle, color) in lights)
              Positioned(
                left: left,
                top: top,
                child: Opacity(
                  opacity: value,
                  child: Icon(
                    sparkle ? Icons.auto_awesome : Icons.star_rounded,
                    size: size,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Stories

/// G24 · Asks over the story whether to send a Golden Crown, then sends it.
/// Null when nothing was sent.
Future<SentGift?> sendStoryGift(
  BuildContext context,
  WidgetRef ref, {
  required GiftPerson to,
}) async {
  final gift = GiftSeed.gifts.first;
  final balance = ref.read(walletControllerProvider).coins;
  final sure = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cancel',
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 220),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(animation),
        child: child,
      ),
    ),
    pageBuilder: (_, _, _) =>
        _StoryGiftCard(gift: gift, to: to, balance: balance),
  );
  if (sure != true || !context.mounted) return null;

  final (result, sent) = sendGiftNow(ref, gift: gift, to: to);
  if (result != GiftResult.needCoins) return sent;
  final choice =
      await showLowCoins(context, balance: balance, cost: gift.coins);
  if (!context.mounted) return null;
  switch (choice) {
    case LowCoinsChoice.addCoins:
      await context.push(Routes.wallet);
      return null;
    case LowCoinsChoice.anotherGift:
      return showGiftSheet(context, to: to, live: true);
    case null:
      return null;
  }
}

class _StoryGiftCard extends StatelessWidget {
  const _StoryGiftCard({
    required this.gift,
    required this.to,
    required this.balance,
  });
  final VhGift gift;
  final GiftPerson to;
  final num balance;

  @override
  Widget build(BuildContext context) {
    const sub = Color(0xFFA7B1D0);
    final after = balance - gift.coins;
    return SafeArea(
      child: Align(
        alignment: const Alignment(0, 0.12),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 342),
            child: Material(
              color: const Color(0xFF141B30),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFF2C3966)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 21),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GiftOrb(gift, size: 56, ring: 8, gold: true),
                    const SizedBox(height: 4),
                    Text(
                      'Send a ${gift.name}?',
                      textAlign: TextAlign.center,
                      style: giftText(Colors.white, 13.2, FontWeight.w700),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'to ${to.name} · Story reply',
                      textAlign: TextAlign.center,
                      style: giftText(sub, 9.3, FontWeight.w400),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: const BoxConstraints(minHeight: 26),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E294D),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CoinDot(8),
                          const SizedBox(width: 4),
                          Text(
                            coinText(gift.coins),
                            style: giftText(giftGold, 8.8, FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      after < 0
                          ? 'You have ${coinText(balance)}'
                          : 'Wallet ${coinChange(balance, after)} Coins',
                      textAlign: TextAlign.center,
                      style: giftText(sub, 9.3, FontWeight.w400),
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        Expanded(
                          flex: 14,
                          child: GiftPlainButton(
                            label: 'Cancel',
                            look: GiftLook.live,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 15,
                          child: GiftWideButton(
                            label: 'Send Gift',
                            height: 42,
                            gradient: giftGoldGradient,
                            color: const Color(0xFF0B1B3F),
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
