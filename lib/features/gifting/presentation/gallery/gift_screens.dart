// Gifting screens — frames: Category grids 70:11071, Received Gift 78:12402,
// Creator Profile Gifting 78:12420, Gift Confirmation 88:13303, Insufficient Balance
// 88:13304, Successful Delivery 88:13305, Gift Leaderboard 88:13308, Wallet Gift History 78:12444.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../providers/gifting_controller.dart';

List<Color> giftGradient(VhColors vh, String key) {
  switch (key) {
    case 'gold':
      return [vh.brandGold, vh.brandOrange];
    case 'orange':
      return vh.groupOrange;
    case 'navy':
      return vh.groupNavy;
    case 'green':
      return vh.groupGreen;
    default:
      return vh.groupBlue;
  }
}

class GiftGalleryScreen extends ConsumerWidget {
  const GiftGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(giftingControllerProvider);
    final controller = ref.read(giftingControllerProvider.notifier);
    final wallet = ref.watch(walletControllerProvider);
    final gifts = state.category == 'All'
        ? GiftSeed.gifts
        : GiftSeed.gifts.where((g) => g.category == state.category).toList();

    return Scaffold(
      appBar: VhTopBar(
        title: 'Gifts',
        subtitle: 'Send V-Coin gifts to creators',
        actions: [
          VhIconButton(
            icon: Icons.leaderboard_outlined,
            filled: false,
            semanticLabel: 'Gift leaderboard',
            onPressed: () => context.push(Routes.giftLeaderboard),
          ),
          VhIconButton(
            icon: Icons.history,
            filled: false,
            semanticLabel: 'Gift history',
            onPressed: () => context.push(Routes.giftHistory),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Row(
              children: [
                Icon(Icons.toll_rounded, color: vh.brandGold, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('V-Coin balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                ),
                Text(VhFormat.thousands(wallet.coins), style: VhTypography.h2(vh.white)),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: vh.brandGold,
                    minimumSize: const Size(44, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => context.push(Routes.wallet),
                  child: const Text('Buy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: GiftSeed.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final c = GiftSeed.categories[i];
                return VhChip(
                  label: c,
                  selected: state.category == c,
                  onTap: () => controller.selectCategory(c),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gifts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, i) {
              final gift = gifts[i];
              return Material(
                color: vh.bgBase,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: vh.border),
                ),
                child: InkWell(
                  onTap: () => context.push('/gifts/send/${gift.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: giftGradient(vh, gift.gradientKey)),
                          ),
                          child: Icon(gift.icon, color: vh.white, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          gift.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: VhTypography.caption(vh.textPrimary).copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.toll_rounded, size: 11, color: vh.brandGold),
                            const SizedBox(width: 2),
                            Text('${gift.coins}', style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(
                  title: 'Received gifts',
                  subtitle: '78:12402 · Vocalhive · Received Gift',
                  icon: Icons.card_giftcard,
                  onTap: () => context.push('/gifts/screen/78:12402'),
                ),
                VhListTile(
                  title: 'Gift rankings',
                  subtitle: 'Creator gift statistics',
                  icon: Icons.emoji_events_outlined,
                  onTap: () => context.push(Routes.giftLeaderboard),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SendGiftScreen extends ConsumerStatefulWidget {
  const SendGiftScreen({super.key, required this.giftId});
  final String giftId;

  @override
  ConsumerState<SendGiftScreen> createState() => _SendGiftScreenState();
}

class _SendGiftScreenState extends ConsumerState<SendGiftScreen> {
  final _note = TextEditingController();
  String _recipient = 'DJ King Zino';

  static const _recipients = ['DJ King Zino', 'Ada Vibes', 'Music Life', 'Vocalhive Official'];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final gift = GiftSeed.byId(widget.giftId);
    final wallet = ref.watch(walletControllerProvider);
    final gifting = ref.watch(giftingControllerProvider);

    if (gifting.status == GiftSendStatus.success) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: giftGradient(vh, gift.gradientKey)),
                  ),
                  child: Icon(gift.icon, color: vh.white, size: 46),
                ),
                const SizedBox(height: 18),
                Text('88:13305 · Successful Delivery', style: VhTypography.badge(vh.brandBlue)),
                const SizedBox(height: 6),
                Text('Gift sent!', style: VhTypography.h1(vh.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  '${gift.name} delivered to $_recipient. ${gift.coins} V-Coins were deducted.',
                  textAlign: TextAlign.center,
                  style: VhTypography.body(vh.textSecondary),
                ),
                const SizedBox(height: 22),
                VhPrimaryButton(
                  label: 'Send another gift',
                  onPressed: () {
                    ref.read(giftingControllerProvider.notifier).resetStatus();
                    context.go(Routes.gifting);
                  },
                ),
                const SizedBox(height: 10),
                VhSecondaryButton(
                  label: 'View gift history',
                  onPressed: () {
                    ref.read(giftingControllerProvider.notifier).resetStatus();
                    context.push(Routes.giftHistory);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (gifting.status == GiftSendStatus.insufficient) {
      return Scaffold(
        appBar: const VhTopBar(title: 'Insufficient Balance', subtitle: '88:13304 · Insufficient Balance'),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: vh.liveRed.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.toll_outlined, color: vh.liveRed, size: 40),
              ),
              const SizedBox(height: 16),
              Text('Not enough V-Coins', style: VhTypography.h2(vh.textPrimary)),
              const SizedBox(height: 6),
              Text(
                '${gift.name} costs ${gift.coins} V-Coins. You have ${wallet.coins} V-Coins. Buy more coins to send this gift.',
                textAlign: TextAlign.center,
                style: VhTypography.body(vh.textSecondary),
              ),
              const SizedBox(height: 20),
              VhPrimaryButton(
                label: 'Buy V-Coins',
                onPressed: () {
                  ref.read(giftingControllerProvider.notifier).resetStatus();
                  context.push(Routes.wallet);
                },
              ),
              const SizedBox(height: 10),
              VhSecondaryButton(
                label: 'Choose another gift',
                onPressed: () {
                  ref.read(giftingControllerProvider.notifier).resetStatus();
                  context.go(Routes.gifting);
                },
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const VhTopBar(title: 'Send Gift', subtitle: '88:13303 · Gift Confirmation'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: giftGradient(vh, gift.gradientKey)),
              ),
              child: Icon(gift.icon, color: vh.white, size: 56),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(gift.name, style: VhTypography.h2(vh.textPrimary))),
          const SizedBox(height: 4),
          Center(child: Text(gift.category, style: VhTypography.caption(vh.brandBlue))),
          const SizedBox(height: 8),
          Center(
            child: Text(
              gift.description,
              textAlign: TextAlign.center,
              style: VhTypography.body(vh.textSecondary),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: vh.bgSurfaceBlue,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.toll_rounded, size: 16, color: vh.brandGold),
                  const SizedBox(width: 4),
                  Text('${gift.coins} V-Coins', style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Send to', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in _recipients)
                VhChip(
                  label: r,
                  selected: _recipient == r,
                  onTap: () => setState(() => _recipient = r),
                ),
            ],
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _note,
            label: 'Message (optional)',
            hint: 'Add a note with your gift',
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('Your V-Coins', style: VhTypography.caption(vh.textSecondary)),
              ),
              Text(VhFormat.thousands(wallet.coins), style: VhTypography.bodyStrong(vh.textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          VhPrimaryButton(
            label: 'Send Gift · ${gift.coins} V-Coins',
            icon: Icons.card_giftcard,
            loading: gifting.status == GiftSendStatus.sending,
            onPressed: () {
              ref.read(giftingControllerProvider.notifier).sendGift(
                    gift.id,
                    _recipient,
                    note: _note.text,
                  );
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Demo mode: gifts do not reach another user account.',
              style: VhTypography.caption(vh.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class GiftHistoryScreen extends StatelessWidget {
  const GiftHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Gift History', subtitle: '78:12444 · Wallet Gift History'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: GiftSeed.history.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final r = GiftSeed.history[i];
          return VhCard(
            radius: 14,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (r.sent ? vh.brandOrange : vh.successGreen).withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    r.sent ? Icons.north_east : Icons.south_west,
                    size: 18,
                    color: r.sent ? vh.brandOrange : vh.successGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.sent ? 'Sent' : 'Received'}: ${r.giftName}',
                        style: VhTypography.bodyStrong(vh.textPrimary),
                      ),
                      Text('${r.counterparty} · ${r.time}', style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                Text(
                  '${r.sent ? '-' : '+'}${r.coins}',
                  style: VhTypography.label(r.sent ? vh.textPrimary : vh.successGreen)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class GiftLeaderboardScreen extends StatelessWidget {
  const GiftLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Gift Leaderboard', subtitle: '88:13308 · Gift Leaderboard'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: GiftSeed.leaderboard.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final rank = GiftSeed.leaderboard[i];
          final isTop = i < 3;
          return VhCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '#${i + 1}',
                    style: VhTypography.cardTitle(isTop ? vh.brandOrange : vh.textSecondary),
                  ),
                ),
                VhAvatar(image: rank.avatarAsset, initials: rank.name, size: 42, ring: isTop),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rank.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                      Text('${rank.gifts} gifts received', style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(VhFormat.thousands(rank.coins), style: VhTypography.bodyStrong(vh.textPrimary)),
                    Text('V-Coins', style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 11)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
