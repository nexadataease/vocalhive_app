// VR Music Contest screens — frames C01-C81 (Figma page Vocalhive 2:2).
// C01 Contest Home Dashboard 206:6554, C02 Featured Sections 206:6742,
// C03 Eight-Stage Journey 206:6917, C04-C11 stages, C12-C20 registration,
// C21-C27 contestant dashboard, C28-C36 VR arena, C37-C45 audience/voting/leaderboard,
// C46-C54 results/judges/rules, C55-C63 admin, C64-C72 support/policy,
// C73-C81 full-screen viewer with comment/gift popups.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_contest.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../vocalhive/data/home_seed.dart';
import '../../../../core/network/api_error.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../data/contest_seed.dart';
import '../providers/contest_controller.dart';

class ContestHomeScreen extends ConsumerWidget {
  const ContestHomeScreen({super.key, this.inShell = true});

  /// True when shown as the Contests tab of the Vocalhive shell.
  final bool inShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'VR Music Contest');
    final next = state.info.stages.firstWhere(
      (s) => s.number == state.selectedStage,
      orElse: () => state.info.stages.first,
    );
    final top = state.leaderboard.take(3).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, inShell ? 120 : 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VR Music Contest', style: VhTypography.h1(vh.textPrimary)),
                      Text(state.info.season, style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                VhIconButton(
                  icon: Icons.notifications_none_rounded,
                  badge: state.isLive ? null : 3,
                  onPressed: () => context.push('/contests/screen/C52'),
                  semanticLabel: 'Contest notifications',
                ),
              ],
            ),
            const SizedBox(height: 14),
            // C01 · Contest Home Dashboard hero
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(colors: vh.groupNavy),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: vh.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('C01 · Contest Home Dashboard', style: VhTypography.badge(vh.brandGold)),
                  ),
                  const SizedBox(height: 10),
                  Text(state.info.title, style: VhTypography.h2(vh.white)),
                  const SizedBox(height: 6),
                  Text(state.info.tagline, style: VhTypography.body(vh.white.withValues(alpha: 0.85))),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.toll_rounded, color: vh.brandGold, size: 18),
                      const SizedBox(width: 6),
                      Text('${state.info.prizePool} prize pool', style: VhTypography.bodyStrong(vh.white)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: VhPrimaryButton(
                          label: state.applied ? 'Contestant Dashboard' : 'Register now',
                          height: 46,
                          gradient: false,
                          onPressed: () => context.push(
                            state.applied ? Routes.contestDashboard : Routes.contestRegister,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: VhSecondaryButton(
                          label: 'Journey',
                          height: 46,
                          onPressed: () => context.push(Routes.contestJourney),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // C02 · Featured Sections
            const VhSectionHeader(title: 'Featured'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _FeatureTile(code: 'C03', label: 'Eight-Stage Journey', icon: Icons.timeline, onTap: () => context.push(Routes.contestJourney))),
                const SizedBox(width: 10),
                Expanded(child: _FeatureTile(code: 'C28', label: 'VR Arena', icon: Icons.view_in_ar, onTap: () => context.push(Routes.contestArena))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _FeatureTile(code: 'C37', label: 'Audience Voting', icon: Icons.how_to_vote, onTap: () => context.push(Routes.contestVoting))),
                const SizedBox(width: 10),
                Expanded(child: _FeatureTile(code: 'C44', label: 'Leaderboard', icon: Icons.leaderboard, onTap: () => context.push(Routes.contestLeaderboard))),
              ],
            ),
            const SizedBox(height: 18),
            VhCard(
              radius: 18,
              onTap: () => context.push('/contests/stage/${next.number}'),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: vh.brandBlue, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text('${next.number}', style: VhTypography.h2(vh.white)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Stage ${next.number} · ${next.title}', style: VhTypography.bodyStrong(vh.textPrimary)),
                        Text(next.dates, style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: vh.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 18),
            VhSectionHeader(
              title: 'Top Contestants',
              onAction: () => context.push(Routes.contestLeaderboard),
            ),
            const SizedBox(height: 8),
            _Standings(entries: top, showVotes: false),
            const SizedBox(height: 10),
            VhCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                children: [
                  VhListTile(title: 'Rules & Guidelines', subtitle: 'C54 · Rules & Guidelines', icon: Icons.rule, onTap: () => context.push(Routes.contestRules)),
                  VhListTile(title: "Judges' Dashboard", subtitle: 'C48 · Judges\' Dashboard', icon: Icons.gavel, onTap: () => context.push(Routes.contestJudges)),
                  VhListTile(title: 'Results', subtitle: 'C46 · Stage Results & Qualification', icon: Icons.workspace_premium_outlined, onTap: () => context.push(Routes.contestResults)),
                  VhListTile(title: 'Admin · Competition Overview', subtitle: 'C55 · Admin', icon: Icons.admin_panel_settings_outlined, onTap: () => context.push(Routes.contestAdmin)),
                  VhListTile(title: 'Contest Support', subtitle: 'C64-C72 · Support & policy states', icon: Icons.help_outline, onTap: () => context.push(Routes.contestSupport)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Standings extends ConsumerWidget {
  const _Standings({required this.entries, this.showVotes = true});
  final List<LeadershipEntry> entries;
  final bool showVotes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final published = ref.watch(contestControllerProvider).info.resultsPublished;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!published)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: VhBanner(isError: false, message: 'Scores appear here after the judges publish them.'),
          ),
        LeaderboardList(entries: entries, showVotes: showVotes, showScores: published),
      ],
    );
  }
}

/// Shown while the contest loads, after an error, or when none is published.
class _ContestUnavailable extends ConsumerWidget {
  const _ContestUnavailable({required this.title});
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contestControllerProvider);
    return Scaffold(
      appBar: VhTopBar(title: title, showBack: context.canPop()),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : VhEmptyState(
              title: state.error == null ? 'No contest right now' : 'Could not load the contest',
              message: state.error ?? 'The next season appears here when it opens.',
              icon: Icons.emoji_events_outlined,
              actionLabel: 'Refresh',
              onAction: ref.read(contestControllerProvider.notifier).refresh,
            ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.code, required this.label, required this.icon, required this.onTap});
  final String code;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return VhCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: vh.brandBlue, size: 24),
          const SizedBox(height: 8),
          Text(label, style: VhTypography.bodyStrong(vh.textPrimary)),
          Text(code, style: VhTypography.caption(vh.textMuted)),
        ],
      ),
    );
  }
}

/// C03 · Eight-Stage Journey (frame 206:6917).
class ContestJourneyScreen extends ConsumerWidget {
  const ContestJourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Eight-Stage Journey');
    return Scaffold(
      appBar: const VhTopBar(title: 'Eight-Stage Journey', subtitle: 'C03 · Eight-Stage Journey'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          StageTimeline(
            stages: state.info.stages,
            currentStage: state.selectedStage,
            onTap: (n) => context.push('/contests/stage/$n'),
          ),
          const SizedBox(height: 10),
          VhPrimaryButton(
            label: 'Open Stage ${state.selectedStage}',
            onPressed: () => context.push('/contests/stage/${state.selectedStage}'),
          ),
        ],
      ),
    );
  }
}

/// Stage detail for all 8 stages (C04-C11).
class ContestStageScreen extends ConsumerWidget {
  const ContestStageScreen({super.key, required this.stage});
  final int stage;

  /// Demo mode moves the "current stage" marker; with a real contest it only opens the page.
  static void _open(BuildContext context, ContestController controller, ContestState state, int number) {
    if (state.isLive) {
      context.pushReplacement('/contests/stage/$number');
    } else {
      controller.selectStage(number);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Stage');
    final controller = ref.read(contestControllerProvider.notifier);
    final index = (stage - 1).clamp(0, state.info.stages.length - 1);
    final info = state.info.stages[index];
    final isSelected = state.selectedStage == info.number;

    return Scaffold(
      appBar: VhTopBar(
        title: 'Stage ${info.number}',
        subtitle: '${info.code} · ${info.title}',
      ),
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
                Text(info.code, style: VhTypography.badge(vh.brandGold)),
                const SizedBox(height: 6),
                Text(info.title, style: VhTypography.h2(vh.white)),
                const SizedBox(height: 6),
                Text(info.dates, style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                const SizedBox(height: 10),
                Text(info.description, style: VhTypography.body(vh.white.withValues(alpha: 0.9))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (isSelected)
            const VhBanner(isError: false, message: 'This is the current stage.')
          else if (!state.isLive)
            VhPrimaryButton(
              label: 'Set as my current stage',
              onPressed: () => controller.selectStage(info.number),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: VhSecondaryButton(
                  label: 'Previous stage',
                  onPressed: info.number > 1 ? () => _open(context, controller, state, info.number - 1) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VhSecondaryButton(
                  label: 'Next stage',
                  onPressed: info.number < state.info.stages.length ? () => _open(context, controller, state, info.number + 1) : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('All stages', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          StageTimeline(
            stages: state.info.stages,
            currentStage: state.selectedStage,
            onTap: (n) => context.push('/contests/stage/$n'),
          ),
        ],
      ),
    );
  }
}

/// C12-C20 registration flow (single multi-field screen, validation, submission state).
class ContestRegisterScreen extends ConsumerStatefulWidget {
  const ContestRegisterScreen({super.key});

  @override
  ConsumerState<ContestRegisterScreen> createState() => _ContestRegisterScreenState();
}

class _ContestRegisterScreenState extends ConsumerState<ContestRegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _genre = TextEditingController();
  final _link = TextEditingController();
  bool _consent = false;
  bool _submitting = false;
  String? _banner;
  final Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    final member = ref.read(currentMemberProvider);
    if (member == null) return;
    _name.text = member.fullName;
    _email.text = member.email;
    _phone.text = member.email ?? '';
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _genre, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final errors = <String, String>{};
    if (_name.text.trim().length < 3) errors['name'] = 'Enter your stage name.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      errors['email'] = 'Enter a valid e-mail.';
    }
    if (_phone.text.trim().length < 10) errors['phone'] = 'Enter a valid phone number.';
    if (_genre.text.trim().isEmpty) errors['genre'] = 'Enter your main genre.';
    final link = Uri.tryParse(_link.text.trim());
    final isWebLink = link != null && link.host.isNotEmpty && (link.isScheme('HTTPS') || link.isScheme('HTTP'));
    if (_link.text.trim().isEmpty || (ref.read(contestControllerProvider).isLive && !isWebLink)) {
      errors['link'] = 'Paste a full web link to your audition.';
    }
    if (!_consent) errors['consent'] = 'Accept the consent and contest rules.';
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    if (errors.isNotEmpty) return;
    setState(() {
      _submitting = true;
      _banner = null;
    });
    try {
      await ref.read(contestControllerProvider.notifier).register(
            displayName: _name.text,
            genre: _genre.text,
            email: _email.text,
            phone: _phone.text,
            auditionUrl: _link.text,
          );
      if (mounted) context.pushReplacement(Routes.contestDashboard);
    } on ApiError catch (e) {
      if (mounted) setState(() => _banner = e.userMessage);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Register');
    return Scaffold(
      appBar: const VhTopBar(title: 'Register', subtitle: 'C12-C20 · Registration & submission'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const VhBanner(
            isError: false,
            message: 'Steps C12–C20 are combined in one form: personal details (C13), musical profile (C14), contact (C15), identity (C16), audition upload (C17–C18), consent (C19), submitted (C20).',
          ),
          const SizedBox(height: 12),
          if (state.applied)
            const VhBanner(
              isError: false,
              message: 'Your application is submitted. Track it in the Contestant Dashboard.',
            ),
          if (!state.applied && !state.info.registrationOpen)
            const VhBanner(isError: false, message: 'Registration for this contest is closed.'),
          if (_banner != null) VhBanner(message: _banner!),
          const SizedBox(height: 12),
          VhTextField(controller: _name, label: 'Full name / stage name', hint: 'Ada Vibes', errorText: _errors['name']),
          const SizedBox(height: 12),
          VhTextField(controller: _email, label: 'E-mail', hint: 'you@example.com', keyboardType: TextInputType.emailAddress, errorText: _errors['email']),
          const SizedBox(height: 12),
          VhTextField(controller: _phone, label: 'Phone number', hint: '0801 234 5678', keyboardType: TextInputType.phone, errorText: _errors['phone']),
          const SizedBox(height: 12),
          VhTextField(controller: _genre, label: 'Musical genre', hint: 'Afrobeat, Soul, Highlife...', errorText: _errors['genre']),
          const SizedBox(height: 12),
          VhTextField(controller: _link, label: 'Audition recording', hint: 'File name or link to your audition', errorText: _errors['link']),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => setState(() => _consent = !_consent),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _consent ? vh.brandBlue : vh.bgSurfaceBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: _consent ? Icon(Icons.check, size: 15, color: vh.white) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('I consent to the contest rules and confirm this is my own voice.', style: VhTypography.caption(vh.textSecondary)),
                ),
              ],
            ),
          ),
          if (_errors['consent'] != null) ...[
            const SizedBox(height: 6),
            Text(_errors['consent']!, style: VhTypography.caption(vh.liveRed)),
          ],
          const SizedBox(height: 16),
          VhPrimaryButton(
            label: state.applied ? 'Application submitted' : 'Submit application',
            icon: Icons.send_rounded,
            loading: _submitting,
            onPressed: state.applied || !state.info.registrationOpen ? null : _submit,
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(
            label: 'View contestant dashboard',
            onPressed: () => context.push(Routes.contestDashboard),
          ),
        ],
      ),
    );
  }
}

/// C21-C27: digital ID, application status, contestant dashboard, submissions and scores.
class ContestantDashboardScreen extends ConsumerWidget {
  const ContestantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Contestant Dashboard');
    final stage = state.info.stages[state.selectedStage - 1];
    final entry = state.info.registration;
    return Scaffold(
      appBar: const VhTopBar(title: 'Contestant Dashboard', subtitle: 'C21-C27 · Digital ID, status, submissions'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Row(
              children: [
                const VhAvatar(image: HomeSeed.userAvatar, size: 56, ring: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('C21 · Contestant Digital ID', style: VhTypography.badge(vh.brandGold)),
                      const SizedBox(height: 4),
                      Text(entry?.displayName ?? 'Vocalhive Member', style: VhTypography.title(vh.white)),
                      Text('ID · ${entry?.reference ?? (state.isLive ? 'Not issued yet' : 'VH-VRC-2027-0042')}', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                      Text('Status · ${entry?.statusLabel ?? (state.applied ? 'Under review (C22)' : 'Not registered')}', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            radius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Current stage', style: VhTypography.caption(vh.textSecondary)),
                const SizedBox(height: 4),
                Text('Stage ${stage.number} · ${stage.title}', style: VhTypography.bodyStrong(vh.textPrimary)),
                Text(stage.dates, style: VhTypography.caption(vh.textSecondary)),
                const SizedBox(height: 10),
                VhProgress(value: stage.number / state.info.stages.length),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Submissions & deadlines', subtitle: 'C26', icon: Icons.assignment_outlined, onTap: () => context.push('/contests/screen/C26')),
                VhListTile(title: "Scores & judges' feedback", subtitle: 'C27', icon: Icons.rate_review_outlined, onTap: () => context.push('/contests/screen/C27')),
                VhListTile(title: 'Virtual arena', subtitle: 'C28-C36', icon: Icons.view_in_ar, onTap: () => context.push(Routes.contestArena)),
                VhListTile(title: 'Application status states', subtitle: 'C22 Under review · C23 Qualified · C24 Not qualified', icon: Icons.fact_check_outlined, onTap: () => context.push('/contests/screen/C22')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!state.applied)
            VhPrimaryButton(
              label: 'Register for the contest',
              onPressed: () => context.push(Routes.contestRegister),
            ),
        ],
      ),
    );
  }
}

/// C28-C36: VR arena welcome, stage setup, device test, audition room, recording, submit.
class ContestArenaScreen extends ConsumerWidget {
  const ContestArenaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'VR Arena', subtitle: 'C28-C36 · Virtual stage & audition room'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            height: 180,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.view_in_ar, color: vh.brandGold, size: 34),
                const SizedBox(height: 8),
                Text('C28 · Virtual Arena Welcome', style: VhTypography.h2(vh.white)),
                const SizedBox(height: 4),
                Text('Set up your stage, test camera and microphone, then record.', style: VhTypography.body(vh.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const VhSectionHeader(title: 'Arena steps'),
          const SizedBox(height: 6),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Virtual Stage Setup', subtitle: 'C29 · choose stage and avatars', icon: Icons.chair_alt_outlined, onTap: () => context.push('/contests/screen/C29')),
                VhListTile(title: 'Camera & Microphone Test', subtitle: 'C30 · device check', icon: Icons.videocam_outlined, onTap: () => context.push('/contests/screen/C30')),
                VhListTile(title: 'Virtual Audition Room', subtitle: 'C31 · enter the audition room', icon: Icons.meeting_room_outlined, onTap: () => context.push('/contests/screen/C31')),
                VhListTile(title: 'Recording in Progress', subtitle: 'C32 · record your performance', icon: Icons.fiber_manual_record_outlined, onTap: () => context.push('/contests/screen/C32')),
                VhListTile(title: 'Preview & Submit Performance', subtitle: 'C33-C34 · preview and confirm', icon: Icons.send_outlined, onTap: () => context.push('/contests/screen/C33')),
                VhListTile(title: 'Virtual Live Performance', subtitle: 'C35-C36 · live stage and replay', icon: Icons.live_tv_outlined, onTap: () => context.push(Routes.contestViewer)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const VhBanner(
            isError: false,
            message: 'Camera, microphone and VR capture need a device build with permissions. This screen tracks the arena state only.',
          ),
        ],
      ),
    );
  }
}

/// C37-C45: audience discover, voting, favourites, leaderboards.
class ContestVotingScreen extends ConsumerWidget {
  const ContestVotingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Audience Voting');
    final controller = ref.read(contestControllerProvider.notifier);
    final entries = state.leaderboard;
    return Scaffold(
      appBar: const VhTopBar(title: 'Audience Voting', subtitle: 'C37-C45 · Discover, vote and favour'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhBanner(
            isError: false,
            message: state.isLive
                ? 'Voting is not open in the app yet. These are the approved contestants.'
                : 'One audience vote per contestant. Votes are local demo state.',
          ),
          const SizedBox(height: 12),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                onTap: () => context.push(Routes.contestViewer),
                child: Row(
                  children: [
                    VhAvatar(image: e.avatarAsset, initials: e.name, size: 44, ring: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(e.title, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Favourite',
                      onPressed: () => controller.toggleFavourite(e.id),
                      icon: Icon(
                        state.favourites.contains(e.id) ? Icons.favorite : Icons.favorite_border,
                        color: state.favourites.contains(e.id) ? vh.liveRed : vh.textMuted,
                      ),
                    ),
                    VoteButton(
                      voted: controller.hasVoted(e.id),
                      votes: e.votes,
                      enabled: !state.isLive,
                      onTap: () => controller.vote(e.id),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          VhSecondaryButton(
            label: 'Open overall leaderboard',
            onPressed: () => context.push(Routes.contestLeaderboard),
          ),
        ],
      ),
    );
  }
}

class ContestLeaderboardScreen extends ConsumerWidget {
  const ContestLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Leaderboard');
    return Scaffold(
      appBar: const VhTopBar(title: 'Leaderboard', subtitle: 'C44-C45 · Current stage & overall'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('C45 · Overall Leaderboard & Favourites', style: VhTypography.cardTitle(context.vh.textPrimary)),
          const SizedBox(height: 10),
          _Standings(entries: state.leaderboard),
          const SizedBox(height: 10),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Current stage leaderboard', subtitle: 'C44 · Contest Leaderboard · Current Stage', icon: Icons.leaderboard_outlined, onTap: () => context.push('/contests/screen/C44')),
                VhListTile(title: 'Stage results', subtitle: 'C46-C47 · Qualification & elimination', icon: Icons.workspace_premium_outlined, onTap: () => context.push(Routes.contestResults)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContestResultsScreen extends ConsumerWidget {
  const ContestResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Results');
    final top = state.leaderboard.take(4).toList();
    return Scaffold(
      appBar: const VhTopBar(title: 'Results', subtitle: 'C46-C47 · Qualification & elimination'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: vh.groupOrange),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('C46 · Stage Results & Qualification Announcement', style: VhTypography.badge(vh.white)),
                const SizedBox(height: 8),
                Text(state.isLive ? 'Current standings' : 'Top 4 advance to the next stage', style: VhTypography.h2(vh.white)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Standings(entries: top, showVotes: false),
          const SizedBox(height: 10),
          if (!state.isLive)
            const VhBanner(
            isError: false,
            message: 'C47 · Elimination Announcement: contestants below rank 4 for this stage are eliminated in the demo bracket.',
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Prizes', subtitle: state.info.prizes.map((p) => '${p.$1}: ${p.$2}').join('\n'), icon: Icons.card_giftcard, showChevron: false),
                VhListTile(title: 'Grand finale & winner', subtitle: 'C60-C63', icon: Icons.emoji_events_outlined, onTap: () => context.push('/contests/screen/C60')),
                VhListTile(title: 'Certificates', subtitle: 'C68 · Participation certificate', icon: Icons.workspace_premium_outlined, onTap: () => context.push('/contests/screen/C68')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContestRulesScreen extends ConsumerWidget {
  const ContestRulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Rules & Guidelines');
    return Scaffold(
      appBar: const VhTopBar(title: 'Rules & Guidelines', subtitle: 'C54 · Rules & Guidelines'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (var i = 0; i < state.info.rules.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}.', style: VhTypography.cardTitle(vh.brandBlue)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.info.rules[i], style: VhTypography.body(vh.textPrimary))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ContestSupportScreen extends ConsumerWidget {
  const ContestSupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Contest Support', subtitle: 'C64-C72 · Support, policy & states'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'More contest screens', subtitle: 'C64-C72', icon: Icons.more_horiz, onTap: () => context.push('/contests/screen/C64')),
                VhListTile(title: 'Notifications centre', subtitle: 'C52', icon: Icons.notifications_none, onTap: () => context.push('/contests/screen/C52')),
                VhListTile(title: 'Contest profile & digital passport', subtitle: 'C53', icon: Icons.badge_outlined, onTap: () => context.push('/contests/screen/C53')),
                VhListTile(title: 'Admin overview', subtitle: 'C55-C63', icon: Icons.admin_panel_settings_outlined, onTap: () => context.push(Routes.contestAdmin)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!state.isLive) ...[
            Text('Contest updates', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
          ],
          if (!state.isLive)
            for (final n in ContestSeed.notifications)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.campaign_outlined, color: vh.brandBlue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(n.$2, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Text(n.$3, style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ContestJudgesScreen extends ConsumerWidget {
  const ContestJudgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    if (!state.ready) return const _ContestUnavailable(title: 'Judges\' Dashboard');
    return Scaffold(
      appBar: const VhTopBar(title: "Judges' Dashboard", subtitle: 'C48-C51 · Contest judging'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final j in state.info.judges)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                child: Row(
                  children: [
                    VhAvatar(initials: j.$1, size: 44, ring: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(j.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(j.$2, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Assigned performances', subtitle: 'C49', icon: Icons.assignment_ind_outlined, onTap: () => context.push('/contests/screen/C49')),
                VhListTile(title: 'Contest scorecard', subtitle: 'C50 · Judges\' Scorecard', icon: Icons.fact_check_outlined, onTap: () => context.push('/contests/screen/C50')),
                VhListTile(title: 'Assessments submitted & history', subtitle: 'C51', icon: Icons.history, onTap: () => context.push('/contests/screen/C51')),
                VhListTile(title: 'Open the full Judges module', subtitle: 'J01-J99', icon: Icons.gavel, onTap: () => context.push(Routes.judges)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContestAdminScreen extends ConsumerWidget {
  const ContestAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Contest Admin', subtitle: 'C55-C63 · Preview with demo data'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const VhBanner(
            isError: false,
            message: 'Preview only. Real admin actions live in the Super Admin console.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: VhStatTile(label: 'Applications', value: '${1240 + (state.applied ? 1 : 0)}', icon: Icons.groups_outlined)),
              const SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'Qualified (Top 200)', value: '200', icon: Icons.verified_outlined, color: vh.successGreen)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: VhStatTile(label: 'Audience votes', value: VhFormat.compact(state.leaderboard.fold<int>(0, (a, e) => a + e.votes)), icon: Icons.how_to_vote_outlined, color: vh.brandOrange)),
              const SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'Active stage', value: 'Stage 1', icon: Icons.timeline, color: vh.brandBlue)),
            ],
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Season & stage management', subtitle: 'C56', icon: Icons.tune, onTap: () => context.push('/contests/screen/C56')),
                VhListTile(title: 'Registrations & verification', subtitle: 'C57', icon: Icons.how_to_reg_outlined, onTap: () => context.push('/contests/screen/C57')),
                VhListTile(title: 'Voting & results approval', subtitle: 'C58', icon: Icons.rule, onTap: () => context.push('/contests/screen/C58')),
                VhListTile(title: 'Analytics', subtitle: 'C59', icon: Icons.insights_outlined, onTap: () => context.push('/contests/screen/C59')),
                VhListTile(title: 'Grand finale & winner', subtitle: 'C60-C63', icon: Icons.emoji_events_outlined, onTap: () => context.push('/contests/screen/C60')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// C73-C81: full-screen viewer with comment and gift popups.
class ContestViewerScreen extends ConsumerStatefulWidget {
  const ContestViewerScreen({super.key});

  @override
  ConsumerState<ContestViewerScreen> createState() => _ContestViewerScreenState();
}

class _ContestViewerScreenState extends ConsumerState<ContestViewerScreen> {
  final _comment = TextEditingController();
  final List<String> _comments = ['Ada Vibes is on fire tonight! 🔥', 'That high note! 🎤'];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _send() {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _comments.add(text);
      _comment.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(contestControllerProvider);
    return Scaffold(
      backgroundColor: vh.brandNavyDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            HomeSeed.djHero,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy)),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [vh.brandNavyDeep.withValues(alpha: 0.25), vh.brandNavyDeep.withValues(alpha: 0.92)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const VhBadge(live: true),
                      const SizedBox(width: 8),
                      Expanded(child: Text('C73-C81 · Contest Livestream', style: VhTypography.bodyStrong(vh.white))),
                      VhIconButton(
                        icon: Icons.close,
                        filled: false,
                        color: vh.white,
                        semanticLabel: 'Close viewer',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text('Stage ${state.selectedStage} · Live performance', style: VhTypography.h2(vh.white)),
                  const SizedBox(height: 8),
                  for (final c in _comments.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(c, style: VhTypography.caption(vh.white.withValues(alpha: 0.9))),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _comment,
                          style: VhTypography.body(vh.white),
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            hintStyle: VhTypography.body(vh.white.withValues(alpha: 0.7)),
                            fillColor: vh.white.withValues(alpha: 0.16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      VhIconButton(icon: Icons.send_rounded, color: vh.white, onPressed: _send, semanticLabel: 'Send comment'),
                      const SizedBox(width: 8),
                      VhIconButton(
                        icon: Icons.card_giftcard,
                        color: vh.white,
                        semanticLabel: 'Send gift',
                        onPressed: () => context.push('/gifts/send/g1'),
                      ),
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
}
