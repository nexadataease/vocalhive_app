// More gift pages — Figma: Creator Profile Gifting G22, Communities & Events
// G25, Wallet Gift History G26 and Creator Gift Statistics G27.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/reels/reels_screen.dart'
    show reelFollowsProvider;
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../../domain/gift.dart';
import '../providers/gifting_controller.dart';
import 'gift_screens.dart';
import 'gift_sheets.dart';
import 'gift_widgets.dart';

const _heroGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [Color(0xFF0B36CC), Color(0xFF1558E8)],
);
const _heroSub = Color(0xFFDCE7FF);
const _navy = Color(0xFF0B1B3F);

// -------------------------------------------------------------- Shared parts

/// Title with Back and the menu button, the page below it and the bottom bar.
class _GiftPage extends StatelessWidget {
  const _GiftPage({
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String title;
  final String subtitle;
  final List<Widget> children;

  void _openMenu(BuildContext context) {
    final vh = context.vh;
    showVhSheet<void>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Gifts',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (icon, label, route) in const [
                (Icons.card_giftcard, 'Gift Gallery', Routes.gifting),
                (Icons.receipt_long, 'Gift History', Routes.giftHistory),
                (Icons.bar_chart, 'Gift Statistics', Routes.giftStatistics),
                (Icons.leaderboard, 'Gift Leaderboard', Routes.giftLeaderboard),
                (Icons.event, 'Event Gifts', Routes.giftEvent),
              ])
                ListTile(
                  leading: Icon(icon, color: vh.brandBlue),
                  title: Text(
                    label,
                    style: giftText(vh.textPrimary, 14, FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    context.push(route);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    return Scaffold(
      backgroundColor: context.vh.bgSurface,
      bottomNavigationBar: giftBottomBar(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 10),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.home),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints.tightFor(width: 38, height: 38),
                    icon: Icon(
                      CupertinoIcons.chevron_left,
                      size: 20,
                      color: look.text,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: giftText(look.text, 14.2, FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: giftText(look.subText, 8.6, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  RoundGiftButton(
                    icon: Icons.menu_rounded,
                    label: 'Gift menu',
                    look: look,
                    size: 34,
                    onTap: () => _openMenu(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
    this.minHeight = 0,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(
        color: look.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: look.border),
      ),
      child: child,
    );
  }
}

/// Pale box with the (i) sign.
class _InfoNote extends StatelessWidget {
  const _InfoNote(this.text, {this.height = 1.21});
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: context.vh.bgSurfaceBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.info_rounded, size: 14, color: context.vh.brandBlue),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: giftText(context.vh.textSecondary, 8.5, FontWeight.w400)
                    .copyWith(height: height),
              ),
            ),
          ],
        ),
      );
}

/// Pale circle in the corner of a blue card.
class _Bubble extends StatelessWidget {
  const _Bubble(this.size, {this.child});
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: child,
      );
}

/// Gold ball, name and a small line. Used on the gift wall and for events.
class _GoldTile extends StatelessWidget {
  const _GoldTile({
    required this.gift,
    required this.name,
    required this.line,
    required this.lineColor,
    required this.lineWeight,
    required this.nameGap,
    required this.lineGap,
    this.onTap,
  });
  final VhGift gift;
  final String name;
  final String line;
  final Color lineColor;
  final FontWeight lineWeight;
  final double nameGap;
  final double lineGap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    Widget fit(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
    return Semantics(
      button: onTap != null,
      label: '$name, $line',
      child: ExcludeSemantics(
        child: Material(
          color: look.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: look.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              children: [
                const SizedBox(height: 3),
                GiftOrb(gift, size: 40, ring: 5, gold: true),
                SizedBox(height: nameGap),
                fit(
                  Text(name, style: giftText(look.text, 7.6, FontWeight.w700)),
                ),
                SizedBox(height: lineGap),
                fit(Text(line, style: giftText(lineColor, 7, lineWeight))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens "Insufficient Balance" and goes where the person chooses.
Future<void> _askForCoins(BuildContext context, num balance, int cost) async {
  final choice = await showLowCoins(context, balance: balance, cost: cost);
  if (choice == LowCoinsChoice.addCoins && context.mounted) {
    await context.push(Routes.wallet);
  }
}

// G22 · Creator Profile Gifting (390 x 844).
class CreatorGiftScreen extends ConsumerStatefulWidget {
  const CreatorGiftScreen({super.key, this.name});

  /// The first person in GiftSeed.people when null.
  final String? name;

  @override
  ConsumerState<CreatorGiftScreen> createState() => _CreatorGiftScreenState();
}

class _CreatorGiftScreenState extends ConsumerState<CreatorGiftScreen> {
  /// The gift that was just sent from this page.
  SentGift? _sent;

  Future<void> _sendGift(GiftPerson person) async {
    final sent = await showGiftSheet(context, to: person);
    if (sent != null && mounted) setState(() => _sent = sent);
  }

  void _message(GiftPerson person) {
    final name = person.name.toLowerCase();
    for (final chat in ref.read(conversationsProvider)) {
      if (chat.name.toLowerCase() == name) {
        context.push('/messages/${chat.id}');
        return;
      }
    }
    context.push(Routes.messages);
  }

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final person = GiftSeed.person(widget.name);
    final isAda = person.name == 'Ada Vibes';
    final live = ref.watch(walletControllerProvider.select((w) => w.isLive));
    final follows = ref.watch(reelFollowsProvider).contains(person.name);

    // The wall: sample gifts, plus everything sent since the app opened.
    final wall = <String, (String, int)>{
      if (!live)
        for (final (id, name, count) in GiftSeed.wall) id: (name, count),
    };
    var total = live ? 0 : GiftSeed.giftsReceived;
    for (final record
        in ref.watch(giftingControllerProvider.select((s) => s.sent))) {
      if (record.counterparty != person.name) continue;
      final (name, count) = wall[record.giftId] ?? (record.giftName, 0);
      wall[record.giftId] = (name, count + record.quantity);
      total += record.quantity;
    }

    final about = isAda
        ? 'Singer & songwriter. Live every Friday at 9 PM.\n'
            'Send a gift to support my shows!'
        : 'Send a gift to support my work!';
    final line = isAda
        ? 'Singer · Creator · 128K followers'
        : [person.handle, person.details].where((t) => t.isNotEmpty).join(' · ');

    return _GiftPage(
      title: 'Creator Profile',
      subtitle: 'Public profile · Gift wall',
      children: [
        Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: _heroGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              const Positioned(right: 4, top: 16, child: _Bubble(120)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: GiftFace(person: person, size: 48),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: giftText(Colors.white, 16, FontWeight.w700),
                          ),
                          if (line.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              line,
                              style: giftText(_heroSub, 9.3, FontWeight.w400),
                            ),
                          ],
                          if (isAda) ...[
                            const SizedBox(height: 9),
                            Container(
                              constraints: const BoxConstraints(minHeight: 22),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: giftGoldGradient,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Text(
                                'Top Creator',
                                style: giftText(_navy, 8.2, FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 104,
              child: _ProfileButton(
                label: follows ? 'Following' : 'Follow',
                onTap: () =>
                    ref.read(reelFollowsProvider.notifier).toggle(person.name),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 104,
              child: _ProfileButton(
                label: 'Message',
                onTap: () => _message(person),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 134,
              child: _ProfileButton(
                label: 'Send Gift',
                filled: true,
                onTap: () => _sendGift(person),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Panel(
          minHeight: 86,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About', style: giftText(look.text, 9.8, FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                about,
                style: giftText(look.subText, 9.2, FontWeight.w400)
                    .copyWith(height: 1.85),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(right: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Gift Wall',
                  style: giftText(look.text, 13, FontWeight.w700),
                ),
              ),
              Text(
                '${VhFormat.thousands(total)} gifts',
                style: giftText(look.subText, 8.5, FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (wall.isEmpty)
          _Panel(
            child: Text(
              'No gifts yet. Be the first to send one.',
              style: giftText(look.subText, 9.5, FontWeight.w400),
            ),
          )
        else
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 7,
              mainAxisSpacing: 12,
              // Room for larger text sizes.
              mainAxisExtent: 74 + MediaQuery.textScalerOf(context).scale(26),
            ),
            children: [
              for (final MapEntry(key: id, value: (name, count))
                  in wall.entries)
                _GoldTile(
                  gift: GiftSeed.byId(id),
                  name: name,
                  line: '×$count',
                  lineColor: look.subText,
                  lineWeight: FontWeight.w400,
                  nameGap: 5,
                  lineGap: 5,
                ),
            ],
          ),
        if (_sent case final sent?) ...[
          const SizedBox(height: 14),
          _SentBanner(sent),
        ],
      ],
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({
    required this.label,
    required this.onTap,
    this.filled = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 40,
          decoration: BoxDecoration(
            color: filled ? null : look.card,
            gradient: filled ? giftBlueGradient : null,
            borderRadius: BorderRadius.circular(14),
            border: filled ? null : Border.all(color: look.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                style: giftText(
                  filled ? Colors.white : look.text,
                  9.8,
                  FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Green "Gift sent successfully!" box.
class _SentBanner extends StatelessWidget {
  const _SentBanner(this.sent);
  final SentGift sent;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: dark
              ? giftGreen.withValues(alpha: 0.14)
              : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dark ? giftGreen : const Color(0xFF86EFAC),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: giftGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gift sent successfully!',
                    style: giftText(look.text, 10.8, FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${sent.gift.name} ×${sent.quantity} · '
                    'Wallet ${coinText(sent.after)}',
                    style: giftText(look.subText, 9.2, FontWeight.w400),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// G25 · Communities & Events (390 x 844).
class EventGiftScreen extends ConsumerStatefulWidget {
  const EventGiftScreen({super.key});

  @override
  ConsumerState<EventGiftScreen> createState() => _EventGiftScreenState();
}

class _EventGiftScreenState extends ConsumerState<EventGiftScreen> {
  static const _event = GiftSeed.event;
  var _giftId = _event.giftIds.first;
  var _count = 1;

  void _contribute(VhGift gift) {
    final balance = ref.read(walletControllerProvider).coins;
    final (result, sent) = sendGiftNow(
      ref,
      gift: gift,
      to: GiftPerson(_event.name),
      quantity: _count,
    );
    switch (result) {
      case GiftResult.sent:
        setState(() => _count = 1);
        giftNotice(
          context,
          'Thank you! You gave ${coinText(sent!.cost)} to ${_event.name}.',
        );
      case GiftResult.needCoins:
        _askForCoins(context, balance, gift.coins * _count);
      case GiftResult.refused:
        break; // The app says why at the bottom of the screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final gift = GiftSeed.byId(_giftId);
    final cost = gift.coins * _count;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final after = coins - cost;
    final given = ref
        .watch(giftingControllerProvider.select((s) => s.sent))
        .where((record) => record.counterparty == _event.name)
        .fold(0, (sum, record) => sum + record.coins);
    final raised = _event.raised + given;
    final part = (raised / _event.goal).clamp(0.0, 1.0);

    return _GiftPage(
      title: _event.name,
      subtitle: 'Community Event · ${_event.time}',
      children: [
        Container(
          height: 118,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: _heroGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -2,
                top: 12,
                child: _Bubble(
                  92,
                  child: Icon(
                    CupertinoIcons.music_note_2,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned.fill(
                right: 92,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _event.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: giftText(Colors.white, 15, FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Hosted by ${_event.host}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: giftText(_heroSub, 9.2, FontWeight.w400),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        spacing: 8,
                        children: [
                          for (final label in [
                            '${_event.going} going',
                            _event.entry,
                          ])
                            Container(
                              constraints: const BoxConstraints(
                                minHeight: 24,
                                minWidth: 82,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: giftText(_navy, 8.2, FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Panel(
          minHeight: 86,
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Community Gift Goal',
                      style: giftText(look.text, 10, FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${VhFormat.thousands(raised)} / ${coinText(_event.goal)}',
                    style: giftText(look.accent, 8.4, FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 13),
              _GiftBar(part, gradient: giftBlueGradient),
              const SizedBox(height: 7),
              Text(
                '${(part * 100).floor()}% funded · ${_event.daysLeft} days left',
                style: giftText(look.subText, 8.5, FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Choose a Gift',
                  style: giftText(look.text, 13, FontWeight.w700),
                ),
              ),
              Text(
                'Event gifts',
                style: giftText(look.subText, 8.5, FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _chosenGift(look, gift, cost),
        const SizedBox(height: 10),
        Row(
          spacing: 7,
          children: [
            for (final id in _event.giftIds)
              if (id != _giftId)
                Expanded(
                  child: SizedBox(
                    height: 60 + MediaQuery.textScalerOf(context).scale(24),
                    child: _GoldTile(
                      gift: GiftSeed.byId(id),
                      name: GiftSeed.byId(id).name,
                      line: coinText(GiftSeed.byId(id).coins),
                      lineColor: look.price,
                      lineWeight: FontWeight.w700,
                      nameGap: 3,
                      lineGap: 3,
                      onTap: () => setState(() {
                        _giftId = id;
                        _count = 1;
                      }),
                    ),
                  ),
                ),
          ],
        ),
        const SizedBox(height: 18),
        _Panel(
          minHeight: 132,
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 20),
          child: Column(
            children: [
              _line(look, 'Your contribution', coinText(cost), look.text),
              const SizedBox(height: 9),
              _line(
                look,
                'Wallet balance',
                after < 0
                    ? 'You have ${coinText(coins)}'
                    : '${coinChange(coins, after)} Coins',
                after < 0 ? giftRed : look.accent,
              ),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: look.border),
              const SizedBox(height: 11),
              GiftWideButton(
                label: 'Contribute ${coinText(cost)}',
                height: 44,
                onPressed: () => _contribute(gift),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Gifts support the event. Coins are never cash.',
          textAlign: TextAlign.center,
          style: giftText(look.subText, 8.4, FontWeight.w400),
        ),
      ],
    );
  }

  Widget _line(GiftLook look, String name, String value, Color color) =>
      Padding(
        padding: const EdgeInsets.only(right: 5),
        child: Row(
          children: [
            Text(name, style: giftText(look.subText, 9.3, FontWeight.w400)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: giftText(color, 9.3, FontWeight.w700),
              ),
            ),
          ],
        ),
      );

  Widget _chosenGift(GiftLook look, VhGift gift, int cost) {
    Widget step(String sign, String label, int value) {
      final allowed = value >= 1 && value <= GiftingController.maxQuantity;
      return Semantics(
        button: true,
        enabled: allowed,
        label: label,
        child: InkWell(
          onTap: allowed ? () => setState(() => _count = value) : null,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 32,
            height: 28,
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  sign,
                  style: giftText(
                    allowed ? look.text : look.subText.withValues(alpha: 0.5),
                    13,
                    FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      padding: const EdgeInsets.fromLTRB(13, 10, 14, 10),
      decoration: BoxDecoration(
        color: look.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: look.accent, width: 2),
      ),
      child: Row(
        children: [
          GiftOrb(gift, size: 56, ring: 8, gold: true),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          gift.name,
                          style: giftText(look.text, 12.3, FontWeight.w700),
                        ),
                      ),
                    ),
                    Text(
                      'Total',
                      style: giftText(look.subText, 8.4, FontWeight.w400),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${gift.id == 'g1' ? 'Top gift · ' : ''}'
                        '${coinText(gift.coins)}',
                        style: giftText(look.subText, 8.6, FontWeight.w400),
                      ),
                    ),
                    Text(
                      coinText(cost),
                      style: giftText(look.price, 11, FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Material(
                  color: look.round,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      step('−', 'Fewer', _count - 1),
                      SizedBox(
                        width: 28,
                        child: Text(
                          '$_count',
                          textAlign: TextAlign.center,
                          style: giftText(look.text, 10, FontWeight.w700),
                        ),
                      ),
                      step('+', 'More', _count + 1),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress bar. [part] is between 0 and 1.
class _GiftBar extends StatelessWidget {
  const _GiftBar(this.part, {required this.gradient});
  final double part;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => Container(
        height: 8,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: context.vh.bgSurfaceBlue,
          borderRadius: BorderRadius.circular(4),
        ),
        child: FractionallySizedBox(
          widthFactor: part,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
}

// G26 · Wallet Gift History (390 x 844).
class GiftHistoryScreen extends ConsumerStatefulWidget {
  const GiftHistoryScreen({super.key});

  @override
  ConsumerState<GiftHistoryScreen> createState() => _GiftHistoryScreenState();
}

class _GiftHistoryScreenState extends ConsumerState<GiftHistoryScreen> {
  /// Shows everything when null.
  CoinKind? _kind;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final vh = context.vh;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final entries = [
      for (final entry in ref.watch(coinHistoryProvider))
        if (_kind == null || entry.kind == _kind) entry,
    ];

    return _GiftPage(
      title: 'My Coin Wallet',
      subtitle: 'Gift transaction history',
      children: [
        Container(
          height: 104,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: _heroGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              const Positioned(right: 20, top: 8, child: _Bubble(70)),
              Positioned.fill(
                right: 110,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Balance',
                        style: giftText(_heroSub, 9.2, FontWeight.w400),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const CoinDot(18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                coinText(coins),
                                style: giftText(
                                  Colors.white,
                                  20,
                                  FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Coins are virtual. They are never cash.',
                            style: giftText(_heroSub, 7.5, FontWeight.w400),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 14,
                top: 42,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(Routes.wallet),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 19,
                        vertical: 9,
                      ),
                      child: Text(
                        '+ Add Coins',
                        style: giftText(_navy, 8.6, FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 6,
            children: [
              for (final (kind, label) in const [
                (null, 'All'),
                (CoinKind.sent, 'Gifts Sent'),
                (CoinKind.received, 'Gifts Received'),
                (CoinKind.purchase, 'Coin Purchases'),
              ])
                _HistoryTab(
                  label: label,
                  selected: kind == _kind,
                  onTap: () => setState(() => _kind = kind),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (entries.isEmpty)
          _Panel(
            minHeight: 68,
            child: Text(
              'Nothing here yet.',
              style: giftText(vh.textSecondary, 10, FontWeight.w400),
            ),
          ),
        for (final entry in entries) ...[
          _CoinRow(entry),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        const _InfoNote(
          'Coins from received gifts are never cash.\n'
          'Use Coins for gifts only. Coins cannot be withdrawn.',
          height: 1.85,
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 16.5, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? null : look.card,
            gradient: selected ? giftBlueGradient : null,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? Colors.transparent : look.border,
            ),
          ),
          child: Text(
            label,
            style: giftText(
              selected ? Colors.white : look.subText,
              8.5,
              selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  const _CoinRow(this.entry);
  final CoinEntry entry;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final color = entry.change > 0 ? giftGreen : const Color(0xFFB45309);
    final icon = switch (entry.kind) {
      CoinKind.sent || CoinKind.received => CupertinoIcons.gift_fill,
      CoinKind.purchase => Icons.credit_card,
      CoinKind.other => Icons.toll,
    };
    final sign = entry.change > 0 ? '+' : '−';
    return _Panel(
      minHeight: 68,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: entry.change > 0
                    ? giftGreen.withValues(alpha: 0.16)
                    : const Color(0xFFF5A624).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: giftText(look.text, 10, FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  entry.details,
                  style: giftText(look.subText, 8.6, FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${VhFormat.thousands(entry.change.abs())}',
                style: giftText(
                  entry.change > 0 ? giftGreen : look.price,
                  10.8,
                  FontWeight.w700,
                ),
              ),
              if (entry.balance case final balance?) ...[
                const SizedBox(height: 5),
                Text(
                  'Balance ${VhFormat.thousands(balance)}',
                  style: giftText(look.subText, 8.5, FontWeight.w400),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// G27 · Creator Gift Statistics (390 x 844).
class GiftStatisticsScreen extends ConsumerWidget {
  const GiftStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = GiftLook.of(context);
    const title = 'Gift Statistics';
    const subtitle = 'Creator dashboard';

    // The sample numbers are for the demo only, never for a real member.
    if (ref.watch(walletControllerProvider.select((w) => w.isLive))) {
      return _GiftPage(
        title: title,
        subtitle: subtitle,
        children: [
          _Panel(
            child: Text(
              'Your gift statistics are not available yet.',
              style: giftText(look.subText, 10, FontWeight.w400),
            ),
          ),
        ],
      );
    }

    return _GiftPage(
      title: title,
      subtitle: subtitle,
      children: [
        _Panel(
          minHeight: 112,
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _total(
                        look,
                        'Total Gifts Received',
                        GiftSeed.giftsReceived,
                      ),
                    ),
                    VerticalDivider(width: 1, thickness: 1, color: look.border),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _total(
                        look,
                        'Total Coins Earned',
                        GiftSeed.coinsEarned,
                        coin: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Gift coins only · separate from cash earnings',
                style: giftText(look.subText, 8.3, FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Panel(
          padding: const EdgeInsets.fromLTRB(13, 11, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Most Popular Gifts',
                style: giftText(look.text, 11, FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final (id, count) in GiftSeed.popular)
                _popular(look, GiftSeed.byId(id), count),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Panel(
          padding: const EdgeInsets.fromLTRB(13, 11, 12, 23),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Top Gifters',
                      style: giftText(look.text, 11, FontWeight.w700),
                    ),
                  ),
                  Text(
                    'This month',
                    style: giftText(look.subText, 8.4, FontWeight.w400),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final (index, person)
                  in GiftSeed.leaderboard.take(3).indexed)
                _gifter(look, index, person),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Recent Gifts',
          style: giftText(look.text, 11, FontWeight.w700),
        ),
        const SizedBox(height: 7),
        _Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (final (id, count, from, time, note) in GiftSeed.recent)
                  _recent(context, look, GiftSeed.byId(id), count, from, time,
                      note),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const _InfoNote('Gift coins are separate from withdrawable cash.'),
      ],
    );
  }

  Widget _total(GiftLook look, String name, int value, {bool coin = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: giftText(look.subText, 8.5, FontWeight.w400)),
          const SizedBox(height: 6),
          Row(
            children: [
              if (coin) ...[const CoinDot(16), const SizedBox(width: 6)],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    VhFormat.thousands(value),
                    style: giftText(look.text, 22, FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
      );

  Widget _popular(GiftLook look, VhGift gift, int count) {
    final part = count / GiftSeed.giftsReceived;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          GiftOrb(gift, size: 30, gold: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        gift.name,
                        style: giftText(look.text, 9.2, FontWeight.w700),
                      ),
                    ),
                    Text(
                      '$count gifts · ${(part * 100).round()}%',
                      style: giftText(look.subText, 8.4, FontWeight.w400),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 33),
                  child: _GiftBar(
                    part,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF5A624), giftGold],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gifter(GiftLook look, int index, GiftRanking person) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const [
                  giftGold,
                  Color(0xFFD1D5DB),
                  Color(0xFFF2B07B),
                ][index],
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                style: giftText(_navy, 10, FontWeight.w700),
              ),
            ),
            const SizedBox(width: 10),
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
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                person.name,
                style: giftText(look.text, 9.2, FontWeight.w700),
              ),
            ),
            const CoinDot(10),
            const SizedBox(width: 6),
            Text(
              VhFormat.thousands(person.coins),
              style: giftText(look.price, 9.2, FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _recent(
    BuildContext context,
    GiftLook look,
    VhGift gift,
    int count,
    String from,
    String time,
    String note,
  ) =>
      InkWell(
        onTap: () => context.push(
          Uri(
            path: Routes.receivedGift,
            queryParameters: {
              'gift': gift.id,
              'from': from,
              'count': '$count',
              if (note.isNotEmpty) 'note': note,
            },
          ).toString(),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 5, 13, 5),
          child: Row(
            children: [
              GiftOrb(gift, size: 26, gold: true),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${gift.name} ×$count from ${from.split(' ').first}',
                      style: giftText(look.text, 8.7, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: giftText(look.subText, 7.6, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+${VhFormat.thousands(gift.coins * count)}',
                style: giftText(giftGreen, 9.2, FontWeight.w700),
              ),
            ],
          ),
        ),
      );
}
