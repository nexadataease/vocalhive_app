// S01 · Main Vocal Studio — Figma frame 197:5649 (page Vocalstudio 141:31918).
// Header with coin balance, notifications and avatar; hero songwriting card; feature grid
// (Songwriting, Lyrics Generator, Music Generation, Voice Studio, Beat Generation, Mastering,
// My Studio Library, Studio Wallet, Publish, Distribution); recent work; Studio More menu.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_logo.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/studio_seed.dart';

class StudioHomeScreen extends ConsumerWidget {
  const StudioHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final coins = ref.watch(walletControllerProvider).coins;

    return Scaffold(
      appBar: VhTopBar(
        showBack: true,
        onBack: () => context.go(Routes.home),
        title: null,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.toll_rounded, size: 15, color: vh.brandGold),
                const SizedBox(width: 4),
                Text(VhFormat.compact(coins), style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          VhIconButton(
            icon: Icons.notifications_none_rounded,
            filled: false,
            badge: 2,
            semanticLabel: 'Studio notifications',
            onPressed: () => context.push('/studio/screen/S07'),
          ),
          VhAvatar(
            image: 'assets/images/avatar-user.jpg',
            size: 34,
            onTap: () => _showMore(context),
            semanticLabel: 'Studio profile menu',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        children: [
          const VhLogo(size: 30, showTagline: true, tile: false, wordmarkSize: 19),
          const SizedBox(height: 12),
          // Hero card from frame 197:5649
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: vh.groupBlue),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: vh.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.edit_note, color: vh.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Songwriting', style: VhTypography.h2(vh.white)),
                          Text(
                            'Turn raw ideas into powerful songs with AI',
                            style: VhTypography.caption(vh.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.graphic_eq, color: vh.brandGold, size: 30),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: VhPrimaryButton(
                        label: 'Start Writing Now',
                        height: 42,
                        gradient: false,
                        onPressed: () => context.push(Routes.studioSongwriting),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: VhSecondaryButton(
                        label: 'Lyrics Generator',
                        height: 42,
                        onPressed: () => context.push(Routes.studioLyrics),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: VhCard(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.studioWallet),
                  child: Row(
                    children: [
                      Icon(Icons.toll_rounded, color: vh.brandGold, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('V-Coin balance', style: VhTypography.caption(vh.textSecondary)),
                            Text('${VhFormat.thousands(coins)} coins', style: VhTypography.bodyStrong(vh.textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VhCard(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.studioScreen.replaceFirst(':code', 'S07')),
                  child: Row(
                    children: [
                      Icon(Icons.schedule, color: vh.brandBlue, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recent sessions', style: VhTypography.caption(vh.textSecondary)),
                            Text('4 projects', style: VhTypography.bodyStrong(vh.textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('AI Studio Tools', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: StudioSeed.features.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              mainAxisExtent: 92,
            ),
            itemBuilder: (context, i) {
              final f = StudioSeed.features[i];
              final colors = switch (f.gradientKey) {
                'navy' => vh.groupNavy,
                'orange' => vh.groupOrange,
                'green' => vh.groupGreen,
                _ => vh.groupBlue,
              };
              return InkWell(
                onTap: () => context.push(f.route),
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(colors: colors),
                      ),
                      child: Icon(f.icon, color: vh.white, size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: VhTypography.caption(vh.textPrimary).copyWith(fontSize: 11, fontWeight: FontWeight.w600, height: 1.15),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          VhSectionHeader(
            title: 'Recent Projects',
            onAction: () => context.push(Routes.studioLibrary),
          ),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final p in StudioSeed.library)
                  VhListTile(
                    title: p.title,
                    subtitle: '${p.meta} · ${p.kind} · ${p.duration}',
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(colors: vh.groupBlue),
                      ),
                      child: Icon(Icons.music_note, color: vh.white, size: 20),
                    ),
                    onTap: () => context.push('/studio/screen/S45'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          VhSectionHeader(title: 'Lyric Templates', onAction: () => context.push('/studio/screen/S05')),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: StudioSeed.templates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final t = StudioSeed.templates[i];
                return VhCard(
                  width: 130,
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () {
                    context.push(Routes.studioLyrics);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                      Text(t.$2, style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: vh.bgBase,
            border: Border(top: BorderSide(color: vh.border)),
          ),
          child: Row(
            children: [
              _StudioNavItem(icon: Icons.home_rounded, label: 'Home', active: true, onTap: () {}),
              _StudioNavItem(icon: Icons.edit_note, label: 'Songwriting', active: false, onTap: () => context.push(Routes.studioSongwriting)),
              _StudioNavItem(icon: Icons.text_fields, label: 'Lyrics', active: false, onTap: () => context.push(Routes.studioLyrics)),
              _StudioNavItem(icon: Icons.music_note, label: 'Generate', active: false, onTap: () => context.push(Routes.studioGeneration)),
              _StudioNavItem(icon: Icons.menu, label: 'More', active: false, onTap: () => _showMore(context)),
            ],
          ),
        ),
      ),
    );
  }

  void _showMore(BuildContext context) {
    showVhSheet<void>(
      context: context,
      builder: (sheetContext) => VhSheet(
        title: 'Studio menu',
        child: Column(
          children: [
            VhListTile(title: 'My Studio Library', icon: Icons.library_music, showChevron: false, onTap: () {
              Navigator.of(sheetContext).pop();
              context.push(Routes.studioLibrary);
            }),
            VhListTile(title: 'Studio Wallet', icon: Icons.account_balance_wallet_outlined, showChevron: false, onTap: () {
              Navigator.of(sheetContext).pop();
              context.push(Routes.studioWallet);
            }),
            VhListTile(title: 'Studio Settings', icon: Icons.settings_outlined, showChevron: false, onTap: () {
              Navigator.of(sheetContext).pop();
              context.push(Routes.studioSettings);
            }),
            VhListTile(title: 'Admin Console', icon: Icons.admin_panel_settings_outlined, showChevron: false, onTap: () {
              Navigator.of(sheetContext).pop();
              context.push('/studio/screen/S54');
            }),
            VhListTile(title: 'Help', icon: Icons.help_outline, showChevron: false, onTap: () {
              Navigator.of(sheetContext).pop();
              context.push(Routes.settingsHelp);
            }),
          ],
        ),
      ),
    );
  }
}

class _StudioNavItem extends StatelessWidget {
  const _StudioNavItem({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = active ? vh.brandBlue : vh.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.badge(color).copyWith(fontSize: 9.5)),
          ],
        ),
      ),
    );
  }
}
