// Help Center support pages: GS10 to GS18.
part of 'settings_screens.dart';

// DEMO DATA — replace with the support service when it is ready. Tickets,
// reports and chat messages stay in the app until it closes; nothing is sent.
const _agent = 'Tola';
const _sampleTickets = [
  SupportTicket(
    number: 48213,
    subject: 'Cannot change my email address',
    category: 'Account',
    priority: 'Medium',
    date: '23 Dec 2026',
    time: '14:32',
    email: 'ada@vocalhive.example',
    update: 'Agent replied · last update 23 Dec, 16:05',
  ),
  SupportTicket(
    number: 47901,
    subject: 'Music video stuck at processing',
    category: 'Technical',
    priority: 'Medium',
    date: '18 Dec 2026',
    time: '10:12',
    email: 'ada@vocalhive.example',
    update: 'Closed · 21 Dec 2026',
    resolved: true,
  ),
  SupportTicket(
    number: 47544,
    subject: 'Airtime purchase not delivered',
    category: 'Wallet',
    priority: 'High',
    date: '09 Dec 2026',
    time: '09:40',
    email: 'ada@vocalhive.example',
    update: 'Closed · 21 Dec 2026',
    resolved: true,
  ),
];

class SupportTicket {
  const SupportTicket({
    required this.number,
    required this.subject,
    required this.category,
    required this.priority,
    required this.date,
    required this.time,
    required this.email,
    required this.update,
    this.resolved = false,
  });

  final int number;
  final String subject;
  final String category;
  final String priority;
  final String date;
  final String time;
  final String email;

  /// Latest news about the ticket.
  final String update;
  final bool resolved;

  String get reference => '#VH-$number';
}

/// What the ticket page shows. [isNew] is true just after sending a ticket.
class TicketView {
  const TicketView(this.ticket, {this.isNew = false});
  final SupportTicket ticket;
  final bool isNew;
}

final supportRequestsProvider =
    AsyncNotifierProvider<SupportRequests, List<SupportTicket>>(
  SupportRequests.new,
);

/// The person's support tickets, newest first.
class SupportRequests extends AsyncNotifier<List<SupportTicket>> {
  // When the service is ready, load the tickets here. The loading and error
  // cards on the requests page then work without other changes.
  @override
  List<SupportTicket> build() => _sampleTickets;

  SupportTicket add({
    required String subject,
    required String category,
    required String email,
    String priority = 'Medium',
  }) {
    final current = state.value ?? const <SupportTicket>[];
    final now = DateTime.now();
    var last = 48213;
    for (final ticket in current) {
      if (ticket.number > last) last = ticket.number;
    }
    final ticket = SupportTicket(
      number: last + 1,
      subject: subject,
      category: category,
      priority: priority,
      date: _dateText(now),
      time: _timeText(now),
      email: email,
      update: 'Waiting for an agent',
    );
    state = AsyncData([ticket, ...current]);
    return ticket;
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int value) => value.toString().padLeft(2, '0');

String _dateText(DateTime d) => '${_two(d.day)} ${_months[d.month - 1]} ${d.year}';

String _timeText(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// 125750 -> "₦125,750.00".
String _money(num value) {
  final kobo = (value * 100).round();
  return '₦${VhFormat.thousands(kobo ~/ 100)}.${_two(kobo % 100)}';
}

String _platformName() {
  if (kIsWeb) return 'Web browser';
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'Android',
    TargetPlatform.iOS => 'iPhone',
    TargetPlatform.macOS => 'Mac',
    TargetPlatform.windows => 'Windows',
    _ => 'Other device',
  };
}

String _memberEmail(WidgetRef ref) {
  final auth = ref.read(authStateProvider);
  return auth is AuthAuthenticated ? auth.session.member.email : '';
}

/// Date first, then time. Null when the person closes either one.
Future<DateTime?> _pickDateTime(BuildContext context) async {
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(now.year - 2),
    lastDate: now,
  );
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(now),
  );
  if (time == null) return null;
  return DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

/// Bottom sheet with a short list of choices.
Future<String?> _choose(
  BuildContext context, {
  required String title,
  required List<String> options,
}) {
  return showVhSheet<String>(
    context: context,
    builder: (sheet) => VhSheet(
      title: title,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              ListTile(
                title: Text(
                  option,
                  style: _inter(sheet.vh.textPrimary, 13, FontWeight.w600),
                ),
                onTap: () => Navigator.of(sheet).pop(option),
              ),
          ],
        ),
      ),
    ),
  );
}

// GS10 · Customer Support (390 x 844).
class CustomerSupportScreen extends StatelessWidget {
  const CustomerSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String code) => _openScreen(context, code);

    return _SettingsPage(
      title: 'Customer Support',
      subtitle: 'Contact us and track your requests',
      children: [
        _HelpBanner(
          title: "We're here to help",
          message: 'Live chat replies in about 2 minutes.\nTickets within 24 hours.',
          button: 'Start Live Chat',
          onTap: () => open('GS16'),
        ),
        const _SectionTitle('Get help'),
        _RowGroup([
          _SettingRow(
            icon: CupertinoIcons.ticket_fill,
            title: 'Submit a Support Ticket',
            subtitle: 'Tell us what happened and attach a photo',
            onTap: () => open('GS11'),
          ),
          _SettingRow(
            icon: Icons.sms,
            title: 'Live Chat Support',
            subtitle: 'Chat with an agent',
            tag: const _Tag('ONLINE', _online, _paleGreen),
            onTap: () => open('GS16'),
          ),
          _SettingRow(
            icon: Icons.build_rounded,
            title: 'Report a Technical Problem',
            subtitle: 'Crashes, errors and pages that do not load',
            onTap: () => open('GS17'),
          ),
          _SettingRow(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Report a Payment or Wallet Issue',
            subtitle: 'Failed payments, coins, bills and refunds',
            onTap: () => open('GS18'),
          ),
          _SettingRow(
            icon: CupertinoIcons.tray,
            title: 'Track Support Requests',
            subtitle: 'See replies and past tickets',
            onTap: () => open('GS13'),
          ),
          _SettingRow(
            icon: Icons.help_outline_rounded,
            title: 'FAQs',
            subtitle: 'Quick answers to common questions',
            onTap: () => open('GS15'),
          ),
        ]),
        const _SectionTitle('Contact us directly'),
        _RowGroup([
          _SettingRow(
            icon: Icons.mail_outline_rounded,
            title: _supportEmail,
            subtitle: 'We reply within 24 hours',
            trailing: const _ActionText('Copy'),
            onTap: () => _copy(context, _supportEmail),
          ),
        ]),
        const SizedBox(height: 10),
        const _InfoNote(
          icon: Icons.lock,
          color: _draft,
          background: _paleOrange,
          title: 'Keep your account safe',
          lines: ['Never share your password, wallet PIN or OTP with anyone.'],
        ),
      ],
    );
  }
}

// GS11 · Submit a Support Ticket (390 x 844).
class SubmitTicketScreen extends ConsumerStatefulWidget {
  const SubmitTicketScreen({super.key});

  @override
  ConsumerState<SubmitTicketScreen> createState() => _SubmitTicketScreenState();
}

class _SubmitTicketScreenState extends ConsumerState<SubmitTicketScreen> {
  final _subject = TextEditingController();
  final _details = TextEditingController();
  late final _email = TextEditingController(text: _memberEmail(ref));
  var _category = 'Account';
  var _priority = 'Medium';
  var _diagnostics = true;
  String? _photo;

  @override
  void initState() {
    super.initState();
    _subject.addListener(_refresh);
    _details.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _subject.dispose();
    _details.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final subject = _subject.text.trim();
    final email = _email.text.trim();
    if (subject.isEmpty) return _notice(context, 'Add a subject first.');
    if (_details.text.trim().isEmpty) {
      return _notice(context, 'Describe the problem first.');
    }
    if (!email.contains('@')) {
      return _notice(context, 'Enter an email address we can reply to.');
    }
    final ticket = ref.read(supportRequestsProvider.notifier).add(
          subject: subject,
          category: _category,
          priority: _priority,
          email: email,
        );
    _showSent(context, ticket);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final hasSubject = _subject.text.trim().isNotEmpty;
    final hasDetails = _details.text.trim().isNotEmpty;
    final (step, stepName) = !hasSubject
        ? (1, 'Ticket details')
        : !hasDetails
            ? (2, 'Describe the problem')
            : (3, 'Check and submit');

    return _SettingsPage(
      title: 'Submit a Support Ticket',
      subtitle: 'Tell us what happened. We reply by email and in the app.',
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Step $step of 3',
                style: _inter(vh.brandBlue, 8.5, FontWeight.w700),
              ),
            ),
            Text(
              stepName,
              style: _inter(vh.textSecondary, 8.5, FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: step / 3,
            minHeight: 5,
            color: _amber,
            backgroundColor: vh.border,
          ),
        ),
        const _SectionTitle('Category'),
        _Chips(
          options: const ['Account', 'Wallet', 'Technical', 'Content', 'Other'],
          selected: _category,
          onSelected: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: 12),
        _FieldCard(
          label: 'Subject',
          controller: _subject,
          hint: 'e.g. Cannot change my email address',
          maxLength: 80,
        ),
        const _FieldLabel('Describe the problem'),
        _DescriptionBox(
          controller: _details,
          hint: 'What happened, and what did you expect?',
        ),
        const SizedBox(height: 10),
        _RowGroup([
          _AttachRow(
            title: 'Attach a screenshot',
            photo: _photo,
            onChanged: (value) => setState(() => _photo = value),
          ),
        ]),
        const _SectionTitle('Priority'),
        _Chips(
          options: const ['Low', 'Medium', 'High'],
          selected: _priority,
          onSelected: (value) => setState(() => _priority = value),
        ),
        const SizedBox(height: 12),
        _FieldCard(
          label: 'Contact email',
          icon: Icons.mail_outline_rounded,
          controller: _email,
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 10),
        _RowGroup([
          _SwitchRow(
            icon: Icons.info_outline_rounded,
            title: 'Share app diagnostics',
            subtitle: 'App version, device model and recent error codes',
            value: _diagnostics,
            onChanged: (value) => setState(() => _diagnostics = value),
          ),
        ]),
        const SizedBox(height: 14),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.brandBlue,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'What happens next?',
          lines: const [
            'You get a ticket number, then updates by email and in-app '
                'notification. Track it any time in the Help Center.',
          ],
        ),
        const SizedBox(height: 28),
        _GoldButton(
          label: 'Submit Ticket',
          icon: CupertinoIcons.paperplane_fill,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Replaces the form, so Back does not return to a ticket already sent.
void _showSent(BuildContext context, SupportTicket ticket) {
  context.pushReplacement(
    '/settings/screen/GS12',
    extra: TicketView(ticket, isNew: true),
  );
}

// GS12 · Ticket Submitted (390 x 844). Also shows an older ticket.
class TicketScreen extends ConsumerWidget {
  const TicketScreen({super.key, this.view});
  final TicketView? view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final isNew = view?.isNew ?? false;
    final ticket = view?.ticket ?? _sampleTickets.first;

    return _SettingsPage(
      title: isNew ? 'Ticket Submitted' : 'Ticket Details',
      subtitle: 'Support · Reference ${ticket.reference}',
      children: [
        if (isNew) ...[
          const SizedBox(height: 22),
          Center(
            child: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: _paleGreen,
                shape: BoxShape.circle,
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFF16A34A),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, size: 26, color: _white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ticket submitted',
            textAlign: TextAlign.center,
            style: _inter(vh.textPrimary, 15, FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            ticket.email.isEmpty
                ? 'We received your request'
                : 'We sent a confirmation to ${ticket.email}',
            textAlign: TextAlign.center,
            style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
          ),
          const SizedBox(height: 16),
        ],
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ticket ${ticket.reference}',
                      style: _inter(vh.textPrimary, 11, FontWeight.w700),
                    ),
                  ),
                  ticket.resolved
                      ? const _Tag('RESOLVED', _online, _paleGreen)
                      : const _Tag('OPEN · IN REVIEW', _draft, _paleOrange),
                ],
              ),
              const SizedBox(height: 6),
              Divider(height: 1, thickness: 1, color: vh.border),
              const SizedBox(height: 4),
              _KeyValues([
                ('Issue', ticket.subject, null),
                ('Category', ticket.category, null),
                ('Priority', ticket.priority, null),
                ('Submitted', '${ticket.date} · ${ticket.time}', null),
                if (ticket.resolved)
                  ('Status', ticket.update, _online)
                else
                  ('Expected reply', 'Within 24 hours', vh.brandBlue),
                if (ticket.email.isNotEmpty)
                  ('Contact email', ticket.email, null),
              ]),
            ],
          ),
        ),
        if (!ticket.resolved) ...[
          const SizedBox(height: 14),
          _InfoNote(
            icon: Icons.info_outline_rounded,
            color: vh.brandBlue,
            background: vh.bgSurfaceBlue,
            textColor: vh.textSecondary,
            title: 'What happens next?',
            lines: const [
              'A support agent reviews your ticket and replies by email.',
              'Every status change also appears in Track Support Requests.',
            ],
          ),
        ],
        SizedBox(height: isNew ? 72 : 20),
        Row(
          children: [
            Expanded(
              child: _GoldButton(
                label: isNew ? 'Track Ticket' : 'All Requests',
                icon: CupertinoIcons.tray,
                onPressed: () => context.canPop() && !isNew
                    ? context.pop()
                    : context.pushReplacement('/settings/screen/GS13'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PlainButton(
                label: 'Back to Help Center',
                onPressed: () => context.go(Routes.settingsHelp),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const _FootNote('Keep your ticket number for faster help.'),
      ],
    );
  }
}

// GS13 · My Support Requests (390 x 844).
class SupportRequestsScreen extends ConsumerStatefulWidget {
  const SupportRequestsScreen({super.key});

  @override
  ConsumerState<SupportRequestsScreen> createState() =>
      _SupportRequestsScreenState();
}

class _SupportRequestsScreenState extends ConsumerState<SupportRequestsScreen> {
  /// 0 all, 1 open, 2 resolved.
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final requests = ref.watch(supportRequestsProvider);
    final all = requests.value ?? const <SupportTicket>[];
    final open = [for (final t in all) if (!t.resolved) t];
    final resolved = [for (final t in all) if (t.resolved) t];
    void newTicket() => _openScreen(context, 'GS11');

    return _SettingsPage(
      title: 'My Support Requests',
      subtitle: '${open.length} open · ${resolved.length} resolved',
      action: TextButton(
        onPressed: newTicket,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(56, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const _ActionText('New Ticket'),
      ),
      children: [
        _Segments(
          labels: [
            'All (${all.length})',
            'Open (${open.length})',
            'Resolved (${resolved.length})',
          ],
          selected: _tab,
          onSelected: (index) => setState(() => _tab = index),
        ),
        const SizedBox(height: 12),
        ...requests.when<List<Widget>>(
          loading: () => const [_RequestsLoading()],
          error: (_, _) => [
            _RequestsError(
              onRetry: () => ref.invalidate(supportRequestsProvider),
            ),
          ],
          data: (_) {
            final shown = [all, open, resolved][_tab];
            if (shown.isEmpty) return [_RequestsEmpty(onSubmit: newTicket)];
            return [
              for (final ticket in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TicketCard(ticket),
                ),
            ];
          },
        ),
        const SizedBox(height: 8),
        _GoldButton(
          label: 'Submit a New Ticket',
          icon: CupertinoIcons.ticket_fill,
          onPressed: newTicket,
        ),
        const SizedBox(height: 14),
        _RowGroup([
          _SettingRow(
            icon: Icons.sms,
            title: 'Need urgent help?',
            subtitle: 'Live chat replies in about 2 minutes',
            tag: const _Tag('ONLINE', _online, _paleGreen),
            onTap: () => _openScreen(context, 'GS16'),
          ),
        ]),
        const SizedBox(height: 16),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Support history',
          lines: const ['Resolved requests stay in this list for 12 months.'],
        ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard(this.ticket);
  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _Panel(
      onTap: () => context.push(
        '/settings/screen/GS12',
        extra: TicketView(ticket),
      ),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.reference,
                  style: _inter(vh.brandBlue, 8.5, FontWeight.w700),
                ),
              ),
              ticket.resolved
                  ? const _Tag('Resolved', _online, _paleGreen)
                  : const _Tag('In review', _draft, _paleOrange),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${ticket.category} · Submitted ${ticket.date}',
                      style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: vh.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(height: 1, thickness: 1, color: vh.border),
          const SizedBox(height: 7),
          Row(
            children: [
              Icon(
                ticket.resolved ? Icons.check_rounded : CupertinoIcons.clock,
                size: 11,
                color: ticket.resolved ? _online : _draft,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  ticket.update,
                  style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// GS14 · Support states (390 x 844). The three cards are the ones the requests
// page uses; this page shows them together so they can be checked.
class SupportStatesScreen extends ConsumerWidget {
  const SupportStatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsPage(
      title: 'Support · States',
      subtitle: 'Loading, empty and error states for support requests',
      children: [
        const _SectionTitle('Loading'),
        const _RequestsLoading(),
        const _SectionTitle('Empty state'),
        _RequestsEmpty(onSubmit: () => _openScreen(context, 'GS11')),
        const _SectionTitle('Error state'),
        _RequestsError(onRetry: () => ref.invalidate(supportRequestsProvider)),
        const SizedBox(height: 20),
        const _FootNote(
          'Support request states · every list uses the same loading, empty '
          'and error pattern.',
        ),
      ],
    );
  }
}

class _RequestsLoading extends StatelessWidget {
  const _RequestsLoading();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget bar(double? width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: vh.bgSurface,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        );
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 11, 16, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final width in const [150.0, 128.0, 106.0])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  bar(22, 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(width, 8),
                        const SizedBox(height: 4),
                        bar(null, 6),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  bar(58, 14),
                ],
              ),
            ),
          Text(
            'Loading your requests…',
            style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _RequestsEmpty extends StatelessWidget {
  const _RequestsEmpty({required this.onSubmit});
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _StateCard(
      icon: CupertinoIcons.tray,
      iconColor: vh.textSecondary,
      iconBackground: vh.bgSurface,
      title: 'No support requests yet',
      message: 'When you contact support, your tickets appear here.',
      button: _SoftButton(label: 'Submit a Ticket', onPressed: onSubmit),
      buttonWidth: 154,
    );
  }
}

class _RequestsError extends StatelessWidget {
  const _RequestsError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateCard(
      icon: Icons.warning_rounded,
      iconColor: _red,
      iconBackground: _paleRed,
      title: "Couldn't load requests",
      message: 'Check your connection and try again.',
      button: _SoftButton(
        label: 'Retry',
        icon: Icons.sync_rounded,
        onPressed: onRetry,
      ),
      buttonWidth: 122,
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.button,
    required this.buttonWidth,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final Widget button;
  final double buttonWidth;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _Panel(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
          ),
          const SizedBox(height: 12),
          SizedBox(width: buttonWidth, child: button),
        ],
      ),
    );
  }
}

class _Faq {
  const _Faq(
    this.category,
    this.question,
    this.answer, {
    this.popular = false,
  });
  final String category;
  final String question;
  final String answer;
  final bool popular;
}

// Check these answers against the finished app before release.
const _faqs = [
  _Faq(
    'Account',
    'How do I change my app language?',
    'Open General Settings > Language Settings, select your language and tap '
        'Apply Language.',
    popular: true,
  ),
  _Faq(
    'Account',
    'Why did my theme change?',
    'When Appearance & Theme is set to System, Vocalhive follows your phone. '
        'Choose Light or Dark to keep one theme.',
    popular: true,
  ),
  _Faq(
    'Account',
    'How do I delete my account?',
    'Open General Settings > Account Management, then choose Deactivate or '
        'delete account.',
    popular: true,
  ),
  _Faq(
    'Wallet',
    'My payment failed. What now?',
    'Check your wallet history first. If money left your wallet, open Customer '
        'Support > Report a Payment or Wallet Issue.',
    popular: true,
  ),
  _Faq(
    'Account',
    'How do I turn on two-factor authentication?',
    'Open General Settings > Security Settings, then choose Two-factor '
        'authentication.',
    popular: true,
  ),
  _Faq(
    'Wallet',
    'Where can I see my past payments?',
    'Open your Wallet and tap See All next to Recent Transactions.',
  ),
  _Faq(
    'Studio',
    'Where are my saved songs?',
    'Open Vocal Studio, then Library. Your projects are listed there.',
  ),
  _Faq(
    'Contest',
    'How do I enter the VR Music Contest?',
    'Open the Contests tab, tap Register now and complete the registration '
        'form.',
  ),
];

// GS15 · FAQs (390 x 844).
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _search = TextEditingController();
  var _category = 'Popular';
  String? _open = _faqs.first.question;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final query = _search.text.trim().toLowerCase();
    // A search looks through every topic.
    final shown = [
      for (final faq in _faqs)
        if (query.isNotEmpty
            ? '${faq.question} ${faq.answer}'.toLowerCase().contains(query)
            : _category == 'Popular'
                ? faq.popular
                : faq.category == _category)
          faq,
    ];

    return _SettingsPage(
      title: 'FAQs',
      subtitle: 'Quick answers to common questions',
      children: [
        _FieldCard(
          label: 'Search FAQs',
          icon: Icons.search_rounded,
          controller: _search,
          hint: 'Search questions…',
          trailing: query.isEmpty
              ? null
              : _IconTap(
                  icon: Icons.close_rounded,
                  label: 'Clear search',
                  onTap: _search.clear,
                ),
        ),
        const SizedBox(height: 10),
        _Chips(
          options: const ['Popular', 'Account', 'Wallet', 'Studio', 'Contest'],
          selected: query.isEmpty ? _category : '',
          onSelected: (value) => setState(() {
            _search.clear();
            _category = value;
          }),
        ),
        const SizedBox(height: 12),
        _Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: shown.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No answers found. Try other words or contact support.',
                    textAlign: TextAlign.center,
                    style: _inter(vh.textSecondary, 9, FontWeight.w400),
                  ),
                )
              : Column(
                  children: [
                    for (final (index, faq) in shown.indexed) ...[
                      if (index > 0)
                        Divider(height: 1, thickness: 1, color: vh.border),
                      _FaqRow(
                        faq: faq,
                        open: _open == faq.question,
                        onTap: () => setState(
                          () => _open =
                              _open == faq.question ? null : faq.question,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 10),
        const _SectionTitle('Still need help?'),
        _RowGroup([
          _SettingRow(
            icon: Icons.headphones_rounded,
            title: 'Contact Customer Support',
            subtitle: 'Tickets, reports and live chat',
            onTap: () => _openScreen(context, 'GS10'),
          ),
          _SettingRow(
            icon: CupertinoIcons.ticket_fill,
            title: 'Submit a Support Ticket',
            subtitle: 'Send the details and attach a screenshot',
            onTap: () => _openScreen(context, 'GS11'),
          ),
        ]),
        const SizedBox(height: 18),
        const _FootNote(
          'FAQ answers updated 23 Dec 2026 · Contact support if your question '
          'is not listed.',
        ),
      ],
    );
  }
}

class _FaqRow extends StatelessWidget {
  const _FaqRow({required this.faq, required this.open, required this.onTap});
  final _Faq faq;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      style: _inter(vh.textPrimary, 10, FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.chevron_right_rounded,
                    size: 17,
                    color: open ? vh.brandBlue : vh.textSecondary,
                  ),
                ],
              ),
              if (open)
                Padding(
                  padding: const EdgeInsets.only(top: 5, right: 20, bottom: 8),
                  child: Text(
                    faq.answer,
                    style: _inter(vh.textSecondary, 8.8, FontWeight.w400)
                        .copyWith(height: 1.4),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage(this.text, this.time, {this.mine = false, this.photo});
  final String text;
  final String time;
  final bool mine;
  final String? photo;
}

const _sampleChat = [
  _ChatMessage('Hi Ada! How can I help you today?', '14:28'),
  _ChatMessage(
    'My app language changed, but some menus stay in English.',
    '14:29 · Delivered',
    mine: true,
  ),
  _ChatMessage(
    'Thanks! Which menu is still in English? A screenshot helps us fix it.',
    '14:29',
  ),
  _ChatMessage('The Wallet bill payments menu.', '14:30', mine: true),
];

// GS16 · Live Chat Support (390 x 844).
class LiveChatScreen extends StatefulWidget {
  const LiveChatScreen({super.key});

  @override
  State<LiveChatScreen> createState() => _LiveChatScreenState();
}

class _LiveChatScreenState extends State<LiveChatScreen> {
  final _input = TextEditingController();
  final _newest = GlobalKey();
  final _messages = [..._sampleChat];
  var _typing = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send(String text, {String? photo}) {
    final message = text.trim();
    if (message.isEmpty && photo == null) return;
    setState(() {
      _typing = false;
      _messages.add(
        _ChatMessage(
          message,
          _timeText(DateTime.now()),
          mine: true,
          photo: photo,
        ),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _newest.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  Future<void> _sendPhoto() async {
    final photos = await pickPhotos(context);
    if (!mounted || photos.isEmpty) return;
    _send('', photo: photos.first);
  }

  void _sendInput() {
    _send(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Live Chat Support',
      subtitle: 'Support agent · Online now',
      footer: _ChatInput(
        controller: _input,
        onAdd: _sendPhoto,
        onSend: _sendInput,
      ),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: _paleGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sms, size: 9, color: _online),
                  const SizedBox(width: 4),
                  Text(
                    'ONLINE · REPLIES IN ~2 MIN',
                    style: _inter(_online, 7.3, FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              'Agent: $_agent',
              style: _inter(vh.textSecondary, 8.5, FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // One column, so the newest message always exists to scroll to.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, message) in _messages.indexed)
              _ChatBubble(
                message,
                key: index == _messages.length - 1 ? _newest : null,
              ),
            if (_typing) const _TypingRow(),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 5,
          runSpacing: 6,
          children: [
            _Chip(label: 'Send screenshot', onTap: _sendPhoto),
            for (final reply in const ['Change language', 'Talk to a human'])
              _Chip(label: reply, onTap: () => _send(reply)),
          ],
        ),
        const SizedBox(height: 14),
        const _InfoNote(
          icon: Icons.lock,
          color: _draft,
          background: _paleOrange,
          title: 'Keep your account safe',
          lines: [
            'Never share your password, wallet PIN or OTP in chat. Agents '
                'never ask for them.',
          ],
        ),
        const SizedBox(height: 20),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chat details',
                style: _inter(vh.textPrimary, 10, FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const _KeyValues([
                ('Channel', 'Live chat · Help Center', null),
                ('Agent', '$_agent · Customer Support', null),
                ('Transcript', 'Sent to your email after chat', null),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgentAvatar extends StatelessWidget {
  const _AgentAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: _bubbleGradient,
      ),
      child: const Icon(Icons.headphones_rounded, size: 13, color: _white),
    );
  }
}

const _bubbleGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF3B82F6), Color(0xFF1A56D0)],
);

class _ChatBubble extends StatelessWidget {
  const _ChatBubble(this.message, {super.key});
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final mine = message.mine;
    final photo = message.photo;
    return Padding(
      padding: EdgeInsets.only(left: mine ? 60 : 0, right: mine ? 0 : 40, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!mine) ...[
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: _AgentAvatar(),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(minHeight: 34),
                  padding: photo == null
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 11)
                      : const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: mine ? null : vh.bgBase,
                    gradient: mine ? _bubbleGradient : null,
                    border: mine ? null : Border.all(color: vh.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: photo == null
                      ? Text(
                          message.text,
                          style: _inter(
                            mine ? _white : vh.textPrimary,
                            9,
                            FontWeight.w500,
                          ).copyWith(height: 1.35),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: VhMediaImage(
                            photo,
                            width: 150,
                            height: 150,
                            cacheWidth: 450,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.time,
                  style: _inter(vh.textSecondary, 7.5, FontWeight.w400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingRow extends StatelessWidget {
  const _TypingRow();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const _AgentAvatar(),
          const SizedBox(width: 8),
          Container(
            width: 66,
            height: 28,
            decoration: BoxDecoration(
              color: vh.bgBase,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: vh.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final alpha in const [0.4, 0.65, 1.0])
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: vh.brandBlue.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$_agent is typing…',
            style: _inter(vh.textMuted, 8.5, FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.onAdd,
    required this.onSend,
  });
  final TextEditingController controller;
  final VoidCallback onAdd;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      // Leaves room for the round Create button of the bottom bar.
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(4, 0, 6, 0),
        decoration: BoxDecoration(
          color: vh.bgBase,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: vh.border),
        ),
        child: Row(
          children: [
            _IconTap(
              icon: Icons.add_rounded,
              label: 'Add a photo',
              color: vh.textPrimary,
              onTap: onAdd,
            ),
            Expanded(
              child: _PlainTextField(
                controller: controller,
                hint: 'Type a message…',
                style: _inter(vh.textPrimary, 10, FontWeight.w400),
                maxLines: 4,
                minLines: 1,
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Send message',
              child: GestureDetector(
                onTap: onSend,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _bubbleGradient,
                  ),
                  child: const Icon(
                    CupertinoIcons.paperplane_fill,
                    size: 13,
                    color: _white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// GS17 · Report a Technical Problem (390 x 844).
class ReportProblemScreen extends ConsumerStatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  ConsumerState<ReportProblemScreen> createState() =>
      _ReportProblemScreenState();
}

class _ReportProblemScreenState extends ConsumerState<ReportProblemScreen> {
  final _details = TextEditingController();
  var _area = 'App';
  var _device = _platformName();
  var _diagnostics = true;
  var _when = 'Just now · Once';
  String? _photo;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickDevice() async {
    final choice = await _choose(
      context,
      title: 'Which device?',
      options: {
        _platformName(),
        'Android',
        'iPhone',
        'Tablet',
        'Web browser',
        'Other device',
      }.toList(),
    );
    if (choice != null && mounted) setState(() => _device = choice);
  }

  Future<void> _pickWhen() async {
    final date = await _pickDateTime(context);
    if (date == null || !mounted) return;
    final often = await _choose(
      context,
      title: 'How often does it happen?',
      options: const ['Once', 'Sometimes', 'Often', 'Every time'],
    );
    if (!mounted) return;
    final today = DateUtils.isSameDay(date, DateTime.now());
    setState(
      () => _when = [
        today ? 'Today' : _dateText(date),
        _timeText(date),
        if (often != null) often,
      ].join(' · '),
    );
  }

  void _submit() {
    if (_details.text.trim().isEmpty) {
      return _notice(context, 'Describe the problem first.');
    }
    final ticket = ref.read(supportRequestsProvider.notifier).add(
          subject: 'Technical problem: $_area',
          category: 'Technical',
          email: _memberEmail(ref),
        );
    _showSent(context, ticket);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Report a Technical Problem',
      subtitle: 'Tell us what went wrong. Logs help us fix it faster.',
      children: [
        const _SectionTitle('What is affected?'),
        _Chips(
          options: const ['App', 'Studio', 'Wallet', 'Live / Contest'],
          selected: _area,
          onSelected: (value) => setState(() => _area = value),
        ),
        const SizedBox(height: 12),
        _FieldCard(
          label: 'Device',
          icon: Icons.smartphone_rounded,
          value: _device,
          onTap: _pickDevice,
          trailing: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: vh.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        _FieldCard(
          label: 'App version',
          value: 'Vocalhive v${AppConfig.appVersion} · build $_appBuild',
          locked: true,
          trailing: Icon(Icons.lock, size: 14, color: vh.textMuted),
        ),
        const _FieldLabel('Describe the problem'),
        _DescriptionBox(
          controller: _details,
          hint: 'What were you doing, and what did you see?',
        ),
        const SizedBox(height: 10),
        _RowGroup([
          _AttachRow(
            title: 'Attach screenshot',
            subtitle: 'Show us the screen with the problem',
            photo: _photo,
            onChanged: (value) => setState(() => _photo = value),
          ),
          _SwitchRow(
            icon: CupertinoIcons.doc_text,
            title: 'Attach diagnostics',
            subtitle: 'App version, device model, recent error codes',
            value: _diagnostics,
            onChanged: (value) => setState(() => _diagnostics = value),
          ),
        ]),
        const SizedBox(height: 14),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.brandBlue,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'What is included in diagnostics?',
          lines: const [
            'Device model, app version, network type and error codes.',
            'Message content, passwords and wallet data are never included.',
          ],
        ),
        const SizedBox(height: 14),
        _FieldCard(
          label: 'When did it happen?',
          icon: CupertinoIcons.clock,
          iconColor: vh.brandBlue,
          value: _when,
          onTap: _pickWhen,
          trailing: Icon(
            Icons.chevron_right_rounded,
            size: 17,
            color: vh.textSecondary,
          ),
        ),
        const SizedBox(height: 40),
        _GoldButton(
          label: 'Submit Report',
          icon: CupertinoIcons.paperplane_fill,
          onPressed: _submit,
        ),
      ],
    );
  }
}

// GS18 · Report a Payment Issue (390 x 844).
class ReportPaymentScreen extends ConsumerStatefulWidget {
  const ReportPaymentScreen({super.key});

  @override
  ConsumerState<ReportPaymentScreen> createState() =>
      _ReportPaymentScreenState();
}

class _ReportPaymentScreenState extends ConsumerState<ReportPaymentScreen> {
  final _transaction = TextEditingController();
  final _amount = TextEditingController();
  final _details = TextEditingController();
  var _type = 'Failed payment';
  String? _date;
  String? _photo;

  @override
  void dispose() {
    _transaction.dispose();
    _amount.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await _pickDateTime(context);
    if (date == null || !mounted) return;
    setState(() => _date = '${_dateText(date)} · ${_timeText(date)}');
  }

  /// Fills the form from a payment in the wallet history.
  Future<void> _find() async {
    final payments = ref.read(walletControllerProvider).transactions;
    final index = await showVhSheet<int>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Choose a payment',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (payments.isEmpty)
                Text(
                  'You have no payments yet.',
                  style: _inter(sheet.vh.textSecondary, 12, FontWeight.w400),
                ),
              for (final (index, payment) in payments.indexed)
                ListTile(
                  title: Text(
                    payment.title,
                    style: _inter(sheet.vh.textPrimary, 12.5, FontWeight.w600),
                  ),
                  subtitle: Text(
                    payment.time,
                    style: _inter(sheet.vh.textSecondary, 11, FontWeight.w400),
                  ),
                  trailing: Text(
                    payment.signedAmount,
                    style: _inter(sheet.vh.textPrimary, 11.5, FontWeight.w700),
                  ),
                  onTap: () => Navigator.of(sheet).pop(index),
                ),
            ],
          ),
        ),
      ),
    );
    if (index == null || !mounted) return;
    final payment = payments[index];
    setState(() {
      _transaction.text = payment.id.toUpperCase();
      _amount.text = payment.category == 'V-Coin'
          ? '${payment.amount} coins'
          : _money(payment.amount);
      _date = payment.time;
    });
  }

  void _submit() {
    if (_transaction.text.trim().isEmpty) {
      return _notice(context, 'Add the transaction ID, or tap Find.');
    }
    if (_details.text.trim().isEmpty) {
      return _notice(context, 'Tell us what happened first.');
    }
    final ticket = ref.read(supportRequestsProvider.notifier).add(
          subject: '$_type · ${_transaction.text.trim()}',
          category: 'Wallet',
          priority: 'High',
          email: _memberEmail(ref),
        );
    _showSent(context, ticket);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    return _SettingsPage(
      title: 'Report a Payment Issue',
      subtitle: 'Failed payments, coins, bills and refunds',
      children: [
        const _SectionTitle('Issue type'),
        _Chips(
          options: const [
            'Failed payment',
            'Double charge',
            'Missing coins',
            'Bill payment',
            'Refund',
            'Other',
          ],
          selected: _type,
          onSelected: (value) => setState(() => _type = value),
        ),
        const SizedBox(height: 12),
        _FieldCard(
          label: 'Transaction ID',
          icon: Icons.receipt_long_rounded,
          controller: _transaction,
          hint: 'e.g. TXN-2026-00842',
          trailing: InkWell(
            onTap: _find,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: _ActionText('Find'),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _FieldCard(
          label: 'Amount',
          controller: _amount,
          hint: '₦0.00',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 10),
        _FieldCard(
          label: 'Date of payment',
          icon: CupertinoIcons.clock,
          value: _date ?? 'Choose the date and time',
          isPlaceholder: _date == null,
          onTap: _pickDate,
        ),
        const _FieldLabel('What happened?'),
        _DescriptionBox(
          controller: _details,
          hint: 'e.g. I paid for airtime and the money left my wallet, but '
              'the recharge did not arrive.',
          showCount: false,
        ),
        const SizedBox(height: 10),
        const _InfoNote(
          icon: Icons.lock,
          color: _red,
          background: _paleRed,
          title: 'Never share your PIN or OTP',
          lines: [
            'Vocalhive staff never ask for your wallet PIN, OTP or full card '
                'number.',
          ],
        ),
        const SizedBox(height: 12),
        _RowGroup([
          _AttachRow(
            title: 'Attach receipt screenshot',
            photo: _photo,
            onChanged: (value) => setState(() => _photo = value),
          ),
        ]),
        const SizedBox(height: 8),
        _RowGroup([
          _SettingRow(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Wallet balance',
            subtitle: 'Available now',
            trailing: Text(
              wallet.balanceVisible ? _money(wallet.cash) : '••••••',
              style: _inter(vh.textPrimary, 9.5, FontWeight.w700),
            ),
            onTap: () => context.push(Routes.wallet),
          ),
        ]),
        const SizedBox(height: 40),
        _GoldButton(
          label: 'Submit Report',
          icon: CupertinoIcons.paperplane_fill,
          onPressed: _submit,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Shared parts

const _red = Color(0xFFDC2626);
const _paleRed = Color(0xFFFDECEA);

/// White rounded card.
class _Panel extends StatelessWidget {
  const _Panel({required this.child, required this.padding, this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: vh.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

const _goldGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFC24A), Color(0xFFF59E0B)],
);

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.selected = false});
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 26),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? null : vh.bgBase,
            gradient: selected ? _goldGradient : null,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? const Color(0xFFF7A823) : vh.border,
            ),
          ),
          child: Text(
            label,
            style: _inter(
              selected ? _ink : vh.textSecondary,
              8.3,
              selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 5,
      runSpacing: 6,
      children: [
        for (final option in options)
          _Chip(
            label: option,
            selected: option == selected,
            onTap: () => onSelected(option),
          ),
      ],
    );
  }
}

/// Text field without the theme's own box, for use inside a card.
class _PlainTextField extends StatelessWidget {
  const _PlainTextField({
    required this.controller,
    required this.hint,
    required this.style,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.focusNode,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: minLines,
      inputFormatters: [
        if (maxLength case final limit?) LengthLimitingTextInputFormatter(limit),
      ],
      textCapitalization: keyboardType == null ||
              keyboardType == TextInputType.multiline
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      style: style,
      decoration: InputDecoration(
        hintText: hint,
        hintMaxLines: 3,
        hintStyle: _inter(
          context.vh.textMuted,
          style.fontSize ?? 10,
          FontWeight.w400,
        ).copyWith(height: style.height),
        isDense: true,
        filled: false,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
  }
}

/// Card with a small label over a text field or a fixed value.
class _FieldCard extends StatefulWidget {
  const _FieldCard({
    required this.label,
    this.controller,
    this.hint = '',
    this.value,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.keyboardType,
    this.maxLength,
    this.locked = false,
    this.isPlaceholder = false,
  });

  final String label;

  /// Set for a field the person types in; otherwise [value] shows.
  final TextEditingController? controller;
  final String hint;
  final String? value;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool locked;
  final bool isPlaceholder;

  @override
  State<_FieldCard> createState() => _FieldCardState();
}

class _FieldCardState extends State<_FieldCard> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final controller = widget.controller;
    final style = _inter(
      widget.isPlaceholder
          ? vh.textMuted
          : widget.locked
              ? vh.textSecondary
              : vh.textPrimary,
      10.5,
      widget.isPlaceholder ? FontWeight.w400 : FontWeight.w700,
    );
    return Material(
      color: widget.locked ? vh.bgSurface : vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: vh.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // A tap anywhere on the card starts typing.
        onTap: controller == null ? widget.onTap : _focus.requestFocus,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(11, 6, 10, 6),
          child: Row(
            children: [
              if (widget.icon case final icon?) ...[
                Icon(
                  icon,
                  size: 16,
                  color: widget.iconColor ?? vh.textSecondary,
                ),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: _inter(vh.textSecondary, 7.8, FontWeight.w500),
                    ),
                    const SizedBox(height: 3),
                    if (controller != null)
                      _PlainTextField(
                        controller: controller,
                        focusNode: _focus,
                        hint: widget.hint,
                        style: style,
                        keyboardType: widget.keyboardType,
                        maxLength: widget.maxLength,
                      )
                    else
                      Text(widget.value ?? '', style: style),
                  ],
                ),
              ),
              if (widget.trailing case final trailing?) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 11, 2, 6),
      child: Text(
        text,
        style: _inter(context.vh.textSecondary, 8.5, FontWeight.w500),
      ),
    );
  }
}

/// Blue-edged box for longer text, with a character count.
class _DescriptionBox extends StatelessWidget {
  const _DescriptionBox({
    required this.controller,
    required this.hint,
    this.showCount = true,
  });
  final TextEditingController controller;
  final String hint;
  final bool showCount;

  static const _limit = 1000;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 7),
      decoration: BoxDecoration(
        color: vh.bgBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: vh.brandBlue, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _PlainTextField(
            controller: controller,
            hint: hint,
            style: _inter(vh.textPrimary, 9.5, FontWeight.w400)
                .copyWith(height: 1.4),
            keyboardType: TextInputType.multiline,
            minLines: 4,
            maxLines: 8,
            maxLength: _limit,
          ),
          if (showCount)
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => Text(
                '${value.text.length} / $_limit',
                style: _inter(vh.textMuted, 7.8, FontWeight.w400),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Add file" row. Shows the chosen picture once there is one.
class _AttachRow extends StatelessWidget {
  const _AttachRow({
    required this.title,
    required this.photo,
    required this.onChanged,
    this.subtitle = 'PNG or JPG · up to 10 MB',
  });
  final String title;
  final String subtitle;
  final String? photo;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final picture = photo;
    return _SettingRow(
      icon: Icons.file_upload_outlined,
      title: title,
      subtitle: picture == null ? subtitle : '1 picture attached',
      tag: picture == null
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: VhMediaImage(
                picture,
                width: 30,
                height: 30,
                cacheWidth: 90,
              ),
            ),
      trailing: _ActionText(picture == null ? 'Add file' : 'Remove'),
      onTap: () async {
        if (picture != null) return onChanged(null);
        final photos = await pickPhotos(context);
        if (context.mounted && photos.isNotEmpty) onChanged(photos.first);
      },
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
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
    final vh = context.vh;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: _SettingRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          trailing: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 28,
            height: 16,
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.all(2),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value ? vh.brandBlue : vh.textMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const SizedBox(
              width: 12,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          onTap: () => onChanged(!value),
        ),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.lines,
    this.textColor = _ink,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final Color textColor;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _inter(color, 9.3, FontWeight.w700)),
                const SizedBox(height: 3),
                for (final line in lines)
                  Text(
                    line,
                    style: _inter(textColor, 8.5, FontWeight.w400)
                        .copyWith(height: 1.35),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          gradient: _goldGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: _ButtonLabel(label, color: _ink, icon: icon),
        ),
      ),
    );
  }
}

class _PlainButton extends StatelessWidget {
  const _PlainButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: vh.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: _ButtonLabel(label, color: vh.textSecondary, size: 9.5),
      ),
    );
  }
}

/// Pale blue button.
class _SoftButton extends StatelessWidget {
  const _SoftButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 30,
  });
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgSurfaceBlue,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: _ButtonLabel(
          label,
          color: vh.brandBlue,
          icon: icon,
          size: 9.3,
          height: height,
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(
    this.label, {
    required this.color,
    this.icon,
    this.size = 10.5,
    this.height = 44,
  });
  final String label;
  final Color color;
  final IconData? icon;
  final double size;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon case final symbol?) ...[
            Icon(symbol, size: size + 2.5, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _inter(color, size, FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 30,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(index),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: index == selected ? _bubbleGradient : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: _inter(
                        index == selected ? _white : vh.textSecondary,
                        8.8,
                        index == selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lines with a name on the left and its value on the right.
class _KeyValues extends StatelessWidget {
  const _KeyValues(this.rows);

  /// Name, value and an optional colour for the value.
  final List<(String, String, Color?)> rows;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (final (index, (name, value, color)) in rows.indexed) ...[
          if (index > 0) Divider(height: 1, thickness: 1, color: vh.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: _inter(
                      color ?? vh.textPrimary,
                      8.8,
                      FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionText extends StatelessWidget {
  const _ActionText(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Text(
          label,
          style: _inter(context.vh.brandBlue, 8.8, FontWeight.w700),
        ),
      );
}

class _IconTap extends StatelessWidget {
  const _IconTap({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(icon, size: 16, color: color ?? context.vh.textSecondary),
      );
}

class _FootNote extends StatelessWidget {
  const _FootNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: _inter(context.vh.textMuted, 7.8, FontWeight.w400),
      );
}