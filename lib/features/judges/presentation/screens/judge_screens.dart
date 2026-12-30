// Judges' module screens — frames J01-J99 (Figma page Vocalhive 2:2).
// J01-J09 portal entry + application, J10-J18 status/profile, J19-J27 dashboard and
// assignments, J28-J36 overdue/analytics/judging room, J37-J54 scorecards stages 1-8,
// J55-J63 sessions/inbox/panel/conflicts/guidelines, J64-J72 feedback/compensation/
// certificate/support, J73-J90 history/admin/audit, J91-J99 interaction states.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_contest.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/judge_seed.dart';
import '../providers/judge_controller.dart';

class JudgesPortalScreen extends ConsumerStatefulWidget {
  const JudgesPortalScreen({super.key});

  @override
  ConsumerState<JudgesPortalScreen> createState() => _JudgesPortalScreenState();
}

class _JudgesPortalScreenState extends ConsumerState<JudgesPortalScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _credential = TextEditingController();
  final _motivation = TextEditingController();
  final _errors = <String, String>{};
  bool _applied = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _credential, _motivation]) {
      c.dispose();
    }
    super.dispose();
  }

  void _apply() {
    final errors = <String, String>{};
    if (_name.text.trim().length < 3) errors['name'] = 'Enter your full name.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      errors['email'] = 'Enter a valid e-mail.';
    }
    if (_credential.text.trim().length < 4) errors['credential'] = 'Describe your music or judging experience.';
    if (_motivation.text.trim().length < 10) errors['motivation'] = 'Tell us in one or two sentences why you want to judge.';
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _applied = errors.isEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: "Judges' Portal", subtitle: 'J01-J09 · Entry and application'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('J01 · Judges\' Portal Entry', style: VhTypography.badge(vh.brandGold)),
                const SizedBox(height: 8),
                Text('Score the voices of the future', style: VhTypography.h2(vh.white)),
                const SizedBox(height: 6),
                Text('Apply to judge the VR Music Contest. Selected judges score Stages 1–8 in the judging room.', style: VhTypography.body(vh.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: "Judges' Dashboard", subtitle: 'J19-J27 · Assignments and queue', icon: Icons.dashboard_outlined, onTap: () => context.push(Routes.judges)),
                VhListTile(title: 'Application status', icon: Icons.verified_user_outlined, onTap: () => context.push('/judges/screen/J10')),
                VhListTile(title: 'Scorecard history', icon: Icons.history, onTap: () => context.push(Routes.judgeHistory)),
                VhListTile(title: 'Guidelines & resources', icon: Icons.menu_book_outlined, onTap: () => context.push(Routes.judgeSupport)),
                VhListTile(title: 'Admin · sessions & audit', subtitle: 'J82-J90', icon: Icons.admin_panel_settings_outlined, onTap: () => context.push(Routes.judgeAdmin)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Judge application', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 4),
          Text('J02-J09 · application steps', style: VhTypography.caption(vh.textSecondary)),
          const SizedBox(height: 10),
          if (_applied) ...[
            const VhBanner(
              isError: false,
              message: 'J09 · Application submitted. The panel reviews applications before each season. This is local demo state only.',
            ),
            const SizedBox(height: 10),
          ],
          VhTextField(controller: _name, label: 'Full name', hint: 'Dr. Amaka Obi', errorText: _errors['name']),
          const SizedBox(height: 12),
          VhTextField(controller: _email, label: 'E-mail', hint: 'you@example.com', keyboardType: TextInputType.emailAddress, errorText: _errors['email']),
          const SizedBox(height: 12),
          VhTextField(controller: _credential, label: 'Music / judging experience', hint: 'e.g. 8 years as a vocal coach', errorText: _errors['credential']),
          const SizedBox(height: 12),
          VhTextField(controller: _motivation, label: 'Why do you want to judge?', hint: 'Tell the panel about you', maxLines: 3, errorText: _errors['motivation']),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: _applied ? 'Application submitted' : 'Submit application',
            onPressed: _applied ? null : _apply,
          ),
        ],
      ),
    );
  }
}

class JudgeDashboardScreen extends ConsumerWidget {
  const JudgeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(judgeControllerProvider);
    final pending = JudgeSeed.assignments.where((a) => a.status == 'pending' && !state.isSubmitted(a.id)).toList();
    final done = JudgeSeed.assignments.where((a) => a.status == 'submitted' || state.isSubmitted(a.id)).toList();

    return Scaffold(
      appBar: VhTopBar(
        title: "Judges' Dashboard",
        subtitle: 'J19-J27 · Assignments and queue',
        actions: [
          VhIconButton(
            icon: Icons.history,
            filled: false,
            semanticLabel: 'Scorecard history',
            onPressed: () => context.push(Routes.judgeHistory),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(child: VhStatTile(label: 'Pending reviews', value: '${pending.length}', icon: Icons.pending_actions_outlined, color: vh.brandOrange)),
              const SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'Submitted', value: '${done.length}', icon: Icons.task_alt, color: vh.successGreen)),
            ],
          ),
          const SizedBox(height: 16),
          const VhSectionHeader(title: 'Assigned performances'),
          const SizedBox(height: 6),
          if (pending.isEmpty)
            const VhEmptyState(
              title: 'Queue is clear',
              message: 'No performances wait for your score.',
              icon: Icons.task_alt,
            ),
          for (final a in JudgeSeed.assignments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                onTap: () => context.push('/judges/scorecard/${a.id}'),
                child: Row(
                  children: [
                    VhAvatar(image: a.avatarAsset, initials: a.contestant, size: 44, ring: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.contestant, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${a.stage} · ${a.performance}', maxLines: 2, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.textSecondary)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (state.isSubmitted(a.id) || a.status == 'submitted') ? vh.successGreen.withValues(alpha: 0.14) : vh.brandOrange.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              state.isSubmitted(a.id) || a.status == 'submitted' ? 'Submitted' : a.deadline,
                              style: VhTypography.badge(
                                state.isSubmitted(a.id) || a.status == 'submitted' ? vh.successGreen : vh.brandOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: vh.textMuted),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          VhSecondaryButton(
            label: 'Open the judging room',
            onPressed: () => context.push('/judges/screen/J32'),
          ),
        ],
      ),
    );
  }
}

class JudgeScorecardScreen extends ConsumerWidget {
  const JudgeScorecardScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(judgeControllerProvider);
    final controller = ref.read(judgeControllerProvider.notifier);
    final assignment = JudgeSeed.assignments.firstWhere(
      (a) => a.id == id,
      orElse: () => JudgeSeed.assignments.first,
    );
    final submitted = state.isSubmitted(assignment.id) || assignment.status == 'submitted';
    final scores = state.scoresFor(assignment.id);
    final total = state.totalScore(assignment.id);

    return Scaffold(
      appBar: VhTopBar(
        title: 'Scorecard',
        subtitle: 'J37-J54 · ${assignment.stage}',
        actions: [
          if (!submitted)
            TextButton(
              onPressed: () => controller.clearDraft(assignment.id),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Row(
              children: [
                VhAvatar(image: assignment.avatarAsset, initials: assignment.contestant, size: 52, ring: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(assignment.contestant, style: VhTypography.cardTitle(vh.textPrimary)),
                      Text(assignment.performance, style: VhTypography.caption(vh.textSecondary)),
                      Text(assignment.stage, style: VhTypography.caption(vh.brandBlue)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (submitted)
            const VhBanner(
              isError: false,
              message: 'Assessment submitted. Scores are locked (J51 · Assessment Submitted & History).',
            ),
          if (state.errors.isNotEmpty) ...[
            for (final e in state.errors)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: VhBanner(message: e),
              ),
            const SizedBox(height: 6),
          ],
          Scorecard(
            criteria: JudgeSeed.criteria,
            scores: scores,
            enabled: !submitted,
            onChanged: (key, value) => controller.setScore(assignment.id, key, value),
          ),
          const SizedBox(height: 4),
          VhCard(
            radius: 16,
            child: Row(
              children: [
                Expanded(child: Text('Total score', style: VhTypography.bodyStrong(vh.textPrimary))),
                Text(
                  total == null ? '— / 10' : '${total.toStringAsFixed(2)} / 10',
                  style: VhTypography.h2(vh.brandBlue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!submitted)
            VhPrimaryButton(
              label: 'Submit assessment',
              onPressed: () {
                final errors = controller.submit(assignment.id);
                if (errors.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Assessment for ${assignment.contestant} submitted.')),
                  );
                }
              },
            )
          else
            VhSecondaryButton(
              label: 'Back to dashboard',
              onPressed: () => context.go(Routes.judges),
            ),
        ],
      ),
    );
  }
}

class JudgeHistoryScreen extends ConsumerWidget {
  const JudgeHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(judgeControllerProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Scorecard History', subtitle: 'J73-J81 · Past assessments'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final a in JudgeSeed.assignments.where((a) => a.status == 'submitted' || state.isSubmitted(a.id)))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.contestant, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(a.stage, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Text(
                      state.totalScore(a.id)?.toStringAsFixed(1) ?? '8.6',
                      style: VhTypography.cardTitle(vh.brandBlue),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text('Earlier seasons', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final h in JudgeSeed.history)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(h.$2, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Text(h.$3, style: VhTypography.cardTitle(vh.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class JudgeSupportScreen extends StatelessWidget {
  const JudgeSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Judge Resources', subtitle: 'J55-J72 · Inbox, conflicts, compensation'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final r in JudgeSeed.resources)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                onTap: () => context.push('/judges/screen/J63'),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: vh.bgSurfaceBlue, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.menu_book_outlined, color: vh.brandBlue, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(r.$2, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: vh.textMuted),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          VhPrimaryButton(
            label: 'View all J01-J99 screens',
            onPressed: () => context.push('/judges/screen/J01'),
          ),
        ],
      ),
    );
  }
}

class JudgeAdminScreen extends StatelessWidget {
  const JudgeAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const VhTopBar(title: 'Judges Admin', subtitle: 'J82-J90 · Preview with demo data'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const VhBanner(
            isError: false,
            message: 'Preview only. Real admin actions live in the Super Admin console.',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: VhStatTile(label: 'Active judges', value: '12', icon: Icons.gavel)),
              SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'Scorecards submitted', value: '318', icon: Icons.fact_check_outlined, color: Color(0xFF12B76A))),
            ],
          ),
          const SizedBox(height: 12),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Judge sessions', subtitle: 'J82', icon: Icons.schedule, onTap: () => context.push('/judges/screen/J82')),
                VhListTile(title: 'Results review', subtitle: 'J85', icon: Icons.fact_check_outlined, onTap: () => context.push('/judges/screen/J85')),
                VhListTile(title: 'Audit log', subtitle: 'J88', icon: Icons.receipt_long_outlined, onTap: () => context.push('/judges/screen/J88')),
                VhListTile(title: 'Interaction states', subtitle: 'J91-J99', icon: Icons.tune, onTap: () => context.push('/judges/screen/J91')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
