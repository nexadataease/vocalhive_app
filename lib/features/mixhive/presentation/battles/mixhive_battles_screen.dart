// Battles, contests & collaboration — frames S50-S59 (page Mixhive 155:40914).
// S50 Contests, S51 DJ Battles, S52 Create a Battle, S54 Live Battle Stage, S55 Results,
// S56 Leaderboard, S57-S59 Collaborations.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/mixhive_seed.dart';
import '../providers/mixhive_controllers.dart';

class MixhiveBattlesScreen extends ConsumerStatefulWidget {
  const MixhiveBattlesScreen({super.key});

  @override
  ConsumerState<MixhiveBattlesScreen> createState() => _MixhiveBattlesScreenState();
}

class _MixhiveBattlesScreenState extends ConsumerState<MixhiveBattlesScreen> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(battleControllerProvider);
    final controller = ref.read(battleControllerProvider.notifier);
    final opponents = MixhiveSeed.djs.where((d) => d.id != 'dj1').toList();

    return Scaffold(
      appBar: const VhTopBar(title: 'Battles & Contests', subtitle: 'S50-S59 · DJ battles and collaboration'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('S51 · DJ Battles', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final b in state.battles)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(b.title, style: VhTypography.cardTitle(vh.textPrimary))),
                        VhBadge(text: b.status, color: b.status == 'Live' ? vh.liveRed : vh.brandBlue),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('You vs ${b.opponent}', style: VhTypography.caption(vh.textSecondary)),
                    const SizedBox(height: 10),
                    VhSecondaryButton(
                      label: 'Vote for you · ${b.votesFor}',
                      height: 40,
                      onPressed: () => controller.vote(b.id, true),
                    ),
                    const SizedBox(height: 8),
                    VhSecondaryButton(
                      label: 'Vote ${b.opponent} · ${b.votesAgainst}',
                      height: 40,
                      onPressed: () => controller.vote(b.id, false),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text('S52 · Create a Battle', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _title,
            label: 'Battle title',
            hint: 'e.g. Afrobeat Clash: Zino vs Nova',
            errorText: state.errors['title'],
            onChanged: controller.setTitle,
          ),
          const SizedBox(height: 12),
          Text('Opponent DJ', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final dj in opponents)
                VhChip(
                  label: dj.name,
                  selected: state.opponent == dj.name,
                  onTap: () => controller.setOpponent(dj.name),
                ),
            ],
          ),
          if (state.errors['opponent'] != null) ...[
            const SizedBox(height: 6),
            VhBanner(message: state.errors['opponent']!),
          ],
          const SizedBox(height: 12),
          Text('Rounds', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final r in [1, 3, 5])
                VhChip(label: '$r round${r == 1 ? '' : 's'}', selected: state.rounds == r, onTap: () => controller.setRounds(r)),
            ],
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: state.createdId == null ? 'Create battle' : 'Battle created',
            onPressed: state.createdId != null
                ? null
                : () {
                    final errors = controller.create();
                    if (errors.isEmpty) {
                      _title.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Battle created and sent to the opponent DJ.')),
                      );
                    }
                  },
          ),
          if (state.createdId != null) ...[
            const SizedBox(height: 8),
            const VhBanner(isError: false, message: 'S53 · Battle Details: your new battle is pending acceptance.', )
          ],
          const SizedBox(height: 18),
          Text('Collaboration (S57-S59)', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'DJ Collaborations', subtitle: 'S57', icon: Icons.handshake_outlined, onTap: () => context.push('/mixhive/screen/S57')),
                VhListTile(title: 'Collaboration Setup', subtitle: 'S58', icon: Icons.tune, onTap: () => context.push('/mixhive/screen/S58')),
                VhListTile(title: 'Co-host Live Show', subtitle: 'S59', icon: Icons.sensors, onTap: () => context.push(Routes.mixhiveLiveShows)),
                VhListTile(title: 'Leaderboard', subtitle: 'S56', icon: Icons.leaderboard_outlined, onTap: () => context.push('/mixhive/screen/S56')),
                VhListTile(title: 'Back to Mixhive', icon: Icons.home_outlined, onTap: () => context.go(Routes.mixhiveHome)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
