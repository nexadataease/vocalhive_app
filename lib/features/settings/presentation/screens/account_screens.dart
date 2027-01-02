// Account pages: GS44 to GS54.
part of 'settings_screens.dart';

// Like the security pages, these work as a preview with sample data while
// nobody is signed in. A signed-in member sees _notReady and nothing changes:
// no email, SMS, export or deletion request is sent from this file yet.

/// A service that can be linked to the account.
enum LinkedService {
  google(
    'Google',
    'ada.vibes@gmail.com · Sign-in and YouTube sharing',
    'Sign in and share to YouTube',
    [Color(0xFFDB4437), Color(0xFFDB4437)],
  ),
  apple(
    'Apple',
    'Use your Apple ID to sign in',
    'Use your Apple ID to sign in',
    [Color(0xFF111827), Color(0xFF111827)],
  ),
  instagram(
    'Instagram',
    '@adavibes · Share posts and reels',
    'Share posts and reels',
    [Color(0xFFF58529), Color(0xFF7B2FBE)],
  ),
  tiktok(
    'TikTok',
    'Share short videos',
    'Share short videos',
    [Color(0xFF111827), Color(0xFF111827)],
  );

  const LinkedService(this.label, this.linkedText, this.text, this.colors);
  final String label;

  /// Sample text while the service is linked.
  final String linkedText;
  final String text;
  final List<Color> colors;
}

class AccountState {
  const AccountState({
    required this.isPreview,
    required this.name,
    required this.handle,
    required this.bio,
    required this.location,
    required this.birthday,
    required this.email,
    required this.phone,
    required this.photo,
    this.pendingEmail,
    this.linked = const {},
    this.syncContacts = false,
    this.exportRequested,
  });

  /// True while nobody is signed in and the pages show sample data.
  final bool isPreview;
  final String name;

  /// With the @. Empty when the server has not sent it.
  final String handle;
  final String bio;
  final String location;
  final String birthday;
  final String email;

  /// Hidden in the middle, for example "+234 ••• ••• 4821".
  final String phone;

  /// Null shows a person icon.
  final String? photo;
  final String? pendingEmail;
  final Set<LinkedService> linked;
  final bool syncContacts;
  final DateTime? exportRequested;

  AccountState copyWith({
    String? name,
    String? handle,
    String? bio,
    String? location,
    String? phone,
    String? photo,
    String? pendingEmail,
    bool clearPendingEmail = false,
    Set<LinkedService>? linked,
    bool? syncContacts,
    DateTime? exportRequested,
  }) =>
      AccountState(
        isPreview: isPreview,
        name: name ?? this.name,
        handle: handle ?? this.handle,
        bio: bio ?? this.bio,
        location: location ?? this.location,
        birthday: birthday,
        email: email,
        phone: phone ?? this.phone,
        photo: photo ?? this.photo,
        pendingEmail:
            clearPendingEmail ? null : pendingEmail ?? this.pendingEmail,
        linked: linked ?? this.linked,
        syncContacts: syncContacts ?? this.syncContacts,
        exportRequested: exportRequested ?? this.exportRequested,
      );
}

final accountProvider =
    NotifierProvider<AccountController, AccountState>(AccountController.new);

class AccountController extends Notifier<AccountState> {
  @override
  AccountState build() {
    final member = ref.watch(currentMemberProvider);
    if (member != null) {
      return AccountState(
        isPreview: false,
        name: member.fullName,
        handle: '',
        bio: '',
        location: '',
        birthday: '',
        email: member.email,
        phone: '',
        photo: null,
      );
    }
    return const AccountState(
      isPreview: true,
      name: _profileName,
      handle: _profileHandle,
      bio: 'Singer | Music Creator | Entertainer',
      location: 'Lagos, Nigeria',
      birthday: '12 May 1998',
      email: 'ada@vocalhive.example',
      phone: _samplePhone,
      photo: _profilePhoto,
      linked: {LinkedService.google, LinkedService.instagram},
    );
  }

  /// Saves [next]. False, with nothing changed, for a signed-in member.
  /// Call the server here when its account endpoints exist.
  bool save(AccountState next) {
    if (!state.isPreview) return false;
    state = next;
    return true;
  }
}

String _orNotSet(String value) => value.isEmpty ? 'Not set' : value;

/// "+2348025550142" -> "+234 ••• ••• 0142".
String _maskedPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.length < 9) return phone;
  return '${digits.substring(0, 4)} ••• ••• '
      '${digits.substring(digits.length - 4)}';
}

// GS44 · Account Management (390 x 844).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final account = ref.watch(accountProvider);
    void open(String code) => _openScreen(context, code);
    final others = LinkedService.values.length - account.linked.length;

    return _SettingsPage(
      title: 'Account Management',
      subtitle: 'Your account, contact details and data',
      children: [
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
          child: Row(
            children: [
              _RingPhoto(size: 50, ring: 4, gap: 2, photo: account.photo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(vh.textPrimary, 11.5, FontWeight.w700),
                          ),
                        ),
                        if (account.isPreview) ...[
                          const SizedBox(width: 7),
                          Icon(
                            Icons.check_circle,
                            size: 12,
                            color: vh.brandBlue,
                          ),
                        ],
                      ],
                    ),
                    if (account.handle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        account.handle,
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      [
                        account.email,
                        if (account.phone.isNotEmpty) account.phone,
                      ].join(' · '),
                      style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _SectionTitle('Account details'),
        _RowGroup([
          _SettingRow(
            icon: Icons.edit_outlined,
            title: 'Edit Account Information',
            subtitle: 'Name, username, bio, photo, location',
            onTap: () => open('GS45'),
          ),
          _SettingRow(
            icon: Icons.mail_outline_rounded,
            title: 'Change Email Address',
            subtitle: account.pendingEmail == null
                ? account.email
                : '${account.email} · change pending',
            onTap: () => open('GS46'),
          ),
          _SettingRow(
            icon: CupertinoIcons.device_phone_portrait,
            title: 'Change Phone Number',
            subtitle: account.phone.isEmpty
                ? 'Used for codes and recovery'
                : '${account.phone} · Verified',
            onTap: () => open('GS47'),
          ),
          _SettingRow(
            icon: Icons.link_rounded,
            title: 'Connected Accounts',
            subtitle: account.isPreview
                ? '${account.linked.length} connected · $others more available'
                : 'Google, Apple, Instagram and TikTok',
            onTap: () => open('GS48'),
          ),
        ]),
        const _SectionTitle('Your data'),
        _RowGroup([
          _SettingRow(
            icon: Icons.file_download_outlined,
            title: 'Download My Data',
            subtitle: account.exportRequested == null
                ? 'Request a copy of your Vocalhive data'
                : 'Your export is being prepared',
            onTap: () =>
                open(account.exportRequested == null ? 'GS49' : 'GS50'),
          ),
        ]),
        const _SectionTitle('Account status'),
        _RowGroup([
          _SettingRow(
            icon: Icons.lock_open_rounded,
            title: 'Deactivate Account',
            subtitle: 'Hide your profile temporarily',
            value: 'Temporary',
            valueColor: vh.textSecondary,
            onTap: () => open('GS51'),
          ),
          _SettingRow(
            icon: Icons.delete_outline_rounded,
            title: 'Permanently Delete Account',
            subtitle: 'Remove your account and data',
            danger: true,
            onTap: () => open('GS53'),
          ),
        ]),
        const SizedBox(height: 10),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _draft,
          background: _paleOrange,
          title: 'Temporary or permanent?',
          lines: [
            'Deactivation is reversible. Deletion is permanent after 30 days.',
          ],
        ),
      ],
    );
  }
}

// GS45 · Edit Account Information (390 x 844).
class EditAccountScreen extends ConsumerStatefulWidget {
  const EditAccountScreen({super.key});

  @override
  ConsumerState<EditAccountScreen> createState() => _EditAccountScreenState();
}

class _EditAccountScreenState extends ConsumerState<EditAccountScreen> {
  static const _bioLimit = 160;

  late final _before = ref.read(accountProvider);
  late final _name = TextEditingController(text: _before.name);
  late final _username = TextEditingController(text: _before.handle);
  late final _bio = TextEditingController(text: _before.bio);
  late final _location = TextEditingController(text: _before.location);
  String? _photo;

  /// Letters, numbers, dots and underscores; the @ is optional while typing.
  static final _validUsername = RegExp(r'^@?[A-Za-z0-9_.]{3,20}$');

  @override
  void dispose() {
    for (final field in [_name, _username, _bio, _location]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final photos = await pickPhotos(context);
    if (!mounted || photos.isEmpty) return;
    setState(() => _photo = photos.first);
  }

  void _save() {
    final name = _name.text.trim();
    final username = _username.text.trim();
    if (name.isEmpty) return _notice(context, 'Enter your display name.');
    if (!_validUsername.hasMatch(username)) {
      return _notice(
        context,
        'A username needs 3 to 20 letters, numbers, dots or underscores.',
      );
    }
    final done = ref.read(accountProvider.notifier).save(
          ref.read(accountProvider).copyWith(
                name: name,
                handle: username.startsWith('@') ? username : '@$username',
                bio: _bio.text.trim(),
                location: _location.text.trim(),
                photo: _photo,
              ),
        );
    if (!_checkDone(context, done)) return;
    _notice(context, 'Your account information was saved.');
    context.canPop() ? context.pop() : context.go(Routes.settingsAccount);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Edit Account Information',
      subtitle: 'Update how your profile appears',
      action: TextButton(
        onPressed: _save,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(48, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const _ActionText('Save'),
      ),
      children: [
        Center(
          child: Semantics(
            button: true,
            label: 'Change photo',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _changePhoto,
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    SizedBox(
                      width: 86,
                      height: 86,
                      child: Stack(
                        children: [
                          _RingPhoto(
                            size: 84,
                            ring: 5,
                            gap: 3,
                            photo: _photo ?? _before.photo,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: _bubbleGradient,
                                border: Border.all(color: vh.bgBase, width: 2),
                              ),
                              child: const Icon(
                                Icons.photo_camera,
                                size: 12,
                                color: _white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    const _ActionText('Change photo'),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _EntryField(
          label: 'Display Name',
          icon: Icons.person,
          controller: _name,
          hint: 'Your name',
          maxLength: 40,
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: _username,
          builder: (context, _) => _EntryField(
            label: 'Username',
            icon: Icons.edit_outlined,
            controller: _username,
            hint: '@username',
            maxLength: 21,
            keyboardType: TextInputType.visiblePassword,
            trailing: _validUsername.hasMatch(_username.text.trim())
                ? Icon(Icons.check_rounded, size: 16, color: vh.textSecondary)
                : null,
          ),
        ),
        const _FieldHelp('Username can be changed once every 30 days.'),
        const _FieldLabel('Bio'),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 7),
          decoration: BoxDecoration(
            color: vh.bgBase,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: vh.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _PlainTextField(
                controller: _bio,
                hint: 'Tell people about your music',
                style: _inter(vh.textPrimary, 9.5, FontWeight.w400)
                    .copyWith(height: 1.4),
                keyboardType: TextInputType.multiline,
                minLines: 2,
                maxLines: 5,
                maxLength: _bioLimit,
              ),
              ValueListenableBuilder(
                valueListenable: _bio,
                builder: (context, value, _) => Text(
                  '${value.text.length} / $_bioLimit',
                  style: _inter(vh.textMuted, 7.8, FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _EntryField(
          label: 'Location',
          icon: Icons.language_rounded,
          controller: _location,
          hint: 'City, country',
          maxLength: 60,
        ),
        const SizedBox(height: 10),
        _FieldCard(
          label: 'Date of birth',
          value: _before.birthday.isEmpty
              ? 'Not available'
              : '${_before.birthday} · locked',
          locked: true,
          trailing: Icon(Icons.lock, size: 14, color: vh.textMuted),
        ),
        const SizedBox(height: 16),
        _BlueNote(
          title: 'Public profile',
          lines: const [
            'Your name, username, bio and photo are visible to everyone.',
          ],
        ),
        const SizedBox(height: 40),
        _GoldButton(
          label: 'Save Changes',
          icon: Icons.check_rounded,
          onPressed: _save,
        ),
      ],
    );
  }
}

// GS46 · Change Email Address (390 x 844).
class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  static final _validEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _send() {
    final email = _email.text.trim();
    final account = ref.read(accountProvider);
    if (!_validEmail.hasMatch(email)) {
      return _notice(context, 'Enter a valid new email address.');
    }
    if (email.toLowerCase() == account.email.toLowerCase()) {
      return _notice(context, 'That is already your email address.');
    }
    if (_password.text.isEmpty) {
      return _notice(context, 'Enter your password to confirm it is you.');
    }
    final done = ref
        .read(accountProvider.notifier)
        .save(account.copyWith(pendingEmail: email));
    if (!_checkDone(context, done)) return;
    FocusScope.of(context).unfocus();
    _password.clear();
    _notice(context, 'Preview only. No email was sent.');
  }

  void _cancelPending() {
    final account = ref.read(accountProvider);
    final done = ref
        .read(accountProvider.notifier)
        .save(account.copyWith(clearPendingEmail: true));
    _checkDone(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final account = ref.watch(accountProvider);
    final pending = account.pendingEmail;

    return _SettingsPage(
      title: 'Change Email Address',
      subtitle: 'We send a verification link to the new address',
      children: [
        _StepBar(
          step: pending == null ? 1 : 2,
          of: 3,
          name: pending == null ? 'Confirm new email' : 'Open the link',
        ),
        _CurrentValue(
          icon: Icons.mail_outline_rounded,
          label: 'Current email address',
          value: account.email,
          verified: account.isPreview,
        ),
        const SizedBox(height: 14),
        _EntryField(
          label: 'New email address',
          icon: Icons.mail_outline_rounded,
          controller: _email,
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const _FieldHelp('We send a verification link to this address.'),
        const SizedBox(height: 16),
        _PasswordField(
          label: 'Verify with password',
          hint: 'Enter your password',
          controller: _password,
          autofill: AutofillHints.password,
        ),
        const SizedBox(height: 14),
        _BlueNote(
          title: 'What happens next',
          lines: const [
            '1. We email a verification link to the new address.',
            '2. Open the link on any device to confirm the change.',
          ],
        ),
        if (pending != null) ...[
          const SizedBox(height: 14),
          _PendingEmail(email: pending, onCancel: _cancelPending),
        ],
        const SizedBox(height: 14),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Your email is used for sign-in',
          lines: const [
            'Receipts and security alerts are also sent to your verified email.',
          ],
        ),
        const SizedBox(height: 40),
        _GoldButton(
          label: 'Send Verification Link',
          icon: CupertinoIcons.paperplane_fill,
          onPressed: _send,
        ),
      ],
    );
  }
}

class _PendingEmail extends StatelessWidget {
  const _PendingEmail({required this.email, required this.onCancel});
  final String email;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: vh.bgBase,
          border: Border(
            left: const BorderSide(color: _amber, width: 4),
            top: BorderSide(color: vh.border),
            right: BorderSide(color: vh.border),
            bottom: BorderSide(color: vh.border),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(10, 9, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pending email change',
                        style: _inter(vh.textPrimary, 9.5, FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$email · Expires in 24 hours',
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const _Tag('PENDING', _draft, _paleOrange),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Old email stays active until you verify the new one.',
                    style: _inter(vh.textMuted, 8, FontWeight.w400),
                  ),
                ),
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.only(left: 8),
                    minimumSize: const Size(44, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const _ActionText('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// GS47 · Change Phone Number (390 x 844).
class ChangePhoneScreen extends ConsumerStatefulWidget {
  const ChangePhoneScreen({super.key});

  @override
  ConsumerState<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends ConsumerState<ChangePhoneScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();

  /// The number the code went to. Null until a code is sent.
  String? _sentTo;
  DateTime? _expires;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _sendCode() {
    final phone = _phone.text.trim();
    final digits = phone.replaceAll(RegExp('[^0-9]'), '');
    if (!phone.startsWith('+') || digits.length < 10 || digits.length > 15) {
      return _notice(
        context,
        'Enter the full number with its country code, like +234 802 555 0142.',
      );
    }
    // A real code must come from the server by SMS.
    final account = ref.read(accountProvider);
    if (!_checkDone(context, account.isPreview)) return;
    setState(() {
      _sentTo = phone;
      _expires = DateTime.now().add(const Duration(minutes: 10));
      _code.clear();
    });
    _notice(context, 'Preview only. No SMS was sent, so any 6 digits work.');
  }

  void _verify() {
    final phone = _sentTo;
    final expires = _expires;
    if (phone == null || expires == null) return _sendCode();
    if (_phone.text.trim() != phone) {
      return _notice(context, 'You changed the number. Send a new code.');
    }
    if (DateTime.now().isAfter(expires)) {
      return _notice(context, 'This code has expired. Send a new one.');
    }
    if (_code.text.length < 6) {
      return _notice(context, 'Enter all 6 digits of the code.');
    }
    final done = ref.read(accountProvider.notifier).save(
          ref.read(accountProvider).copyWith(phone: _maskedPhone(phone)),
        );
    if (!_checkDone(context, done)) return;
    _notice(context, 'Your phone number was updated.');
    context.canPop() ? context.pop() : context.go(Routes.settingsAccount);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final account = ref.watch(accountProvider);
    final sentTo = _sentTo;
    final expires = _expires;

    return _SettingsPage(
      title: 'Change Phone Number',
      subtitle: 'We send a 6-digit code by SMS',
      children: [
        _StepBar(
          step: sentTo == null ? 1 : 2,
          of: 2,
          name: sentTo == null ? 'Enter new number' : 'Verify new number',
        ),
        _CurrentValue(
          icon: CupertinoIcons.device_phone_portrait,
          label: 'Current phone number',
          value: _orNotSet(account.phone),
          verified: account.phone.isNotEmpty,
        ),
        const SizedBox(height: 14),
        _EntryField(
          label: 'New phone number',
          icon: CupertinoIcons.device_phone_portrait,
          controller: _phone,
          hint: '+234 802 555 0142',
          keyboardType: TextInputType.phone,
        ),
        const _FieldHelp('Use a number that can receive SMS.'),
        if (sentTo != null && expires != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const _FieldLabel('Enter 6-digit code'),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Sent to $sentTo',
                  textAlign: TextAlign.end,
                  style: _inter(vh.brandBlue, 8.5, FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          _CodeBoxes(controller: _code, onDone: _verify),
          const SizedBox(height: 4),
          Row(
            children: [
              // A new key restarts the clock after Resend.
              Expanded(child: _ExpiryClock(expires, key: ValueKey(expires))),
              TextButton(
                onPressed: _sendCode,
                child: const _ActionText('Resend code'),
              ),
            ],
          ),
        ] else
          const SizedBox(height: 14),
        const _InfoNote(
          icon: Icons.lock,
          color: _draft,
          background: _paleOrange,
          title: 'Never share this code',
          lines: ['Vocalhive staff will never ask for your SMS code.'],
        ),
        const SizedBox(height: 10),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Old number stays active',
          lines: const ['It is replaced only after the new number is verified.'],
        ),
        const SizedBox(height: 50),
        sentTo == null
            ? _GoldButton(
                label: 'Send Code',
                icon: CupertinoIcons.paperplane_fill,
                onPressed: _sendCode,
              )
            : _GoldButton(
                label: 'Verify & Update Number',
                icon: Icons.check_rounded,
                onPressed: _verify,
              ),
      ],
    );
  }
}

/// Counts down until a code stops working.
class _ExpiryClock extends StatefulWidget {
  const _ExpiryClock(this.until, {super.key});
  final DateTime until;

  @override
  State<_ExpiryClock> createState() => _ExpiryClockState();
}

class _ExpiryClockState extends State<_ExpiryClock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (DateTime.now().isAfter(widget.until)) timer.cancel();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final left = widget.until.difference(DateTime.now()).inSeconds;
    return Row(
      children: [
        Icon(CupertinoIcons.clock, size: 11, color: vh.textSecondary),
        const SizedBox(width: 5),
        Text(
          left <= 0
              ? 'Code expired'
              : 'Code expires in ${_two(left ~/ 60)}:${_two(left % 60)}',
          style: _inter(
            left <= 0 ? _red : vh.textSecondary,
            8.5,
            FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

// GS48 · Connected Accounts (390 x 844).
class ConnectedAccountsScreen extends ConsumerWidget {
  const ConnectedAccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    void save(AccountState next) =>
        _checkDone(context, ref.read(accountProvider.notifier).save(next));

    return _SettingsPage(
      title: 'Connected Accounts',
      subtitle: 'Sign in faster and share to other apps',
      children: [
        for (final service in LinkedService.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ServiceCard(
              service: service,
              linked: account.linked.contains(service),
              onChanged: (on) => save(
                account.copyWith(
                  linked: {
                    for (final other in LinkedService.values)
                      if (other == service ? on : account.linked.contains(other))
                        other,
                  },
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        _BlueNote(
          title: 'Switches show each connection state',
          lines: const [
            'ON means connected. OFF means not connected.',
            'Switching off removes sign-in and sharing access only. Your '
                'account, posts and wallet stay active.',
          ],
        ),
        const SizedBox(height: 12),
        _RowGroup([
          _OnOffRow(
            icon: Icons.people,
            title: 'Sync Contacts',
            subtitle: 'Find friends from your contact list',
            value: account.syncContacts,
            onChanged: (on) => save(account.copyWith(syncContacts: on)),
          ),
        ]),
        if (account.isPreview) ...[
          const SizedBox(height: 14),
          const _FootNote('Sample data. No other app is connected yet.'),
        ],
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.linked,
    required this.onChanged,
  });
  final LinkedService service;
  final bool linked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 11, 15, 11),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: service.colors,
              ),
            ),
            child: Text(
              service.label[0],
              style: _inter(_white, 13.5, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.label,
                  style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  linked ? service.linkedText : service.text,
                  style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                ),
                const SizedBox(height: 5),
                linked
                    ? const _Tag('✓  CONNECTED', _online, _paleGreen)
                    : _Tag('NOT CONNECTED', vh.textSecondary, vh.bgSurface),
              ],
            ),
          ),
          _LabelledSwitch(
            value: linked,
            label: '${service.label} connection',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// GS49 · Download My Data (390 x 844).
class DownloadDataScreen extends ConsumerStatefulWidget {
  const DownloadDataScreen({super.key});

  @override
  ConsumerState<DownloadDataScreen> createState() => _DownloadDataScreenState();
}

class _DownloadDataScreenState extends ConsumerState<DownloadDataScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _request() {
    if (_password.text.isEmpty) {
      return _notice(context, 'Enter your password to confirm it is you.');
    }
    final done = ref.read(accountProvider.notifier).save(
          ref.read(accountProvider).copyWith(exportRequested: DateTime.now()),
        );
    if (!_checkDone(context, done)) return;
    context.pushReplacement('/settings/screen/GS50');
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Download My Data',
      subtitle: 'Request a copy of your Vocalhive data',
      children: [
        const _BlueHero(
          icon: Icons.file_download_outlined,
          title: 'Your data export',
          message:
              'We prepare a secure ZIP file and notify you when it is ready.',
        ),
        const SizedBox(height: 4),
        const _SectionTitle("What's included"),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 1),
          child: Column(
            children: [
              for (final item in const [
                'Profile info (name, username, email, phone)',
                'Posts, comments and messages',
                'Music, Vocal Studio projects and videos',
                'Wallet, V-Coin and transaction records',
                'Contest entries and votes',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.check_rounded, size: 12, color: _online),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item,
                          style: _inter(vh.textPrimary, 8.8, FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const _SectionTitle('Delivery & format'),
        _RowGroup([
          _SettingRow(
            icon: Icons.folder,
            title: 'Format',
            subtitle: 'Documents, media list and records',
            value: 'ZIP archive',
            valueColor: vh.textSecondary,
            trailing: const SizedBox(width: 6),
            onTap: () => _notice(context, 'Exports are always a ZIP file.'),
          ),
          _SettingRow(
            icon: Icons.mail_outline_rounded,
            title: 'Delivery',
            subtitle: 'We email you a secure download link',
            value: 'Private link',
            valueColor: vh.textSecondary,
            trailing: const SizedBox(width: 6),
            onTap: () => _notice(
              context,
              'The link goes to your account email address.',
            ),
          ),
        ]),
        const SizedBox(height: 16),
        _PasswordField(
          label: 'Confirm your password',
          hint: 'Enter your password',
          controller: _password,
          autofill: AutofillHints.password,
        ),
        const _FieldHelp('We verify it is you before creating the export.'),
        const SizedBox(height: 14),
        _BlueNote(
          title: 'Processing time',
          lines: const [
            'Requests are processed within 30 days. The link expires after 7 '
                'days.',
            'We notify you by email and in-app notification.',
          ],
        ),
        const SizedBox(height: 30),
        _GoldButton(
          label: 'Request Data Export',
          icon: Icons.file_download_outlined,
          onPressed: _request,
        ),
      ],
    );
  }
}

// GS50 · My Data Export (390 x 844). Before a request, the preview shows the
// ready, preparing and expired cards together, as in the design.
class DataExportScreen extends ConsumerWidget {
  const DataExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final account = ref.watch(accountProvider);
    final requested = account.exportRequested;
    final showAll = account.isPreview && requested == null;
    final when = requested == null
        ? '23 Dec 2026 · 14:32'
        : '${_dateText(requested)} · ${_timeText(requested)}';
    void again() => context.pushReplacement('/settings/screen/GS49');

    if (!account.isPreview) {
      return _SettingsPage(
        title: 'My Data Export',
        subtitle: 'Requested, ready and expired exports',
        children: [
          _StateCard(
            icon: CupertinoIcons.tray,
            iconColor: vh.textSecondary,
            iconBackground: vh.bgSurface,
            title: 'No exports yet',
            message: 'When you request your data, it appears here.',
            button: _SoftButton(label: 'Request My Data', onPressed: again),
            buttonWidth: 154,
          ),
        ],
      );
    }

    return _SettingsPage(
      title: 'My Data Export',
      subtitle: showAll
          ? 'Requested, ready and expired states'
          : 'Requested $when',
      children: [
        if (showAll) ...[
          _GreenCard(
            icon: Icons.file_download_outlined,
            title: 'Your data is ready',
            message: 'vocalhive-data-ada.zip · 148 MB',
            tag: 'READY',
            child: Row(
              children: [
                SizedBox(
                  width: 150,
                  child: _BlueButton(
                    label: 'Download ZIP',
                    icon: Icons.file_download_outlined,
                    onPressed: () => _notice(
                      context,
                      'This is sample data. There is no file to download.',
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Expires in 6 days',
                    style: _inter(_draft, 8.5, FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),
          child: Column(
            children: [
              Row(
                children: [
                  const _RoundIcon(
                    CupertinoIcons.clock,
                    size: 38,
                    color: _orange,
                    background: _paleOrange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preparing your export',
                          style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Requested $when · Status updates by email',
                          style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const _Tag('IN PROGRESS', _draft, _paleOrange),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: 0.35,
                  minHeight: 5,
                  color: _amber,
                  backgroundColor: vh.border,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const _SectionTitle('Status timeline'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 4),
          child: _Timeline(
            current: showAll ? 2 : 1,
            steps: [
              ('Request received', when),
              ('Preparing export', 'Usually within 30 days'),
              ('Ready to download', 'Link valid for 7 days'),
            ],
          ),
        ),
        if (showAll) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            decoration: BoxDecoration(
              color: _paleRed,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF6C9C9)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_rounded, size: 18, color: _red),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download link expired',
                        style: _inter(_red, 10, FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Links stay active for 7 days. Request a new export.',
                        style: _inter(_ink, 8.5, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 92,
                  child: _SoftButton(label: 'Request Again', onPressed: again),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Keep your link private',
          lines: const [
            'Exports are tied to your account. Never share your download link.',
          ],
        ),
      ],
    );
  }
}

/// Steps joined by a line. Steps before [current] are ticked.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps, required this.current});

  /// Name and details of each step.
  final List<(String, String)> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (final (index, (name, details)) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    if (index < current)
                      const _RoundIcon(
                        Icons.check_rounded,
                        size: 16,
                        iconSize: 10,
                        color: _white,
                        background: _green,
                      )
                    else
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: index == current ? _white : vh.bgSurface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: index == current ? vh.brandBlue : vh.border,
                            width: index == current ? 5 : 2,
                          ),
                        ),
                      ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: index < current ? _online : vh.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: _inter(vh.textPrimary, 9.5, FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details,
                          style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index == current)
                  Text(
                    'Step ${index + 1}',
                    style: _inter(vh.brandBlue, 8.3, FontWeight.w600),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// GS51 · Deactivate Account (390 x 844).
class DeactivateScreen extends ConsumerStatefulWidget {
  const DeactivateScreen({super.key});

  @override
  ConsumerState<DeactivateScreen> createState() => _DeactivateScreenState();
}

class _DeactivateScreenState extends ConsumerState<DeactivateScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _deactivate() async {
    if (_password.text.isEmpty) {
      return _notice(context, 'Enter your password to confirm it is you.');
    }
    final sure = await _confirmSheet(
      context,
      icon: Icons.lock_open_rounded,
      title: 'Deactivate your account?',
      message: 'Your profile is hidden until you sign in again.',
      action: 'Deactivate',
    );
    if (!sure || !mounted) return;
    // Ask the server to deactivate the account here, then sign out.
    if (!_checkDone(context, ref.read(accountProvider).isPreview)) return;
    context.pushReplacement('/settings/screen/GS52');
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Deactivate Account',
      subtitle: 'Temporarily hide your account',
      children: [
        const _InfoNote(
          icon: Icons.lock_open_rounded,
          color: _draft,
          background: _paleOrange,
          title: 'This is temporary',
          lines: [
            'Your profile is hidden until you sign back in. Nothing is deleted '
                'while your account is deactivated.',
          ],
        ),
        const SizedBox(height: 6),
        const _SectionTitle('What happens when you deactivate'),
        const _CheckList([
          'Your profile is hidden from other users',
          'Your posts, reels and music are not shown',
          'Messages and chats stay saved',
          'Wallet balance and V-Coins stay safe',
          'Followers cannot see new activity',
        ]),
        const SizedBox(height: 14),
        _InfoNote(
          icon: Icons.sync_rounded,
          color: vh.brandBlue,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Reactivate any time',
          lines: const [
            'Sign in with your email and password to bring your profile back.',
          ],
        ),
        const SizedBox(height: 14),
        _PasswordField(
          label: 'Confirm with password',
          hint: 'Enter your password',
          controller: _password,
          autofill: AutofillHints.password,
        ),
        const _FieldHelp('We verify it is you before deactivating.'),
        const SizedBox(height: 12),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Want to remove your data?',
          lines: const [
            'Use Permanently Delete Account instead. Deactivation does not '
                'delete data.',
          ],
        ),
        const SizedBox(height: 30),
        _GoldButton(
          label: 'Deactivate My Account',
          icon: Icons.lock_open_rounded,
          onPressed: _deactivate,
        ),
        const SizedBox(height: 8),
        _PlainButton(
          label: 'Cancel',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(Routes.settingsAccount),
        ),
        const SizedBox(height: 14),
        const _FootNote('You are signed out on all devices after '
            'deactivation.'),
      ],
    );
  }
}

// GS52 · Reactivating Your Account (390 x 844).
class ReactivateScreen extends StatelessWidget {
  const ReactivateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Reactivating Your Account',
      subtitle: 'Welcome back · restore your profile',
      children: [
        const _BlueHero(
          icon: Icons.sync_rounded,
          title: 'Welcome back',
          message: 'Sign in to reactivate your account and restore your '
              'profile.',
          large: true,
        ),
        const SizedBox(height: 4),
        const _SectionTitle('What comes back'),
        const _CheckList([
          'Your profile, photo and bio',
          'Posts, reels, music and videos',
          'Followers, following and messages',
          'Wallet balance, V-Coins and history',
          'Studio projects and contest entries',
        ]),
        const SizedBox(height: 4),
        const _SectionTitle('How to reactivate'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 2),
          child: Column(
            children: [
              for (final (index, text) in const [
                'Open Log In and enter your email and password.',
                'Complete verification if 2FA is on.',
                'Your profile is restored right away.',
              ].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: vh.bgSurfaceBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          textScaler: TextScaler.noScaling,
                          style: _inter(vh.brandBlue, 8, FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          text,
                          style: _inter(vh.textPrimary, 8.8, FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _draft,
          background: _paleOrange,
          title: 'Deletion is different',
          lines: [
            'If your account is in the 30-day deletion period, signing in can '
                'cancel the request.',
            'After the period ends the account cannot be restored.',
          ],
        ),
        const SizedBox(height: 26),
        _GoldButton(
          label: 'Go to Log In',
          icon: Icons.login_rounded,
          onPressed: () => context.go(Routes.login),
        ),
        const SizedBox(height: 8),
        _PlainButton(
          label: 'Back to Settings',
          onPressed: () => context.go(Routes.settings),
        ),
      ],
    );
  }
}

// GS53 · Delete Account, warning (390 x 844).
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  var _understood = false;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _SettingsPage(
      title: 'Delete Account',
      subtitle: 'Permanently delete your account',
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 13, 14, 18),
          decoration: BoxDecoration(
            color: _paleRed,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF6C9C9)),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 44,
                height: 48,
                child: Icon(
                  Icons.delete_outline_rounded,
                  size: 25,
                  color: _red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Permanently delete your account?',
                      style: _inter(_red, 12, FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'This cannot be undone. Your account enters a 30-day '
                      'deletion period, then it is permanently removed.',
                      style: _inter(_ink, 8.8, FontWeight.w400)
                          .copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const _SectionTitle('What will be deleted'),
        const _CheckList(
          [
            'Profile info, photo and bio',
            'Posts, reels, music and videos',
            'Messages and chats',
            'Followers, following and connections',
            'Studio projects and vocal models',
            'Contest entries and votes',
          ],
          removed: true,
        ),
        const SizedBox(height: 8),
        _ConsentRow(
          text: 'I understand that my account and data will be permanently '
              'removed after the 30-day period.',
          value: _understood,
          onChanged: (value) => setState(() => _understood = value),
        ),
        const SizedBox(height: 6),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _draft,
          background: _paleOrange,
          title: 'Some records are kept',
          lines: [
            'Wallet and transaction records may be kept where financial law '
                'requires.',
            'Open the next screen for full details.',
          ],
        ),
        const SizedBox(height: 50),
        _RedButton(
          label: 'Continue',
          enabled: _understood,
          onPressed: () => _understood
              ? _openScreen(context, 'GS54')
              : _notice(context, 'Tick the box first to continue.'),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => context.pushReplacement('/settings/screen/GS51'),
            child: Text(
              'Deactivate instead',
              style: _inter(vh.brandBlue, 9, FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

// GS54 · Before You Delete (390 x 844).
class BeforeDeleteScreen extends StatefulWidget {
  const BeforeDeleteScreen({super.key});

  @override
  State<BeforeDeleteScreen> createState() => _BeforeDeleteScreenState();
}

class _BeforeDeleteScreenState extends State<BeforeDeleteScreen> {
  var _read = false;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    const deleted = _Tag('DELETED', _red, _paleRed);
    const retained = _Tag('RETAINED', _draft, _paleOrange);
    final check = _Tag('CHECK', vh.brandBlue, vh.bgSurfaceBlue);

    return _SettingsPage(
      title: 'Before You Delete',
      subtitle: 'What happens to your data and records',
      children: [
        for (final (icon, title, details, tag) in [
          (
            Icons.person,
            'Profile, posts, music and videos',
            'Removed permanently at the end of the 30-day period.',
            deleted,
          ),
          (
            Icons.sms,
            'Messages',
            'Removed from your inbox. Copies saved by other users are not '
                'controlled by Vocalhive.',
            deleted,
          ),
          (
            Icons.account_balance_wallet_rounded,
            'Wallet and transaction records',
            'Kept where financial or tax rules require them, for the period '
                'the law sets.',
            retained,
          ),
          (
            Icons.toll_rounded,
            'Pending transactions & creator earnings',
            'Withdraw or resolve pending balances before you continue. '
                'Unclaimed balances follow policy.',
            check,
          ),
          (
            Icons.outlined_flag_rounded,
            'Reports and legal holds',
            'Content under a report, dispute or legal hold may be kept until '
                'the matter closes.',
            retained,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Panel(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RoundIcon(
                    icon,
                    size: 34,
                    color: vh.textSecondary,
                    background: vh.bgSurface,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: _inter(vh.textPrimary, 10, FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          details,
                          style: _inter(vh.textSecondary, 8.5, FontWeight.w400)
                              .copyWith(height: 1.35),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  tag,
                ],
              ),
            ),
          ),
        const SizedBox(height: 2),
        const _InfoNote(
          icon: CupertinoIcons.doc_text,
          color: _draft,
          background: _paleOrange,
          title: 'Draft retention summary',
          lines: [
            'Final retention periods follow Vocalhive policy and applicable '
                'law.',
          ],
        ),
        const SizedBox(height: 8),
        _ConsentRow(
          text: 'I have read and understand how deletion affects my data.',
          value: _read,
          onChanged: (value) => setState(() => _read = value),
        ),
        const SizedBox(height: 16),
        _RedButton(
          label: 'Continue to Reason',
          enabled: _read,
          // GS55 is not built yet, so nothing can be deleted from here.
          onPressed: () => _read
              ? _openScreen(context, 'GS55')
              : _notice(context, 'Tick the box first to continue.'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Shared parts

/// "Step 1 of 3" with its bar.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.of, required this.name});
  final int step;
  final int of;
  final String name;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Step $step of $of',
                  style: _inter(vh.brandBlue, 8.5, FontWeight.w700),
                ),
              ),
              Text(name, style: _inter(vh.textSecondary, 8.5, FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: step / of,
              minHeight: 5,
              color: _amber,
              backgroundColor: vh.border,
            ),
          ),
        ],
      ),
    );
  }
}

/// The email or phone number in use now.
class _CurrentValue extends StatelessWidget {
  const _CurrentValue({
    required this.icon,
    required this.label,
    required this.value,
    required this.verified,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _Panel(
      padding: const EdgeInsets.fromLTRB(10, 9, 12, 10),
      child: Row(
        children: [
          _RoundIcon(
            icon,
            size: 30,
            color: vh.brandBlue,
            background: vh.bgSurfaceBlue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: _inter(vh.textSecondary, 7.8, FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: _inter(vh.textPrimary, 10, FontWeight.w700),
                ),
              ],
            ),
          ),
          if (verified) const _Tag('✓  VERIFIED', _online, _paleGreen),
        ],
      ),
    );
  }
}

/// Field card whose edge turns blue while the person types in it.
class _EntryField extends StatefulWidget {
  const _EntryField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLength,
    this.trailing,
  });
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int? maxLength;
  final Widget? trailing;

  @override
  State<_EntryField> createState() => _EntryFieldState();
}

class _EntryFieldState extends State<_EntryField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final active = _focus.hasFocus;
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(11, 6, 12, 6),
        decoration: BoxDecoration(
          color: vh.bgBase,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? vh.brandBlue : vh.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              size: 16,
              color: active ? vh.brandBlue : vh.textSecondary,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: _inter(vh.textSecondary, 7.8, FontWeight.w500),
                  ),
                  const SizedBox(height: 3),
                  _PlainTextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    hint: widget.hint,
                    style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                    keyboardType: widget.keyboardType,
                    maxLength: widget.maxLength,
                  ),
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
    );
  }
}

/// Small grey line under a field.
class _FieldHelp extends StatelessWidget {
  const _FieldHelp(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          text,
          style: _inter(context.vh.textSecondary, 8.5, FontWeight.w400),
        ),
      );
}

/// Blue banner at the top of a page.
class _BlueHero extends StatelessWidget {
  const _BlueHero({
    required this.icon,
    required this.title,
    required this.message,
    this.large = false,
  });
  final IconData icon;
  final String title;
  final String message;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: large ? 84 : 72),
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF3F70F5), Color(0xFF1D3FA8)],
        ),
      ),
      child: Row(
        children: [
          _RoundIcon(
            icon,
            size: large ? 52 : 44,
            color: _white,
            background: _white.withValues(alpha: 0.18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _inter(_white, large ? 13.5 : 11.5, FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: _inter(
                    _white.withValues(alpha: 0.92),
                    8.7,
                    FontWeight.w400,
                  ).copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card with a green tick, or a red cross, before each line.
class _CheckList extends StatelessWidget {
  const _CheckList(this.items, {this.removed = false});
  final List<String> items;
  final bool removed;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.fromLTRB(14, 13, 12, 2),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                children: [
                  _RoundIcon(
                    removed ? Icons.close_rounded : Icons.check_rounded,
                    size: 15,
                    iconSize: 9,
                    color: removed ? _red : _online,
                    background: removed ? _paleRed : _paleGreen,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      item,
                      style:
                          _inter(context.vh.textPrimary, 8.8, FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Box to tick before something serious.
class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.text,
    required this.value,
    required this.onChanged,
  });
  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return MergeSemantics(
      child: Semantics(
        checked: value,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: value ? vh.brandBlue : vh.bgBase,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: value ? vh.brandBlue : vh.textMuted,
                    ),
                  ),
                  child: value
                      ? const Icon(Icons.check_rounded, size: 12, color: _white)
                      : null,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    text,
                    style: _inter(vh.textPrimary, 8.8, FontWeight.w400)
                        .copyWith(height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Solid red button. Paler until [enabled].
class _RedButton extends StatelessWidget {
  const _RedButton({
    required this.label,
    required this.onPressed,
    required this.enabled,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: const Color(0xFFE11D48),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: _ButtonLabel(
            label,
            color: _white,
            icon: Icons.chevron_right_rounded,
          ),
        ),
      ),
    );
  }
}

class _BlueButton extends StatelessWidget {
  const _BlueButton({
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
          gradient: _bubbleGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: _ButtonLabel(
            label,
            color: _white,
            icon: icon,
            size: 9.3,
            height: 32,
          ),
        ),
      ),
    );
  }
}
