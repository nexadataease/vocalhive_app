// User Profile — Figma frames around 25:2294 (caption "User Profile") and 29:3806 (Profile Popup).
// Media: 29:2648, Media Delete 29:3367, Media Empty 29:3452. Creator Analytics 30:3965.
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
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final feed = ref.watch(feedControllerProvider);
    return Scaffold(
      appBar: VhTopBar(
        title: 'Profile',
        actions: [
          VhIconButton(
            icon: Icons.more_horiz,
            filled: false,
            semanticLabel: 'Profile menu',
            onPressed: () => _showProfileMenu(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Center(child: VhAvatar(image: HomeSeed.userAvatar, size: 92, ring: true)),
          const SizedBox(height: 12),
          Center(child: Text('Vocalhive Member', style: VhTypography.h2(vh.textPrimary))),
          const SizedBox(height: 2),
          Center(child: Text('@you · Connect • Engage • Belong', style: VhTypography.caption(vh.textSecondary))),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'Music lover, creator and contestant. Unmute your world.',
              textAlign: TextAlign.center,
              style: VhTypography.body(vh.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          VhCard(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(child: VhStatTileless(label: 'Posts', value: '${feed.posts.length + 12}')),
                Expanded(child: VhStatTileless(label: 'Followers', value: VhFormat.compact(42100))),
                const Expanded(child: VhStatTileless(label: 'Following', value: '186')),
                const Expanded(child: VhStatTileless(label: 'Gifts', value: '54')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: VhPrimaryButton(
                  label: 'Edit Profile',
                  height: 46,
                  onPressed: () => context.push(Routes.settingsAccount),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VhSecondaryButton(
                  label: 'Share Profile',
                  height: 46,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile link copied.')),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _QuickLink(label: 'Messages', icon: Icons.chat_bubble_outline, onTap: () => context.push(Routes.messages))),
              const SizedBox(width: 10),
              Expanded(child: _QuickLink(label: 'Analytics', icon: Icons.insights_outlined, onTap: () => context.push(Routes.analytics))),
              const SizedBox(width: 10),
              Expanded(child: _QuickLink(label: 'Media', icon: Icons.photo_library_outlined, onTap: () => context.push(Routes.media))),
            ],
          ),
          const SizedBox(height: 20),
          const VhSectionHeader(title: 'My Posts'),
          const SizedBox(height: 8),
          for (final p in feed.posts.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                padding: const EdgeInsets.all(12),
                radius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.meta, style: VhTypography.caption(vh.textSecondary)),
                    const SizedBox(height: 6),
                    Text(p.text, style: VhTypography.body(vh.textPrimary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.favorite_border, size: 16, color: vh.textSecondary),
                        const SizedBox(width: 4),
                        Text(VhFormat.compact(p.likes), style: VhTypography.caption(vh.textSecondary)),
                        const SizedBox(width: 12),
                        Icon(Icons.chat_bubble_outline, size: 16, color: vh.textSecondary),
                        const SizedBox(width: 4),
                        Text('${p.comments}', style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showVhSheet<void>(
      context: context,
      builder: (sheetContext) => VhSheet(
        title: 'Profile options',
        child: Column(
          children: [
            VhListTile(
              title: 'View as other users see you',
              icon: Icons.visibility_outlined,
              showChevron: false,
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
            VhListTile(
              title: 'Creator Analytics',
              icon: Icons.insights_outlined,
              showChevron: false,
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(Routes.analytics);
              },
            ),
            VhListTile(
              title: 'Manage Media',
              icon: Icons.photo_library_outlined,
              showChevron: false,
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(Routes.media);
              },
            ),
            VhListTile(
              title: 'Settings',
              icon: Icons.settings_outlined,
              showChevron: false,
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(Routes.settings);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class VhStatTileless extends StatelessWidget {
  const VhStatTileless({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        Text(value, style: VhTypography.title(vh.textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: VhTypography.caption(vh.textSecondary)),
      ],
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return VhCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12),
      radius: 14,
      child: Column(
        children: [
          Icon(icon, color: vh.brandBlue, size: 20),
          const SizedBox(height: 4),
          Text(label, style: VhTypography.caption(vh.textPrimary).copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
