// Privacy pages: GS40 to GS43.
part of 'settings_screens.dart';

// Like the security pages, these work as a preview with sample data while
// nobody is signed in. A signed-in member sees _notReady and nothing changes,
// because the server cannot save privacy settings yet.

const _samplePeople = [
  HiddenPerson('DJ King Zino', '@djkingzino', '2 days ago'),
  HiddenPerson('MC Flex', '@mcflex', '1 week ago'),
  HiddenPerson('Zara Beats', '@zarabeats', '5 Dec 2026'),
];
const _sampleMuted = [
  HiddenPerson('DJ Bella', '@djbella', '3 days ago'),
  HiddenPerson('Chris Beats', '@chrisbeats', '12 Dec 2026'),
  HiddenPerson('Lagos Vibes', '@lagosvibes', '10 Dec 2026'),
  HiddenPerson('Tone Master', '@tonemaster', '2 Dec 2026'),
  HiddenPerson('Amaka Sings', '@amakasings', '28 Nov 2026'),
  HiddenPerson('Studio Kay', '@studiokay', '19 Nov 2026'),
  HiddenPerson('Beat Factory', '@beatfactory', '4 Nov 2026'),
];

/// Someone the member has blocked or muted.
class HiddenPerson {
  const HiddenPerson(this.name, this.handle, this.since);
  final String name;
  final String handle;
  final String since;
}

enum Audience {
  everyone('Everyone', 'Any Vocalhive member'),
  followers('Followers', 'People who follow you'),
  following('People I follow', 'Accounts you follow back'),
  nobody('Nobody', 'No one can interact');

  const Audience(this.label, this.details);
  final String label;
  final String details;
}

enum PrivacyRule {
  follow('Who Can Follow Me', 'Choose who can follow you.', Icons.people),
  message('Who Can Message Me', 'Choose who can send you messages.', Icons.sms),
  comment(
    'Who Can Comment on My Posts',
    'Choose who can comment on your posts.',
    CupertinoIcons.doc_text,
  ),
  activity(
    'Who Can View My Activities',
    'Choose who can see your activity.',
    Icons.visibility_outlined,
  );

  const PrivacyRule(this.title, this.question, this.icon);
  final String title;
  final String question;
  final IconData icon;
}

class PrivacyState {
  const PrivacyState({
    required this.isPreview,
    required this.audiences,
    required this.blocked,
    required this.muted,
    this.privateAccount = false,
    this.onlineStatus = true,
    this.lastSeen = true,
    this.personalised = true,
  });

  /// True while nobody is signed in and the pages show sample data.
  final bool isPreview;
  final Map<PrivacyRule, Audience> audiences;
  final List<HiddenPerson> blocked;
  final List<HiddenPerson> muted;
  final bool privateAccount;
  final bool onlineStatus;
  final bool lastSeen;
  final bool personalised;

  PrivacyState copyWith({
    Map<PrivacyRule, Audience>? audiences,
    List<HiddenPerson>? blocked,
    List<HiddenPerson>? muted,
    bool? privateAccount,
    bool? onlineStatus,
    bool? lastSeen,
    bool? personalised,
  }) =>
      PrivacyState(
        isPreview: isPreview,
        audiences: audiences ?? this.audiences,
        blocked: blocked ?? this.blocked,
        muted: muted ?? this.muted,
        privateAccount: privateAccount ?? this.privateAccount,
        onlineStatus: onlineStatus ?? this.onlineStatus,
        lastSeen: lastSeen ?? this.lastSeen,
        personalised: personalised ?? this.personalised,
      );
}

final privacyProvider =
    NotifierProvider<PrivacyController, PrivacyState>(PrivacyController.new);

class PrivacyController extends Notifier<PrivacyState> {
  @override
  PrivacyState build() {
    final preview = ref.watch(currentMemberProvider) == null;
    return PrivacyState(
      isPreview: preview,
      audiences: const {
        PrivacyRule.follow: Audience.everyone,
        PrivacyRule.message: Audience.followers,
        PrivacyRule.comment: Audience.everyone,
        PrivacyRule.activity: Audience.followers,
      },
      blocked: preview ? _samplePeople : const [],
      muted: preview ? _sampleMuted : const [],
    );
  }

  /// Saves [next]. False, with nothing changed, for a signed-in member.
  /// Send the new settings to the server here when it can store them.
  bool save(PrivacyState next) {
    if (!state.isPreview) return false;
    state = next;
    return true;
  }
}

// GS40 · Privacy, with the GS41 sheet (390 x 844).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  Future<void> _chooseAudience(
    BuildContext context,
    WidgetRef ref,
    PrivacyRule rule,
  ) async {
    final before = ref.read(privacyProvider).audiences[rule]!;
    final choice = await showVhSheet<Audience>(
      context: context,
      builder: (_) => _AudienceSheet(rule: rule, selected: before),
    );
    if (choice == null || !context.mounted) return;
    final state = ref.read(privacyProvider);
    final done = ref.read(privacyProvider.notifier).save(
          state.copyWith(audiences: {...state.audiences, rule: choice}),
        );
    if (_checkDone(context, done)) {
      _notice(context, 'Saved · ${rule.title}: ${choice.label}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final privacy = ref.watch(privacyProvider);
    void save(PrivacyState next) =>
        _checkDone(context, ref.read(privacyProvider.notifier).save(next));

    return _SettingsPage(
      title: 'Privacy',
      subtitle: 'Control who sees your profile and activity',
      children: [
        _RowGroup([
          _OnOffRow(
            icon: Icons.lock,
            title: 'Private Account',
            subtitle: 'Only approved followers can see your posts',
            value: privacy.privateAccount,
            onChanged: (on) => save(privacy.copyWith(privateAccount: on)),
          ),
        ]),
        const SizedBox(height: 4),
        const _SectionTitle('Interactions'),
        _RowGroup([
          for (final rule in PrivacyRule.values)
            _SettingRow(
              icon: rule.icon,
              title: rule.title,
              subtitle: '',
              value: privacy.audiences[rule]!.label,
              valueColor: vh.textSecondary,
              onTap: () => _chooseAudience(context, ref, rule),
            ),
        ]),
        const _SectionTitle('Presence'),
        _RowGroup([
          _OnOffRow(
            icon: Icons.bolt_rounded,
            title: 'Online Status',
            subtitle: 'Show when you are active',
            value: privacy.onlineStatus,
            onChanged: (on) => save(privacy.copyWith(onlineStatus: on)),
          ),
          _OnOffRow(
            icon: CupertinoIcons.clock,
            title: 'Last Seen',
            subtitle: 'Show when you were last online',
            value: privacy.lastSeen,
            onChanged: (on) => save(privacy.copyWith(lastSeen: on)),
          ),
        ]),
        const _SectionTitle('Safety & notifications'),
        _RowGroup([
          _SettingRow(
            icon: Icons.block_rounded,
            title: 'Blocked Users',
            subtitle: '',
            value: privacy.isPreview ? '${privacy.blocked.length}' : null,
            valueColor: vh.textSecondary,
            onTap: () => _openScreen(context, 'GS42'),
          ),
          _SettingRow(
            icon: Icons.volume_off_rounded,
            title: 'Muted Users',
            subtitle: '',
            value: privacy.isPreview ? '${privacy.muted.length}' : null,
            valueColor: vh.textSecondary,
            onTap: () =>
                context.push('/settings/screen/GS42', extra: true),
          ),
          _OnOffRow(
            icon: Icons.notifications_none_rounded,
            title: 'Personalised Notifications',
            subtitle: 'Gifts, creators and activity tips',
            value: privacy.personalised,
            onChanged: (on) => save(privacy.copyWith(personalised: on)),
          ),
        ]),
        const SizedBox(height: 22),
        _FootNote(
          privacy.isPreview
              ? 'Changes are saved automatically. Each switch shows ON or OFF.'
              : 'Privacy settings cannot be changed yet.',
        ),
      ],
    );
  }
}

class _AudienceSheet extends StatefulWidget {
  const _AudienceSheet({required this.rule, required this.selected});
  final PrivacyRule rule;
  final Audience selected;

  @override
  State<_AudienceSheet> createState() => _AudienceSheetState();
}

class _AudienceSheetState extends State<_AudienceSheet> {
  late var _choice = widget.selected;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    void close([Audience? choice]) => Navigator.of(context).pop(choice);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: vh.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.rule.title,
                        style: _inter(vh.textPrimary, 14, FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.rule.question,
                        style: _inter(vh.textSecondary, 8.8, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: vh.bgSurface,
                  shape: const CircleBorder(),
                  child: _IconTap(
                    icon: Icons.close_rounded,
                    label: 'Close',
                    color: vh.textPrimary,
                    onTap: close,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _RowGroup([
              for (final audience in Audience.values)
                _RadioRow(
                  title: audience.label,
                  details: audience.details,
                  selected: audience == _choice,
                  onTap: () => setState(() => _choice = audience),
                ),
            ]),
            const SizedBox(height: 12),
            _BlueNote(
              title: 'You can change this at any time',
              lines: const ['Existing followers and chats stay available.'],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _GoldButton(
                    label: 'Save Changes',
                    icon: Icons.check_rounded,
                    onPressed: () => close(_choice),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _PlainButton(label: 'Cancel', onPressed: close)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.title,
    required this.details,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String details;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 9, 15, 9),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _inter(vh.textPrimary, 10, FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details,
                      style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: vh.bgBase,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? vh.brandBlue : vh.border,
                    width: selected ? 4.5 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// GS42 · Blocked & Muted Users (390 x 844).
class BlockedUsersScreen extends ConsumerStatefulWidget {
  const BlockedUsersScreen({super.key, this.showMuted = false});

  /// Opens on the Muted tab.
  final bool showMuted;

  @override
  ConsumerState<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends ConsumerState<BlockedUsersScreen> {
  late var _tab = widget.showMuted ? 1 : 0;

  void _remove(HiddenPerson person, {required bool blocked}) {
    final controller = ref.read(privacyProvider.notifier);
    final before = ref.read(privacyProvider);
    List<HiddenPerson> without(List<HiddenPerson> people) =>
        [for (final p in people) if (p.handle != person.handle) p];

    final done = controller.save(
      blocked
          ? before.copyWith(blocked: without(before.blocked))
          : before.copyWith(muted: without(before.muted)),
    );
    if (!_checkDone(context, done)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${person.name} is no longer ${blocked ? 'blocked' : 'muted'}.',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.save(before),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final privacy = ref.watch(privacyProvider);
    final blocked = privacy.blocked;
    final muted = privacy.muted;
    Widget card(HiddenPerson person, {required bool isBlocked}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _HiddenCard(
            person: person,
            blocked: isBlocked,
            onRemove: () => _remove(person, blocked: isBlocked),
          ),
        );
    Widget empty(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _Panel(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: _inter(context.vh.textSecondary, 9.5, FontWeight.w400),
            ),
          ),
        );

    return _SettingsPage(
      title: 'Blocked & Muted Users',
      subtitle: 'Blocked ${blocked.length} · Muted ${muted.length}',
      children: [
        _Segments(
          labels: ['Blocked (${blocked.length})', 'Muted (${muted.length})'],
          selected: _tab,
          onSelected: (index) => setState(() => _tab = index),
        ),
        const SizedBox(height: 14),
        if (_tab == 0) ...[
          if (blocked.isEmpty) empty('You have not blocked anyone.'),
          for (final person in blocked) card(person, isBlocked: true),
        ] else ...[
          if (muted.isEmpty) empty('You have not muted anyone.'),
          for (final person in muted) card(person, isBlocked: false),
        ],
        const SizedBox(height: 6),
        _BlueNote(
          title: 'Blocked and muted lists',
          lines: const [
            'Blocked users cannot message, follow, comment or see your profile.',
            'ON means blocked or muted. Switch a user off to unblock or unmute.',
            'Muted users are not told. Both lists are private.',
          ],
        ),
        // The first two muted people also show under the Blocked tab.
        if (_tab == 0 && muted.isNotEmpty) ...[
          const _SectionTitle('Muted users'),
          for (final person in muted.take(2)) card(person, isBlocked: false),
        ],
        const SizedBox(height: 14),
        const _FootNote(
          'Your blocked and muted lists are private and never shown to other '
          'users.',
        ),
      ],
    );
  }
}

class _HiddenCard extends StatelessWidget {
  const _HiddenCard({
    required this.person,
    required this.blocked,
    required this.onRemove,
  });
  final HiddenPerson person;
  final bool blocked;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final pink = person.handle.length.isOdd;
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 12, 15, 11),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  pink ? const Color(0xFFF0488C) : const Color(0xFF3B82F6),
                  const Color(0xFF7C3AED),
                ],
              ),
            ),
            child: const Icon(Icons.person, size: 17, color: _white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  person.handle,
                  style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      '${blocked ? 'Blocked' : 'Muted'} ${person.since}',
                      style: _inter(vh.textSecondary, 8.2, FontWeight.w400),
                    ),
                    const SizedBox(width: 9),
                    blocked
                        ? const _Tag('BLOCKED', _red, _paleRed)
                        : const _Tag('MUTED', _draft, _paleOrange),
                  ],
                ),
              ],
            ),
          ),
          _LabelledSwitch(
            value: true,
            label: blocked
                ? 'Blocked. Switch off to unblock ${person.name}'
                : 'Muted. Switch off to unmute ${person.name}',
            color: blocked ? _red : _draft,
            onChanged: (_) => onRemove(),
          ),
        ],
      ),
    );
  }
}

// GS43 · Privacy saved, loading and error states (390 x 844). Shows every look
// on one page, for checking the design.
class PrivacyStatesScreen extends ConsumerWidget {
  const PrivacyStatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final privacy = ref.watch(privacyProvider);
    return _SettingsPage(
      title: 'Privacy · Saved States',
      subtitle: 'Saved confirmation, private account, loading and error',
      children: [
        _GreenCard(
          icon: Icons.check_rounded,
          title: 'Privacy settings saved',
          message: 'Who can message me: '
              '${privacy.audiences[PrivacyRule.message]!.label}',
          tag: 'SAVED',
        ),
        const SizedBox(height: 12),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 15, 15, 18),
          child: Row(
            children: [
              _RoundIcon(
                Icons.lock,
                size: 42,
                color: vh.brandBlue,
                background: vh.bgSurfaceBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Private account is ON',
                      style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Only approved followers can see your posts, reels and '
                      'live streams. Existing followers stay.',
                      style: _inter(vh.textSecondary, 8.5, FontWeight.w400)
                          .copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _SwitchShape(true),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const _SectionTitle('Loading preferences'),
        const _LoadingRows('Loading privacy preferences…'),
        const SizedBox(height: 4),
        const _SectionTitle('Error state'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _RoundIcon(
                    Icons.warning_rounded,
                    size: 38,
                    color: _red,
                    background: _paleRed,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Couldn't save changes",
                          style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Check your connection. Your previous settings are '
                          'still active.',
                          style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 110,
                child: _SoftButton(
                  label: 'Retry',
                  icon: Icons.sync_rounded,
                  onPressed: () => _notice(context, 'This is a sample button.'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _BlueNote(
          title: 'Changes apply to new and existing posts',
          lines: const [
            'Some features, like messages from non-followers, follow these '
                'settings.',
          ],
        ),
        const SizedBox(height: 18),
        const _FootNote('Privacy settings are saved to your account on every '
            'change.'),
      ],
    );
  }
}

// ---------------------------------------------------------------- Shared parts

/// The switch picture, without any tapping.
class _SwitchShape extends StatelessWidget {
  const _SwitchShape(this.value);
  final bool value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 28,
      height: 16,
      padding: const EdgeInsets.all(2),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: value ? vh.brandBlue : vh.textMuted.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const SizedBox(
        width: 12,
        height: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(color: _white, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Setting row with ON or OFF beside its switch.
class _OnOffRow extends StatelessWidget {
  const _OnOffRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: _SettingRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          trailing: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value ? 'ON' : 'OFF',
                  style: _inter(
                    value ? _online : context.vh.textSecondary,
                    7.5,
                    FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 5),
                _SwitchShape(value),
                const SizedBox(width: 4),
              ],
            ),
          ),
          onTap: () => onChanged(!value),
        ),
      ),
    );
  }
}

/// Switch with ON or OFF under it.
class _LabelledSwitch extends StatelessWidget {
  const _LabelledSwitch({
    required this.value,
    required this.label,
    required this.onChanged,
    this.color = _online,
  });
  final bool value;

  /// Read out by screen readers.
  final String label;
  final ValueChanged<bool> onChanged;

  /// Colour of the word ON.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 0, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SwitchShape(value),
              const SizedBox(height: 5),
              ExcludeSemantics(
                child: Text(
                  value ? 'ON' : 'OFF',
                  style: _inter(
                    value ? color : context.vh.textSecondary,
                    7.5,
                    FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grey shapes shown while settings load.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: vh.bgSurface,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        );
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 13, 26, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final width in const [130.0, 114.0, 98.0])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  bar(18, 18),
                  const SizedBox(width: 10),
                  bar(width, 7),
                  const Spacer(),
                  bar(58, 15),
                ],
              ),
            ),
          Text(label, style: _inter(vh.textSecondary, 8.5, FontWeight.w400)),
        ],
      ),
    );
  }
}

/// Pale green card for something that worked.
class _GreenCard extends StatelessWidget {
  const _GreenCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.tag,
    this.child,
  });
  final IconData icon;
  final String title;
  final String message;
  final String tag;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
      decoration: BoxDecoration(
        color: _paleGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFE7D2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RoundIcon(icon, size: 36, color: _white, background: _green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _inter(_ink, 10.5, FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: _inter(
                        const Color(0xFF5B6B8C),
                        8.5,
                        FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              _Tag(tag, _online, _white),
            ],
          ),
          if (child case final content?) ...[
            const SizedBox(height: 12),
            content,
          ],
        ],
      ),
    );
  }
}
