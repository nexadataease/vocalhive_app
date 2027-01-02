// Security pages: GS28 to GS39.
part of 'settings_screens.dart';

// The server has no endpoints yet for changing a password, 2FA or devices.
// Like the wallet, these pages show sample data and work as a preview while
// nobody is signed in. A signed-in member sees _notReady instead, so the app
// never says an account is protected when it is not.
const _notReady = 'This is not available yet. Your account was not changed.';

const _orange = Color(0xFFD97706);
const _green = Color(0xFF16A34A);

// SAMPLE DATA for the preview.
const _sampleSetupKey = 'VH2F A93K QP7M 48XC';
const _samplePhone = '+234 ••• ••• 4821';
const _sampleDevices = [
  SignedInDevice(
    id: 'VH-DEV-7A2C-91',
    name: 'Samsung Galaxy S24',
    app: 'Vocalhive app · Android 15',
    place: 'Lagos, Nigeria',
    lastActive: 'Active now',
    signedIn: '18 Dec 2026 · 08:04',
    address: '102.89.•••.24',
    kind: DeviceKind.phone,
    isCurrent: true,
  ),
  SignedInDevice(
    id: 'VH-DEV-3F18-44',
    name: 'MacBook Pro 14"',
    app: 'Chrome browser · macOS 15',
    place: 'Lagos, Nigeria',
    lastActive: '2 hours ago',
    signedIn: '20 Dec 2026 · 19:48',
    address: '102.89.•••.31',
    kind: DeviceKind.laptop,
  ),
  SignedInDevice(
    id: 'VH-DEV-9B60-07',
    name: 'iPhone 14',
    app: 'Vocalhive app · iOS 18.2',
    place: 'Abuja, Nigeria',
    lastActive: '3 days ago',
    signedIn: '12 Dec 2026 · 11:20',
    address: '105.112.•••.8',
    kind: DeviceKind.phone,
  ),
];

const _sampleActivity = [
  SecurityEvent(
    EventKind.signIn,
    'Signed in',
    'This device · Lagos, Nigeria',
    'Today · 14:32',
  ),
  SecurityEvent(
    EventKind.signIn,
    'Signed in',
    'Galaxy S24 · Lagos, Nigeria',
    'Today · 09:12',
  ),
  SecurityEvent(
    EventKind.signIn,
    'Signed in',
    'Web browser · Lagos, Nigeria',
    'Yesterday · 19:48',
  ),
  SecurityEvent(
    EventKind.blocked,
    'Blocked sign-in',
    'Unknown device · Abuja, Nigeria',
    '18 Dec · 03:11',
  ),
  SecurityEvent(
    EventKind.change,
    'Password changed',
    'This device · Lagos, Nigeria',
    '11 Nov · 10:25',
  ),
];

enum DeviceKind {
  phone(CupertinoIcons.device_phone_portrait),
  laptop(Icons.laptop_mac_rounded);

  const DeviceKind(this.icon);
  final IconData icon;
}

class SignedInDevice {
  const SignedInDevice({
    required this.id,
    required this.name,
    required this.app,
    required this.place,
    required this.lastActive,
    required this.signedIn,
    required this.address,
    required this.kind,
    this.isCurrent = false,
  });

  final String id;
  final String name;
  final String app;
  final String place;
  final String lastActive;
  final String signedIn;
  final String address;
  final DeviceKind kind;

  /// The phone or browser in use now.
  final bool isCurrent;
}

enum EventKind { signIn, change, blocked }

class SecurityEvent {
  const SecurityEvent(this.kind, this.title, this.details, this.time);
  final EventKind kind;
  final String title;
  final String details;
  final String time;
}

enum TwoFactorMethod {
  app('Authenticator App', Icons.qr_code_rounded),
  sms('SMS', Icons.sms),
  email('Email', Icons.mail_outline_rounded);

  const TwoFactorMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

class SecurityState {
  const SecurityState({
    required this.isPreview,
    required this.twoFactor,
    required this.devices,
    required this.activity,
    this.method = TwoFactorMethod.app,
    this.enabledOn,
    this.loginAlerts = false,
    this.suspiciousAlerts = false,
    this.passwordChanged,
  });

  /// True while nobody is signed in and the pages show sample data.
  final bool isPreview;
  final bool twoFactor;
  final TwoFactorMethod method;
  final DateTime? enabledOn;
  final List<SignedInDevice> devices;
  final List<SecurityEvent> activity;
  final bool loginAlerts;
  final bool suspiciousAlerts;
  final DateTime? passwordChanged;

  List<SignedInDevice> get others =>
      [for (final device in devices) if (!device.isCurrent) device];

  SecurityState copyWith({
    bool? twoFactor,
    TwoFactorMethod? method,
    DateTime? enabledOn,
    List<SignedInDevice>? devices,
    List<SecurityEvent>? activity,
    bool? loginAlerts,
    bool? suspiciousAlerts,
    DateTime? passwordChanged,
  }) =>
      SecurityState(
        isPreview: isPreview,
        twoFactor: twoFactor ?? this.twoFactor,
        method: method ?? this.method,
        enabledOn: enabledOn ?? this.enabledOn,
        devices: devices ?? this.devices,
        activity: activity ?? this.activity,
        loginAlerts: loginAlerts ?? this.loginAlerts,
        suspiciousAlerts: suspiciousAlerts ?? this.suspiciousAlerts,
        passwordChanged: passwordChanged ?? this.passwordChanged,
      );
}

final securityProvider =
    NotifierProvider<SecurityController, SecurityState>(SecurityController.new);

/// Every method returns false, and changes nothing, for a signed-in member.
/// Replace the bodies with calls to the server when its endpoints exist.
class SecurityController extends Notifier<SecurityState> {
  @override
  SecurityState build() {
    final auth = ref.watch(authStateProvider);
    if (auth is AuthAuthenticated) {
      return SecurityState(
        isPreview: false,
        twoFactor: auth.session.twoFactorEnabled,
        devices: [
          SignedInDevice(
            id: auth.session.sessionId ?? 'Not available',
            name: _platformName(),
            app: 'Vocalhive v${AppConfig.appVersion}',
            place: 'Not available',
            lastActive: 'Active now',
            signedIn: 'Not available',
            address: 'Not available',
            kind: DeviceKind.phone,
            isCurrent: true,
          ),
        ],
        activity: const [],
      );
    }
    return const SecurityState(
      isPreview: true,
      twoFactor: false,
      devices: _sampleDevices,
      activity: _sampleActivity,
      loginAlerts: true,
      suspiciousAlerts: true,
    );
  }

  bool _change(SecurityState Function() next, {String? event}) {
    if (!state.isPreview) return false;
    final now = DateTime.now();
    state = next().copyWith(
      activity: event == null
          ? null
          : [
              SecurityEvent(
                EventKind.change,
                event,
                'This device',
                'Today · ${_timeText(now)}',
              ),
              ...state.activity,
            ],
    );
    return true;
  }

  /// Signs the other devices out too.
  bool changePassword(String current, String next) => _change(
        () => state.copyWith(
          passwordChanged: DateTime.now(),
          devices: [for (final d in state.devices) if (d.isCurrent) d],
        ),
        event: 'Password changed',
      );

  bool setTwoFactor(bool on, {TwoFactorMethod? method}) => _change(
        () => state.copyWith(
          twoFactor: on,
          method: method,
          enabledOn: on ? DateTime.now() : null,
        ),
        event: on ? '2FA turned on' : '2FA turned off',
      );

  bool replaceCodes() =>
      _change(() => state, event: 'Recovery codes replaced');

  bool signOut(Iterable<SignedInDevice> devices) {
    final ids = {for (final device in devices) device.id};
    return _change(
      () => state.copyWith(
        devices: [for (final d in state.devices) if (!ids.contains(d.id)) d],
      ),
      event: ids.length == 1 ? 'Device signed out' : 'Devices signed out',
    );
  }

  bool setLoginAlerts(bool on) =>
      _change(() => state.copyWith(loginAlerts: on));

  bool setSuspiciousAlerts(bool on) =>
      _change(() => state.copyWith(suspiciousAlerts: on));
}

/// Shows [_notReady] when [done] is false. Returns [done].
bool _checkDone(BuildContext context, bool done) {
  if (!done) _notice(context, _notReady);
  return done;
}

/// Eight codes for the preview. Real ones must come from the server.
List<String> _newRecoveryCodes() {
  // No 0, O, 1 or I, which are easy to mix up.
  const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  String part() => [
        for (var i = 0; i < 4; i++) letters[random.nextInt(letters.length)],
      ].join();
  return [for (var i = 0; i < 8; i++) '${part()}-${part()}'];
}

String _maskedEmail(WidgetRef ref) {
  final email = ref.watch(currentMemberProvider)?.email ?? '';
  return email.contains('@')
      ? VhFormat.maskEmail(email)
      : 'a•••@vocalhive.example';
}

// GS28 · Security (390 x 844).
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final security = ref.watch(securityProvider);
    final controller = ref.read(securityProvider.notifier);
    final twoFactor = security.twoFactor;
    final score = [
      twoFactor,
      twoFactor && security.method == TwoFactorMethod.app,
      security.loginAlerts,
      security.suspiciousAlerts,
      security.isPreview, // Recovery options: "2 set" in the sample data.
    ].where((on) => on).length;
    final changed = security.passwordChanged;
    final count = security.devices.length;

    return _SettingsPage(
      title: 'Security',
      subtitle: 'Protect your account and sign-ins',
      children: [
        if (security.isPreview)
          _Panel(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
            child: Row(
              children: [
                _RoundIcon(
                  Icons.verified_user,
                  size: 42,
                  color: vh.brandBlue,
                  background: vh.bgSurfaceBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account security',
                        style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${score < 3 ? 'Needs work' : 'Good'} · $score of 5 '
                        'protections on',
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: score / 5,
                          minHeight: 5,
                          color: vh.brandBlue,
                          backgroundColor: vh.border,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 26),
                score < 3
                    ? const _Tag('LOW', _draft, _paleOrange)
                    : const _Tag('GOOD', _online, _paleGreen),
              ],
            ),
          ),
        const _SectionTitle('Sign in'),
        _RowGroup([
          _SettingRow(
            icon: Icons.vpn_key_outlined,
            title: 'Change Password',
            subtitle: changed != null
                ? 'Changed on ${_dateText(changed)}'
                : security.isPreview
                    ? 'Last changed 42 days ago'
                    : 'Use a password you do not use elsewhere',
            onTap: () => _openScreen(context, 'GS29'),
          ),
          _SettingRow(
            icon: Icons.verified_user,
            title: 'Two-Factor Authentication',
            subtitle: 'Verification code at each new sign-in',
            value: twoFactor ? 'On' : 'Off',
            valueColor: twoFactor ? _online : _orange,
            onTap: () => _openScreen(context, 'GS32'),
          ),
          _SettingRow(
            icon: Icons.laptop_mac_rounded,
            title: 'Active Devices & Sessions',
            subtitle: 'Manage where you are signed in',
            value: security.isPreview
                ? '$count ${count == 1 ? 'device' : 'devices'}'
                : null,
            valueColor: vh.textSecondary,
            onTap: () => _openScreen(context, 'GS36'),
          ),
        ]),
        const _SectionTitle('Alerts & recovery'),
        _RowGroup([
          _SwitchRow(
            icon: Icons.notifications_none_rounded,
            title: 'Login Notifications',
            subtitle: 'Email and push for new sign-ins',
            value: security.loginAlerts,
            onChanged: (on) =>
                _checkDone(context, controller.setLoginAlerts(on)),
          ),
          _SwitchRow(
            icon: Icons.warning_rounded,
            title: 'Suspicious Activity Alerts',
            subtitle: 'Unusual location or new device',
            value: security.suspiciousAlerts,
            onChanged: (on) =>
                _checkDone(context, controller.setSuspiciousAlerts(on)),
          ),
          _SettingRow(
            icon: Icons.sync_rounded,
            title: 'Account Recovery Options',
            subtitle: 'Phone number and email',
            value: security.isPreview ? '2 set' : null,
            valueColor: vh.textSecondary,
            onTap: () => context.push(Routes.settingsAccount),
          ),
          _SettingRow(
            icon: CupertinoIcons.clock,
            title: 'Security Activity History',
            subtitle: 'Recent security events on your account',
            onTap: () => _openScreen(context, 'GS39'),
          ),
        ]),
        const SizedBox(height: 18),
        _BlueNote(
          title: 'We protect sensitive changes',
          lines: const [
            'You must confirm your password or a verification code before '
                'security changes.',
          ],
        ),
        if (security.isPreview) ...[
          const SizedBox(height: 14),
          const _FootNote('Sample data. Sign in to see your own account.'),
        ],
      ],
    );
  }
}

// GS29 · Change Password (390 x 844).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final field in [_current, _next, _confirm]) {
      field.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final field in [_current, _next, _confirm]) {
      field.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (_current.text.isEmpty) {
      return _notice(context, 'Enter your current password.');
    }
    if (!PasswordStrengthHint.isValid(_next.text)) {
      return _notice(context, 'Your new password does not meet every rule yet.');
    }
    if (_next.text == _current.text) {
      return _notice(context, 'Choose a password that is different from now.');
    }
    if (_next.text != _confirm.text) {
      return _notice(context, 'The new passwords do not match.');
    }
    final before = ref.read(securityProvider).others.length;
    final done = ref
        .read(securityProvider.notifier)
        .changePassword(_current.text, _next.text);
    if (!_checkDone(context, done)) return;
    TextInput.finishAutofillContext();
    context.pushReplacement('/settings/screen/GS31', extra: before);
  }

  @override
  Widget build(BuildContext context) {
    final next = _next.text;
    final strong = PasswordStrengthHint.isValid(next);
    final confirm = _confirm.text;
    final matches = confirm == next;

    return _SettingsPage(
      title: 'Change Password',
      subtitle: 'Use $_minPassword+ characters with letters, numbers and symbols',
      children: [
        AutofillGroup(
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PasswordField(
                label: 'Current Password',
                hint: 'Enter your current password',
                controller: _current,
                autofill: AutofillHints.password,
              ),
              const SizedBox(height: 14),
              _PasswordField(
                label: 'New Password',
                hint: 'At least $_minPassword characters',
                controller: _next,
                autofill: AutofillHints.newPassword,
              ),
              if (next.isNotEmpty)
                strong
                    ? const _FieldHint('Strong password', good: true)
                    : _FieldHint(_strengthTip(next), good: false),
              const SizedBox(height: 14),
              _PasswordField(
                label: 'Confirm New Password',
                hint: 'Enter the new password again',
                controller: _confirm,
                autofill: AutofillHints.newPassword,
                hasError: confirm.isNotEmpty && !matches,
              ),
              if (confirm.isNotEmpty)
                matches
                    ? const _FieldHint('Passwords match', good: true)
                    : const _FieldHint('Passwords do not match', good: false),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _StrengthCard(next),
        const SizedBox(height: 12),
        _PasswordRules(next),
        const SizedBox(height: 12),
        _BlueNote(
          title: 'Other devices will be signed out',
          lines: const [
            'This device stays signed in. Use your new password the next time '
                'you sign in elsewhere.',
          ],
        ),
        Center(
          child: TextButton(
            onPressed: () => _openScreen(context, 'GS10'),
            child: const _ActionText('Forgot your current password?'),
          ),
        ),
        const SizedBox(height: 24),
        _GoldButton(
          label: 'Update Password',
          icon: Icons.verified_user,
          onPressed: _submit,
        ),
      ],
    );
  }
}

// The rules are the ones on the Sign Up page (PasswordStrengthHint), so a
// password accepted here is accepted there too. Keep this number the same.
const _minPassword = 12;

/// 0 (empty) to 4 (meets every rule).
int _strength(String password) {
  if (password.isEmpty) return 0;
  if (PasswordStrengthHint.isValid(password)) return 4;
  final met = [
    PasswordStrengthHint.hasLength(password),
    PasswordStrengthHint.hasUpper(password) &&
        PasswordStrengthHint.hasLower(password),
    PasswordStrengthHint.hasNumber(password),
    PasswordStrengthHint.hasSymbol(password),
  ].where((ok) => ok).length;
  return max(1, met);
}

String _strengthTip(String password) {
  if (!PasswordStrengthHint.hasLength(password)) {
    return 'Use at least $_minPassword characters';
  }
  if (!PasswordStrengthHint.hasUpper(password)) return 'Add a capital letter';
  if (!PasswordStrengthHint.hasLower(password)) return 'Add a small letter';
  if (!PasswordStrengthHint.hasNumber(password)) return 'Add a number';
  return 'Add a symbol';
}

(String, Color, Color) _strengthLook(int strength) => switch (strength) {
      4 => ('STRONG', _online, _paleGreen),
      3 => ('GOOD', _draft, _paleOrange),
      2 => ('FAIR', _draft, _paleOrange),
      _ => ('WEAK', _red, _paleRed),
    };

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.autofill,
    this.hasError = false,
  });
  final String label;
  final String hint;
  final TextEditingController controller;
  final String autofill;
  final bool hasError;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  final _focus = FocusNode();
  var _hidden = true;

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
    final active = widget.hasError || _focus.hasFocus;
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.fromLTRB(11, 5, 6, 5),
        decoration: BoxDecoration(
          color: vh.bgBase,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.hasError
                ? _red
                : active
                    ? vh.brandBlue
                    : vh.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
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
                  TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    obscureText: _hidden,
                    enableSuggestions: false,
                    autocorrect: false,
                    autofillHints: [widget.autofill],
                    keyboardType: TextInputType.visiblePassword,
                    style: _inter(vh.textPrimary, 11, FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: _inter(vh.textMuted, 10.5, FontWeight.w400),
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
            _IconTap(
              icon: _hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              label: _hidden ? 'Show password' : 'Hide password',
              onTap: () => setState(() => _hidden = !_hidden),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldHint extends StatelessWidget {
  const _FieldHint(this.text, {required this.good});
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final color = good ? _online : _red;
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(
            good ? Icons.check_rounded : Icons.close_rounded,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text, style: _inter(color, 8.5, FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

/// Four bars that fill as the password gets stronger.
class _StrengthBars extends StatelessWidget {
  const _StrengthBars(this.strength, {this.height = 6});
  final int strength;
  final double height;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = switch (strength) {
      4 => _green,
      2 || 3 => _amber,
      _ => _red,
    };
    return Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Container(
              height: height,
              margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
              decoration: BoxDecoration(
                color: i < strength ? color : vh.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

class _StrengthCard extends StatelessWidget {
  const _StrengthCard(this.password);
  final String password;

  @override
  Widget build(BuildContext context) {
    final strength = _strength(password);
    final (label, color, background) = _strengthLook(strength);
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 15),
      child: Column(
        children: [
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Password strength',
                    style:
                        _inter(context.vh.textSecondary, 9, FontWeight.w500),
                  ),
                ),
                if (strength > 0) _Tag(label, color, background),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _StrengthBars(strength),
        ],
      ),
    );
  }
}

/// The rules in two columns, ticked as [password] meets them.
class _PasswordRules extends StatelessWidget {
  const _PasswordRules(this.password);
  final String password;

  @override
  Widget build(BuildContext context) {
    final rules = [
      (
        'At least $_minPassword characters',
        PasswordStrengthHint.hasLength(password),
      ),
      (
        'Upper and lowercase letters',
        PasswordStrengthHint.hasUpper(password) &&
            PasswordStrengthHint.hasLower(password),
      ),
      ('At least one number', PasswordStrengthHint.hasNumber(password)),
      ('At least one symbol', PasswordStrengthHint.hasSymbol(password)),
    ];
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 13, 8, 3),
      child: Column(
        children: [
          for (var i = 0; i < rules.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                children: [
                  for (final (text, met) in rules.sublist(i, i + 2))
                    Expanded(
                      child: Row(
                        children: [
                          _RoundIcon(
                            met ? Icons.check_rounded : Icons.remove_rounded,
                            size: 14,
                            iconSize: 9,
                            color: met ? _white : context.vh.textMuted,
                            background: met ? _green : context.vh.bgSurface,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              text,
                              style: _inter(
                                met
                                    ? context.vh.textPrimary
                                    : context.vh.textSecondary,
                                8.7,
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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

// GS30 · Password Validation States (390 x 844). Shows every look of the
// password fields on one page, for checking the design.
class PasswordStatesScreen extends StatelessWidget {
  const PasswordStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget pair(Widget left, Widget right) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: left),
              const SizedBox(width: 10),
              Expanded(child: right),
            ],
          ),
        );
    Widget note(String text, Color color, {bool bold = true}) => Padding(
          padding: const EdgeInsets.only(left: 2, top: 5),
          child: Text(
            text,
            style: _inter(color, 7.8, bold ? FontWeight.w700 : FontWeight.w400),
          ),
        );

    return _SettingsPage(
      title: 'Password Validation States',
      subtitle: 'Empty, weak, mismatch and strong states',
      children: [
        pair(
          _StateSample(
            tag: _Tag('EMPTY', vh.textSecondary, vh.bgSurface),
            children: [
              _SampleField(
                'Current Password',
                hint: 'Enter current password',
                border: vh.brandBlue,
              ),
              const SizedBox(height: 4),
              const _SampleField(
                'New Password',
                hint: 'At least $_minPassword characters',
              ),
              note('Helper text · field required', vh.textSecondary, bold: false),
            ],
          ),
          _StateSample(
            tag: const _Tag('WEAK', _red, _paleRed),
            children: [
              const _SampleField('New Password', value: 'abc123'),
              const SizedBox(height: 8),
              const _StrengthBars(1, height: 4),
              note('Weak · add a capital and a symbol', _red),
              note(
                'Short passwords are easy to guess.',
                vh.textSecondary,
                bold: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        pair(
          _StateSample(
            tag: const _Tag('MISMATCH', _red, _paleRed),
            children: [
              const _SampleField('New Password', value: '••••••••••••'),
              const SizedBox(height: 4),
              const _SampleField(
                'Confirm Password',
                value: '••••••••',
                border: _red,
                trailing: Icon(Icons.close_rounded, size: 11, color: _red),
              ),
              note('Passwords do not match', _red),
            ],
          ),
          _StateSample(
            tag: const _Tag('STRONG · MATCH', _online, _paleGreen),
            children: [
              const _SampleField('New Password', value: '••••••••••••'),
              const SizedBox(height: 7),
              const _StrengthBars(4, height: 4),
              note('Strong password', _online),
              const SizedBox(height: 4),
              _SampleField(
                'Confirm Password',
                value: '••••••••••••',
                trailing: Text(
                  'Match ✓',
                  style: _inter(_online, 7.8, FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const _SectionTitle('Password rules'),
        const _PasswordRules('Vocalhive2026'),
        const SizedBox(height: 12),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _red,
          background: _paleRed,
          title: 'Current password is incorrect',
          lines: ['2 attempts left before a short cool-down.'],
        ),
        const SizedBox(height: 10),
        _Panel(
          padding: const EdgeInsets.fromLTRB(10, 11, 12, 11),
          onTap: () => _openScreen(context, 'GS31'),
          child: Row(
            children: [
              const _RoundIcon(
                Icons.check_rounded,
                size: 38,
                color: _white,
                background: _green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Success state · Password updated',
                      style: _inter(vh.textPrimary, 9.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '23 Dec 2026 · 14:32 · other devices signed out',
                      style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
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
        ),
        const SizedBox(height: 16),
        const _FootNote(
          'Field states shown: empty · weak · mismatch · strong · server '
          'error · success.',
        ),
      ],
    );
  }
}

class _StateSample extends StatelessWidget {
  const _StateSample({required this.tag, required this.children});
  final Widget tag;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: tag),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

/// A picture of a field; nothing can be typed in it.
class _SampleField extends StatelessWidget {
  const _SampleField(
    this.label, {
    this.value,
    this.hint = '',
    this.border,
    this.trailing,
  });
  final String label;
  final String? value;
  final String hint;
  final Color? border;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final text = value;
    return Container(
      constraints: const BoxConstraints(minHeight: 37),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: vh.bgBase,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: border ?? vh.border,
          width: border == null ? 1 : 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: _inter(vh.textSecondary, 7.5, FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  text ?? hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text == null
                      ? _inter(vh.textMuted, 8.5, FontWeight.w400)
                      : _inter(vh.textPrimary, 8.8, FontWeight.w700),
                ),
              ],
            ),
          ),
          if (trailing case final widget?) widget,
        ],
      ),
    );
  }
}

// GS31 · Password Changed (390 x 844).
class PasswordChangedScreen extends ConsumerWidget {
  const PasswordChangedScreen({super.key, this.signedOut});

  /// How many other devices were signed out, when known.
  final int? signedOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final changed =
        ref.watch(securityProvider).passwordChanged ?? DateTime.now();
    final others = signedOut;
    void back() => context.canPop()
        ? context.pop()
        : context.go(Routes.settingsSecurity);

    return _SettingsPage(
      title: 'Password Changed',
      subtitle: 'Security · Password',
      children: [
        const SizedBox(height: 20),
        const _BigTick(size: 80),
        const SizedBox(height: 12),
        Text(
          'Password updated',
          textAlign: TextAlign.center,
          style: _inter(vh.textPrimary, 15, FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'Your password was changed on ${_dateText(changed)} at '
          '${_timeText(changed)}.',
          textAlign: TextAlign.center,
          style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
        ),
        const SizedBox(height: 18),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Security summary',
                      style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                    ),
                  ),
                  const _Tag('✓  SECURED', _online, _paleGreen),
                ],
              ),
              const SizedBox(height: 6),
              Divider(height: 1, thickness: 1, color: vh.border),
              const SizedBox(height: 4),
              _KeyValues([
                ('Changed on', '${_dateText(changed)} · ${_timeText(changed)}', null),
                ('Device', '${_platformName()} (this device)', null),
                (
                  'Other devices',
                  others == null
                      ? 'Signed out'
                      : '$others ${others == 1 ? 'session' : 'sessions'} '
                          'signed out',
                  null,
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _InfoNote(
          icon: Icons.check_rounded,
          color: _online,
          background: _paleGreen,
          title: 'Other devices were signed out',
          lines: ['Sign in again on those devices with your new password.'],
        ),
        const SizedBox(height: 12),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _red,
          background: _paleRed,
          title: "Didn't change your password?",
          lines: ['Secure your account now and report it to Customer Support.'],
        ),
        const SizedBox(height: 12),
        _DangerButton(
          label: 'Report Suspicious Activity',
          icon: Icons.outlined_flag_rounded,
          onPressed: () => _openScreen(context, 'GS11'),
        ),
        const SizedBox(height: 40),
        Row(
          children: [
            Expanded(child: _GoldTextButton('Back to Security', onPressed: back)),
            const SizedBox(width: 8),
            Expanded(
              child: _PlainButton(
                label: 'Done',
                onPressed: () => context.go(Routes.settings),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// GS32 · Two-Factor Authentication (390 x 844).
class TwoFactorScreen extends ConsumerWidget {
  const TwoFactorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final security = ref.watch(securityProvider);
    final on = security.twoFactor;

    void setUp([TwoFactorMethod? method]) => context.push(
          method == null ? '/settings/screen/GS33' : '/settings/screen/GS34',
          extra: method,
        );
    // Codes cannot be sent to a real phone or inbox yet.
    void start([TwoFactorMethod? method]) => security.isPreview
        ? setUp(method)
        : _notice(context, _notReady);

    return _SettingsPage(
      title: 'Two-Factor Authentication',
      subtitle: 'Add a second step when you sign in',
      children: [
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RoundIcon(
                Icons.verified_user,
                size: 52,
                color: on ? _white : vh.textSecondary,
                background: on ? _green : vh.bgSurface,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      on ? '2FA is on' : '2FA is off',
                      style: _inter(vh.textPrimary, 12.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      on
                          ? 'Each new sign-in needs a code from your '
                              '${security.method.label}.'
                          : 'Turn on 2FA to protect your account with a '
                              'verification code at each new sign-in.',
                      style: _inter(vh.textSecondary, 8.7, FontWeight.w400)
                          .copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              on
                  ? const _Tag('ON', _online, _paleGreen)
                  : const _Tag('OFF', _draft, _paleOrange),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _GoldButton(
          label: on ? 'Manage 2FA' : 'Enable 2FA',
          icon: Icons.verified_user,
          onPressed: on ? () => _openScreen(context, 'GS35') : start,
        ),
        const SizedBox(height: 6),
        const _SectionTitle('Verification methods'),
        _RowGroup([
          _SettingRow(
            icon: CupertinoIcons.device_phone_portrait,
            title: 'Authenticator app',
            subtitle: 'Google Authenticator, Authy or similar',
            tag: _Tag('BEST', vh.brandBlue, vh.bgSurfaceBlue),
            onTap: () => start(TwoFactorMethod.app),
          ),
          _SettingRow(
            icon: TwoFactorMethod.sms.icon,
            title: 'SMS',
            subtitle: security.isPreview
                ? 'Code sent to $_samplePhone'
                : 'Code sent to your phone number',
            value: 'Available',
            valueColor: vh.textSecondary,
            onTap: () => start(TwoFactorMethod.sms),
          ),
          _SettingRow(
            icon: TwoFactorMethod.email.icon,
            title: 'Email',
            subtitle: 'Code sent to ${_maskedEmail(ref)}',
            value: 'Available',
            valueColor: vh.textSecondary,
            onTap: () => start(TwoFactorMethod.email),
          ),
        ]),
        const SizedBox(height: 14),
        _RowGroup([
          _SettingRow(
            icon: Icons.vpn_key_outlined,
            title: 'Recovery codes',
            subtitle: 'Use once if you lose your device',
            value: on ? 'Manage' : 'After setup',
            valueColor: on ? vh.brandBlue : _orange,
            onTap: () => on
                ? _openScreen(context, 'GS35')
                : _notice(context, 'Turn on 2FA first to get recovery codes.'),
          ),
        ]),
        const SizedBox(height: 18),
        _BlueNote(
          title: 'How 2FA works',
          lines: const [
            'At each sign-in on a new device, Vocalhive asks for a 6-digit code.',
            'SMS and email availability depends on your region and account '
                'details.',
          ],
        ),
      ],
    );
  }
}

/// "Step 1 of 2" with its bar.
class _SetupStep extends StatelessWidget {
  const _SetupStep(this.step, this.name);
  final int step;
  final String name;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Step $step of 2',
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
            value: step / 2,
            minHeight: 5,
            color: _amber,
            backgroundColor: vh.border,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

// GS33 · Choose 2FA Method (390 x 844).
class TwoFactorMethodScreen extends ConsumerStatefulWidget {
  const TwoFactorMethodScreen({super.key});

  @override
  ConsumerState<TwoFactorMethodScreen> createState() =>
      _TwoFactorMethodScreenState();
}

class _TwoFactorMethodScreenState extends ConsumerState<TwoFactorMethodScreen> {
  late var _method = ref.read(securityProvider).method;

  void _continue() {
    if (!ref.read(securityProvider).isPreview) {
      return _notice(context, _notReady);
    }
    // Replaces this page, so Back and Done return to the 2FA page.
    context.pushReplacement('/settings/screen/GS34', extra: _method);
  }

  @override
  Widget build(BuildContext context) {
    final preview = ref.watch(securityProvider).isPreview;
    return _SettingsPage(
      title: 'Choose 2FA Method',
      subtitle: 'Pick how you receive verification codes',
      children: [
        const _SetupStep(1, 'Choose method'),
        for (final method in TwoFactorMethod.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MethodCard(
              method: method,
              details: switch (method) {
                TwoFactorMethod.app => 'Most secure · works offline',
                TwoFactorMethod.sms => preview
                    ? 'Code sent to $_samplePhone'
                    : 'Code sent to your phone number',
                TwoFactorMethod.email => 'Code sent to ${_maskedEmail(ref)}',
              },
              selected: method == _method,
              onTap: () => setState(() => _method = method),
            ),
          ),
        const SizedBox(height: 12),
        _BlueNote(
          title: 'You can change this later',
          lines: const [
            'Recovery codes are generated right after setup.',
            'Vocalhive never asks for a 2FA code by phone or email.',
          ],
        ),
        const SizedBox(height: 80),
        _GoldButton(
          label: 'Continue with ${_method.label}',
          icon: Icons.chevron_right_rounded,
          onPressed: _continue,
        ),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.method,
    required this.details,
    required this.selected,
    required this.onTap,
  });
  final TwoFactorMethod method;
  final String details;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? vh.bgSurfaceBlue : vh.bgBase,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? vh.brandBlue : vh.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _RoundIcon(
                    method.icon,
                    size: 44,
                    color: selected ? vh.brandBlue : vh.textSecondary,
                    background: selected ? vh.bgSurfaceBlue : vh.bgSurface,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.label,
                        style: _inter(vh.textPrimary, 11, FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        details,
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                      const SizedBox(height: 7),
                      if (method == TwoFactorMethod.app)
                        _Tag('RECOMMENDED', vh.brandBlue, _paleGreen)
                      else
                        Text(
                          method == TwoFactorMethod.sms
                              ? 'Availability depends on your region'
                              : 'Use your account email',
                          style: _inter(vh.textMuted, 7.8, FontWeight.w400),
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
      ),
    );
  }
}

// GS34 · Set Up Authenticator (390 x 844). Also takes an SMS or email code.
class TwoFactorSetupScreen extends ConsumerStatefulWidget {
  const TwoFactorSetupScreen({super.key, required this.method});
  final TwoFactorMethod method;

  @override
  ConsumerState<TwoFactorSetupScreen> createState() =>
      _TwoFactorSetupScreenState();
}

class _TwoFactorSetupScreenState extends ConsumerState<TwoFactorSetupScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    if (_code.text.length < 6) {
      return _notice(context, 'Enter all 6 digits of the code.');
    }
    // PREVIEW: any 6 digits pass. The server must check the real code.
    final done = ref
        .read(securityProvider.notifier)
        .setTwoFactor(true, method: widget.method);
    if (!_checkDone(context, done)) return;
    context.pushReplacement(
      '/settings/screen/GS35',
      extra: _newRecoveryCodes(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final method = widget.method;
    final isApp = method == TwoFactorMethod.app;
    final target = method == TwoFactorMethod.sms
        ? _samplePhone
        : _maskedEmail(ref);

    return _SettingsPage(
      title: isApp ? 'Set Up Authenticator' : 'Set Up ${method.label} Codes',
      subtitle: isApp
          ? 'Scan the QR code, then enter the 6-digit code'
          : 'Enter the 6-digit code we send you',
      children: [
        const _SetupStep(2, 'Verify code'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(14, 18, 12, 18),
          child: isApp
              ? const _ScanPanel()
              : Row(
                  children: [
                    _RoundIcon(
                      method.icon,
                      size: 44,
                      color: vh.brandBlue,
                      background: vh.bgSurfaceBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'We will send a code to $target.',
                        style: _inter(vh.textPrimary, 10, FontWeight.w600),
                      ),
                    ),
                  ],
                ),
        ),
        const _FieldLabel('Enter 6-digit code'),
        const SizedBox(height: 2),
        _CodeBoxes(controller: _code, onDone: _verify),
        const SizedBox(height: 12),
        if (isApp) const _CodeTimer(),
        const SizedBox(height: 14),
        const _InfoNote(
          icon: Icons.lock,
          color: _draft,
          background: _paleOrange,
          title: 'Never share this code',
          lines: ['Vocalhive staff will never ask for your 2FA code.'],
        ),
        const SizedBox(height: 60),
        _PlainButton(
          label: 'Use a Different Method',
          onPressed: () => context.pushReplacement('/settings/screen/GS33'),
        ),
        const SizedBox(height: 16),
        _GoldButton(
          label: 'Verify & Enable 2FA',
          icon: Icons.check_rounded,
          onPressed: _verify,
        ),
      ],
    );
  }
}

class _ScanPanel extends StatelessWidget {
  const _ScanPanel();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 104,
          height: 104,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: vh.border),
          ),
          // Show the server's QR code here. This one cannot be scanned.
          child: const CustomPaint(painter: _SampleQrPainter()),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan with your app',
                style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
              ),
              const SizedBox(height: 7),
              for (final (index, text) in const [
                'Open your authenticator app',
                'Scan this QR code',
                'Enter the 6-digit code below',
              ].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: vh.bgSurfaceBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          textScaler: TextScaler.noScaling,
                          style: _inter(vh.brandBlue, 7, FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          text,
                          style: _inter(vh.textPrimary, 8.5, FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                decoration: BoxDecoration(
                  color: vh.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Setup key (manual entry)',
                            style:
                                _inter(vh.textSecondary, 7.5, FontWeight.w500),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _sampleSetupKey,
                              style:
                                  _inter(vh.textPrimary, 9.5, FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _IconTap(
                      icon: Icons.copy_rounded,
                      label: 'Copy setup key',
                      color: vh.brandBlue,
                      onTap: () => _copyPrivately(
                        context,
                        _sampleSetupKey.replaceAll(' ', ''),
                        'Setup key copied.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Copies [text] without showing it in the message.
Future<void> _copyPrivately(
  BuildContext context,
  String text,
  String message,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) _notice(context, message);
}

/// The QR picture from the design.
class _SampleQrPainter extends CustomPainter {
  const _SampleQrPainter();

  static const _rows = [
    '###.###.###',
    '#...#...#.#',
    '#.#.#.#.#.#',
    '...#.#.#...',
    '###.#.###.#',
    '.#...#...#.',
    '#.###.#.###',
    '...#.#.....',
    '###.#.###.#',
    '#...##..#.#',
    '#.#.#.#.###',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _rows.length;
    // No smoothing, so no thin lines show between the squares.
    final paint = Paint()
      ..color = _ink
      ..isAntiAlias = false;
    for (final (y, row) in _rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (row[x] == '#') {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SampleQrPainter oldDelegate) => false;
}

/// Six boxes over one hidden text field, so paste and SMS autofill work.
class _CodeBoxes extends StatefulWidget {
  const _CodeBoxes({required this.controller, required this.onDone});
  final TextEditingController controller;
  final VoidCallback onDone;

  @override
  State<_CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<_CodeBoxes> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Center(
      child: SizedBox(
        width: 282,
        height: 48,
        child: Stack(
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focus]),
                builder: (context, _) {
                  final code = widget.controller.text;
                  final active = min(code.length, 5);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 6; i++)
                        Container(
                          width: 42,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i < code.length
                                ? vh.bgSurfaceBlue
                                : vh.bgBase,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: i == active ? vh.brandBlue : vh.border,
                              width: i == active ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            i < code.length ? code[i] : '',
                            textScaler: TextScaler.noScaling,
                            style: _inter(vh.textPrimary, 19, FontWeight.w700),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Positioned.fill(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                showCursor: false,
                enableInteractiveSelection: true,
                onSubmitted: (_) => widget.onDone(),
                style: const TextStyle(color: Colors.transparent, fontSize: 19),
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seconds until authenticator apps show the next code.
class _CodeTimer extends StatefulWidget {
  const _CodeTimer();

  @override
  State<_CodeTimer> createState() => _CodeTimerState();
}

class _CodeTimerState extends State<_CodeTimer> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final seconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return Row(
      children: [
        Icon(CupertinoIcons.clock, size: 11, color: vh.textSecondary),
        const SizedBox(width: 5),
        Text(
          'Code refreshes every 30 seconds · 00:${_two(30 - seconds % 30)}',
          style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
        ),
      ],
    );
  }
}

// GS35 · 2FA Enabled and recovery codes (390 x 844).
class RecoveryCodesScreen extends ConsumerStatefulWidget {
  const RecoveryCodesScreen({super.key, this.codes});

  /// Only given right after setup. Codes are never shown a second time.
  final List<String>? codes;

  @override
  ConsumerState<RecoveryCodesScreen> createState() =>
      _RecoveryCodesScreenState();
}

class _RecoveryCodesScreenState extends ConsumerState<RecoveryCodesScreen> {
  late var _codes = widget.codes;

  void _back() => context.canPop()
      ? context.pop()
      : context.go(Routes.settingsSecurity);

  Future<void> _replace() async {
    final sure = await _confirmSheet(
      context,
      icon: Icons.sync_rounded,
      title: 'Generate new codes?',
      message: 'Your old recovery codes stop working right away.',
      action: 'Generate New Codes',
    );
    if (!sure || !mounted) return;
    final done = ref.read(securityProvider.notifier).replaceCodes();
    if (_checkDone(context, done)) setState(() => _codes = _newRecoveryCodes());
  }

  Future<void> _turnOff() async {
    final password = await showVhSheet<String>(
      context: context,
      builder: (_) => const _PasswordSheet(),
    );
    if (password == null || !mounted) return;
    final done = ref.read(securityProvider.notifier).setTwoFactor(false);
    if (!_checkDone(context, done)) return;
    _notice(context, 'Two-factor authentication is off.');
    _back();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final security = ref.watch(securityProvider);
    final codes = _codes;
    final since = security.enabledOn;

    return _SettingsPage(
      title: '2FA Enabled',
      subtitle: 'Recovery codes · keep them safe',
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),
          decoration: BoxDecoration(
            color: _paleGreen,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBFE7D2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 3),
                child: _RoundIcon(
                  Icons.check_rounded,
                  size: 40,
                  color: _white,
                  background: _green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Two-factor authentication is on',
                      style: _inter(_ink, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      [
                        security.method.label,
                        if (since != null) 'Enabled ${_dateText(since)}',
                      ].join(' · '),
                      style: _inter(
                        const Color(0xFF5B6B8C),
                        8.5,
                        FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const _Tag('ACTIVE', _online, _white),
            ],
          ),
        ),
        _SectionTitle(
          'Recovery codes',
          note: codes == null ? null : '${codes.length} single-use codes',
        ),
        _Panel(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 9),
          child: codes == null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'For your safety, your codes are not shown again. If you '
                    'lost them, generate new ones below.',
                    style: _inter(vh.textSecondary, 9, FontWeight.w400)
                        .copyWith(height: 1.4),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < codes.length; i += 2)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          children: [
                            Expanded(child: _CodeCell(codes[i])),
                            const SizedBox(width: 18),
                            Expanded(
                              child: i + 1 < codes.length
                                  ? _CodeCell(codes[i + 1])
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (codes != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SoftButton(
                  label: 'Copy Codes',
                  icon: Icons.copy_rounded,
                  height: 38,
                  onPressed: () => _copyPrivately(
                    context,
                    codes.join('\n'),
                    'Codes copied. Keep them somewhere private.',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PlainButton(
                  label: 'Download .TXT',
                  // Saving to the phone needs a file package (share_plus).
                  onPressed: () => _notice(
                    context,
                    'Download is coming soon. Use Copy Codes for now.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _InfoNote(
            icon: Icons.warning_rounded,
            color: _draft,
            background: _paleOrange,
            title: 'Store these codes safely',
            lines: [
              'Each code works once if you cannot use your authenticator.',
              'They are not shown again after you leave this screen.',
            ],
          ),
        ],
        const SizedBox(height: 14),
        _RowGroup([
          _SettingRow(
            icon: Icons.sync_rounded,
            title: 'Generate New Codes',
            subtitle: 'Old codes stop working',
            value: 'Replace',
            onTap: _replace,
          ),
          _SettingRow(
            icon: CupertinoIcons.device_phone_portrait,
            title: 'Change Verification Method',
            subtitle: security.method.label,
            onTap: () => context.pushReplacement('/settings/screen/GS33'),
          ),
          _SettingRow(
            icon: Icons.lock_open_rounded,
            title: 'Turn Off 2FA',
            subtitle: 'Requires password confirmation',
            danger: true,
            onTap: _turnOff,
          ),
        ]),
        const SizedBox(height: 28),
        _GoldButton(
          label: 'Done',
          icon: Icons.check_rounded,
          onPressed: _back,
        ),
      ],
    );
  }
}

class _CodeCell extends StatelessWidget {
  const _CodeCell(this.code);
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(code, style: _inter(vh.textPrimary, 9, FontWeight.w700)),
    );
  }
}

/// Asks for the password before 2FA is turned off.
class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the sheet above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _SheetBody(
        icon: Icons.lock_open_rounded,
        color: _red,
        background: _paleRed,
        title: 'Turn off 2FA?',
        message: 'Your account will be protected by your password only.',
        action: 'Turn Off 2FA',
        onAction: () {
          if (_password.text.isNotEmpty) {
            Navigator.of(context).pop(_password.text);
          }
        },
        child: _PasswordField(
          label: 'Password',
          hint: 'Enter your password',
          controller: _password,
          autofill: AutofillHints.password,
        ),
      ),
    );
  }
}

// GS36 · Active Devices & Sessions, with the GS38 sheet (390 x 844).
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  Future<void> _signOutOthers(BuildContext context, WidgetRef ref) async {
    final others = ref.read(securityProvider).others;
    if (others.isEmpty) {
      return _notice(context, 'You are not signed in on any other device.');
    }
    final sure = await _confirmSheet(
      context,
      icon: Icons.logout_rounded,
      title: 'Log out devices?',
      message: 'Selected sessions will be signed out. This device stays '
          'signed in.',
      action: 'Log Out Other Devices',
      child: Column(
        children: [
          _Panel(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
            child: Column(
              children: [
                for (final (index, device) in others.indexed) ...[
                  if (index > 0)
                    Divider(height: 1, thickness: 1, color: context.vh.border),
                  _SheetDevice(device),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _BlueNote(
            title: 'Signing in again',
            lines: const [
              'You will need your password and 2FA code to sign in again.',
            ],
          ),
        ],
      ),
    );
    if (!sure || !context.mounted) return;
    final done = ref.read(securityProvider.notifier).signOut(others);
    if (_checkDone(context, done)) {
      _notice(context, 'Your other devices were signed out.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final security = ref.watch(securityProvider);
    final count = security.devices.length;
    final others = security.others.length;
    void signOut() => _signOutOthers(context, ref);

    return _SettingsPage(
      title: 'Active Devices & Sessions',
      subtitle: [
        '$count active ${count == 1 ? 'session' : 'sessions'}',
        if (security.isPreview) 'last login today 09:12',
      ].join(' · '),
      action: others == 0
          ? null
          : TextButton(
              onPressed: signOut,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(56, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const _ActionText('Log out all'),
            ),
      children: [
        for (final device in security.devices)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _DeviceCard(device),
          ),
        if (!security.isPreview)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Only this device is shown for now. Other devices are coming '
              'soon.',
              style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
            ),
          ),
        if (others > 0) ...[
          const SizedBox(height: 6),
          _RowGroup([
            _SettingRow(
              icon: Icons.logout_rounded,
              title: 'Log Out of All Other Devices',
              subtitle: '$others other ${others == 1 ? 'session' : 'sessions'} '
                  'will be signed out',
              danger: true,
              onTap: signOut,
            ),
          ]),
        ],
        const SizedBox(height: 12),
        _InfoNote(
          icon: Icons.info_outline_rounded,
          color: vh.textSecondary,
          background: vh.bgSurfaceBlue,
          textColor: vh.textSecondary,
          title: 'Location is approximate',
          lines: const ['Based on network data and not always available.'],
        ),
        const SizedBox(height: 16),
        _RowGroup([
          _SettingRow(
            icon: CupertinoIcons.clock,
            title: 'Security Activity History',
            subtitle: 'Sign-ins, changes and blocked attempts',
            onTap: () => _openScreen(context, 'GS39'),
          ),
        ]),
        const SizedBox(height: 20),
        const _FootNote(
          'Devices update when you sign in or use the app. Remove any device '
          'you do not recognise.',
        ),
      ],
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard(this.device);
  final SignedInDevice device;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final current = device.isCurrent;
    return _Panel(
      padding: const EdgeInsets.fromLTRB(12, 11, 14, 9),
      onTap: () => context.push('/settings/screen/GS37', extra: device),
      child: Row(
        children: [
          _RoundIcon(
            device.kind.icon,
            size: 44,
            color: current ? vh.brandBlue : vh.textSecondary,
            background: current ? vh.bgSurfaceBlue : vh.bgSurface,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DeviceName(device, size: 10.5),
                const SizedBox(height: 4),
                Text(
                  current && device.place == 'Not available'
                      ? device.app
                      : '${device.app} · ${device.place}',
                  style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                ),
                const SizedBox(height: 7),
                Divider(height: 1, thickness: 1, color: vh.border),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        current
                            ? 'Active now · this session'
                            : 'Last active ${device.lastActive} · Signed in '
                                '${device.signedIn.substring(0, 6)}',
                        style: _inter(
                          current ? _online : vh.textPrimary,
                          8.3,
                          FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 17,
                      color: vh.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceName extends StatelessWidget {
  const _DeviceName(this.device, {required this.size});
  final SignedInDevice device;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            device.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(context.vh.textPrimary, size, FontWeight.w700),
          ),
        ),
        if (device.isCurrent) ...[
          const SizedBox(width: 9),
          const _Tag('THIS DEVICE', _online, _paleGreen),
        ],
      ],
    );
  }
}

class _SheetDevice extends StatelessWidget {
  const _SheetDevice(this.device);
  final SignedInDevice device;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          _RoundIcon(
            device.kind.icon,
            size: 26,
            iconSize: 13,
            color: vh.textSecondary,
            background: vh.bgSurface,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: _inter(vh.textPrimary, 9, FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${device.app.split(' · ').first} · ${device.place} · '
                  '${device.lastActive}',
                  style: _inter(vh.textSecondary, 8, FontWeight.w400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// GS37 · Session Details (390 x 844).
class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key, this.device});
  final SignedInDevice? device;

  Future<void> _signOut(
    BuildContext context,
    WidgetRef ref,
    SignedInDevice device,
  ) async {
    final sure = await _confirmSheet(
      context,
      icon: Icons.logout_rounded,
      title: device.isCurrent ? 'Log out now?' : 'Log out ${device.name}?',
      message: device.isCurrent
          ? 'You will need your password to sign in again.'
          : 'That device will need your password to sign in again.',
      action: 'Log Out',
    );
    if (!sure || !context.mounted) return;
    if (device.isCurrent) {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) context.go(Routes.welcome);
      return;
    }
    final done = ref.read(securityProvider.notifier).signOut([device]);
    if (!_checkDone(context, done)) return;
    _notice(context, '${device.name} was signed out.');
    _back(context);
  }

  void _back(BuildContext context) => context.canPop()
      ? context.pop()
      : context.pushReplacement('/settings/screen/GS36');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final security = ref.watch(securityProvider);
    final shown = device ?? security.devices.first;
    final events = [
      for (final event in security.activity)
        if (event.kind != EventKind.change) event,
    ];

    return _SettingsPage(
      title: 'Session Details',
      subtitle: 'Device, location and recent login activity',
      children: [
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
          child: Row(
            children: [
              _RoundIcon(
                shown.kind.icon,
                size: 46,
                color: vh.brandBlue,
                background: vh.bgSurfaceBlue,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DeviceName(shown, size: 11.5),
                    const SizedBox(height: 4),
                    Text(
                      shown.app,
                      style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
          child: _KeyValues([
            ('Device ID', shown.id, null),
            ('IP address', shown.address, null),
            ('Signed in', shown.signedIn, null),
            ('Last active', shown.lastActive, null),
            (
              'Location',
              shown.place == 'Not available'
                  ? shown.place
                  : '${shown.place} (approx.)',
              null,
            ),
            if (security.isPreview)
              (
                'Sign-in method',
                security.twoFactor ? 'Password + 2FA code' : 'Password',
                null,
              ),
          ]),
        ),
        const SizedBox(height: 4),
        const _SectionTitle('Recent login activity'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 5),
          child: events.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No login activity to show yet.',
                    textAlign: TextAlign.center,
                    style: _inter(vh.textSecondary, 9, FontWeight.w400),
                  ),
                )
              : Column(
                  children: [
                    for (final (index, event) in events.take(4).indexed) ...[
                      if (index > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 24,
                          color: vh.border,
                        ),
                      _LoginRow(event),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 12),
        const _InfoNote(
          icon: Icons.warning_rounded,
          color: _draft,
          background: _paleOrange,
          title: 'Not you? Secure your account',
          lines: ['Change your password and review all active sessions.'],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _DangerButton(
                label: shown.isCurrent ? 'Log Out This Device' : 'Log Out Device',
                icon: Icons.logout_rounded,
                onPressed: () => _signOut(context, ref, shown),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SoftButton(
                label: 'Change Password',
                icon: Icons.vpn_key_outlined,
                height: 40,
                onPressed: () => _openScreen(context, 'GS29'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _GoldTextButton('Back to Sessions', onPressed: () => _back(context)),
      ],
    );
  }
}

class _LoginRow extends StatelessWidget {
  const _LoginRow(this.event);
  final SecurityEvent event;

  @override
  Widget build(BuildContext context) {
    final blocked = event.kind == EventKind.blocked;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          _RoundIcon(
            blocked ? Icons.close_rounded : Icons.check_rounded,
            size: 16,
            iconSize: 10,
            color: blocked ? _red : _online,
            background: blocked ? _paleRed : _paleGreen,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${event.time} · ${event.details}',
              style: _inter(context.vh.textPrimary, 8.5, FontWeight.w600),
            ),
          ),
          const SizedBox(width: 6),
          blocked
              ? const _Tag('BLOCKED', _red, _paleRed)
              : const _Tag('OK', _online, _paleGreen),
        ],
      ),
    );
  }
}

// GS39 · Security Activity History (390 x 844).
class SecurityActivityScreen extends ConsumerStatefulWidget {
  const SecurityActivityScreen({super.key});

  @override
  ConsumerState<SecurityActivityScreen> createState() =>
      _SecurityActivityScreenState();
}

class _SecurityActivityScreenState
    extends ConsumerState<SecurityActivityScreen> {
  var _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final kind = switch (_filter) {
      'Sign-ins' => EventKind.signIn,
      'Changes' => EventKind.change,
      'Blocked' => EventKind.blocked,
      _ => null,
    };
    final events = [
      for (final event in ref.watch(securityProvider).activity)
        if (kind == null || event.kind == kind) event,
    ];

    return _SettingsPage(
      title: 'Security Activity',
      subtitle: 'Recent security events',
      children: [
        _Chips(
          options: const ['All', 'Sign-ins', 'Changes', 'Blocked'],
          selected: _filter,
          onSelected: (value) => setState(() => _filter = value),
        ),
        const SizedBox(height: 12),
        if (events.isEmpty)
          _Panel(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Text(
              'No activity to show yet.',
              textAlign: TextAlign.center,
              style: _inter(vh.textSecondary, 9.5, FontWeight.w400),
            ),
          )
        else
          _RowGroup([
            for (final event in events)
              _SettingRow(
                icon: switch (event.kind) {
                  EventKind.signIn => Icons.login_rounded,
                  EventKind.change => Icons.vpn_key_outlined,
                  EventKind.blocked => Icons.block_rounded,
                },
                title: event.title,
                subtitle: '${event.time} · ${event.details}',
                danger: event.kind == EventKind.blocked,
                trailing: event.kind == EventKind.blocked
                    ? const _Tag('BLOCKED', _red, _paleRed)
                    : const SizedBox(),
                onTap: event.kind == EventKind.change
                    ? () => _openScreen(context, 'GS28')
                    : () => _openScreen(context, 'GS36'),
              ),
          ]),
        const SizedBox(height: 12),
        _BlueNote(
          title: 'Something wrong?',
          lines: const [
            'Change your password, then report the activity to us.',
          ],
        ),
        const SizedBox(height: 20),
        _DangerButton(
          label: 'Report Suspicious Activity',
          icon: Icons.outlined_flag_rounded,
          onPressed: () => _openScreen(context, 'GS11'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Shared parts

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(
    this.icon, {
    required this.size,
    required this.color,
    required this.background,
    this.iconSize,
  });
  final IconData icon;
  final double size;
  final double? iconSize;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: iconSize ?? size * 0.48, color: color),
    );
  }
}

/// Green tick inside a pale ring.
class _BigTick extends StatelessWidget {
  const _BigTick({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration:
            const BoxDecoration(color: _paleGreen, shape: BoxShape.circle),
        child: _RoundIcon(
          Icons.check_rounded,
          size: size * 0.72,
          color: _white,
          background: _green,
        ),
      ),
    );
  }
}

class _BlueNote extends StatelessWidget {
  const _BlueNote({required this.title, required this.lines});
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => _InfoNote(
        icon: Icons.info_outline_rounded,
        color: context.vh.brandBlue,
        background: context.vh.bgSurfaceBlue,
        textColor: context.vh.textSecondary,
        title: title,
        lines: lines,
      );
}

/// Gold button without an icon.
class _GoldTextButton extends StatelessWidget {
  const _GoldTextButton(this.label, {required this.onPressed});
  final String label;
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
          child: _ButtonLabel(label, color: _ink),
        ),
      ),
    );
  }
}

/// Pale red button.
class _DangerButton extends StatelessWidget {
  const _DangerButton({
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
      color: _paleRed,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF6C9C9)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: _ButtonLabel(
          label,
          color: _red,
          icon: icon,
          size: 9.3,
          height: 40,
        ),
      ),
    );
  }
}

/// Asks before something is removed. True when the person agrees.
Future<bool> _confirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String action,
  Widget? child,
}) async {
  final sure = await showVhSheet<bool>(
    context: context,
    builder: (sheet) => _SheetBody(
      icon: icon,
      color: _orange,
      background: _paleOrange,
      title: title,
      message: message,
      action: action,
      onAction: () => Navigator.of(sheet).pop(true),
      child: child,
    ),
  );
  return sure ?? false;
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
    this.child,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    void close() => Navigator.of(context).pop();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 20),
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
            SizedBox(
              height: 56,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: _RoundIcon(
                        icon,
                        size: 46,
                        color: color,
                        background: background,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Material(
                      color: vh.bgSurface,
                      shape: const CircleBorder(),
                      child: _IconTap(
                        icon: Icons.close_rounded,
                        label: 'Close',
                        color: vh.textPrimary,
                        onTap: close,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: _inter(vh.textPrimary, 14, FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              textAlign: TextAlign.center,
              style: _inter(vh.textSecondary, 8.8, FontWeight.w400),
            ),
            if (child case final content?) ...[
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: content,
              ),
            ],
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: const Color(0xFFE11D48),
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onAction,
                      child: _ButtonLabel(action, color: _white, size: 9.5),
                    ),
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
