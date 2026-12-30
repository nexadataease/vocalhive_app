// Create bottom sheet (centre + button) for the Vocalhive and Mixhive shells.
// Figma: 05 · Community Home (2:243) Nav · Create 2:465; Vocalhive Create menu (flutter.md 9.4).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_navigation.dart';

class CreateAction {
  const CreateAction(this.label, this.subtitle, this.icon, this.route, this.gradientKey);
  final String label;
  final String subtitle;
  final IconData icon;
  final String route;
  final String gradientKey;
}

const vocalhiveCreateActions = <CreateAction>[
  CreateAction('Studio', 'Open AI Vocal Studio', Icons.auto_awesome, Routes.studio, 'blue'),
  CreateAction('Songwriting', 'Start a songwriting session', Icons.edit_note, Routes.studioSongwriting, 'navy'),
  CreateAction('Music Generation', 'Generate a new song', Icons.music_note, Routes.studioGeneration, 'orange'),
  CreateAction('Beat Generation', 'Create a beat', Icons.graphic_eq, Routes.studioBeat, 'green'),
  CreateAction('Mixhive', 'DJ shows, bookings and battles', Icons.headphones, Routes.mixhiveHome, 'navy'),
  CreateAction('Gifts', 'Send a gift to a creator', Icons.card_giftcard, Routes.gifting, 'orange'),
];

const mixhiveCreateActions = <CreateAction>[
  CreateAction('Start live', 'Go live as a DJ', Icons.sensors, Routes.mixhiveLiveShows, 'orange'),
  CreateAction('Hire DJ', 'Book a DJ for your event', Icons.event_available, Routes.mixhiveHireDj, 'blue'),
  CreateAction('Upload mix', 'Add a mix to your library', Icons.library_music, Routes.mixhiveLibrary, 'navy'),
  CreateAction('Create battle', 'Challenge another DJ', Icons.sports_kabaddi, Routes.mixhiveBattles, 'orange'),
  CreateAction('Collaborate', 'Set up a collaboration', Icons.handshake, Routes.mixhiveBattles, 'green'),
  CreateAction('Send gift', 'Gift a DJ or creator', Icons.card_giftcard, Routes.gifting, 'orange'),
  CreateAction('Vocalhive tools', 'Open Vocalhive', Icons.explore, Routes.home, 'blue'),
];

Future<void> showCreateSheet(BuildContext context, {bool mixhive = false}) {
  final actions = mixhive ? mixhiveCreateActions : vocalhiveCreateActions;
  return showVhSheet<void>(
    context: context,
    builder: (sheetContext) => VhSheet(
      title: mixhive ? 'Create on Mixhive' : 'Create',
      child: Column(
        children: [
          for (final action in actions)
            _ActionTile(
              action: action,
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(action.route);
              },
            ),
        ],
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action, required this.onTap});
  final CreateAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final colors = switch (action.gradientKey) {
      'navy' => vh.groupNavy,
      'orange' => vh.groupOrange,
      'green' => vh.groupGreen,
      _ => vh.groupBlue,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(colors: colors),
                  ),
                  child: Icon(action.icon, color: vh.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(action.label, style: VhTypography.cardTitle(vh.textPrimary)),
                      Text(action.subtitle, style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: vh.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
