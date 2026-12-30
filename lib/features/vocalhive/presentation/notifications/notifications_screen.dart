// Notifications — Figma frame 25:2278 area and 214:13920 (C52 Notifications Centre style).
// Opens from the Community Home bell (badge count from unreadNotificationsProvider).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../providers/feed_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final sections = <String>[];
    for (final n in items) {
      if (!sections.contains(n.section)) sections.add(n.section);
    }
    return Scaffold(
      appBar: VhTopBar(
        title: 'Notifications',
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const VhEmptyState(
              title: 'No notifications',
              message: 'Likes, comments, gifts and contest updates appear here.',
              icon: Icons.notifications_none_rounded,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                for (final section in sections) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: Text(section, style: VhTypography.cardTitle(vh.textPrimary)),
                  ),
                  VhCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(
                      children: [
                        for (final n in items.where((n) => n.section == section))
                          VhListTile(
                            icon: n.icon,
                            title: n.title,
                            subtitle: '${n.body} · ${n.time}',
                            showChevron: false,
                            trailing: n.unread
                                ? Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: vh.liveRed,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
