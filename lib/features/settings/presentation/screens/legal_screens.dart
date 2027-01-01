// Policies, About and Version pages: GS19 to GS27.
part of 'settings_screens.dart';

// Update these for each release. The version itself is in app_config.dart; keep
// both the same as the "version:" line in pubspec.yaml.
const _appBuild = '1';
const _released = '23 Dec 2026';
const _whatsNew = [
  'New General Settings and Help Center',
  'Dark Mode across all Vocalhive modules',
  'Account management, data export and deletion flow',
];

// PLACEHOLDERS — replace with the real addresses before release.
const _supportEmail = 'support@vocalhive.example';
const _website = 'www.vocalhive.example';

Future<void> _copy(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) _notice(context, 'Copied $text');
}

class _Policy {
  const _Policy(this.title, this.sections, {this.hasButton = false});
  final String title;

  /// Heading and text of each part.
  final List<(String, String)> sections;
  final bool hasButton;
}

// DRAFT TEXT — a lawyer should supply the final wording before release.
const _legal = 'Final wording is pending legal approval.';
const _rules = 'Final rules are pending approval.';
const _wording = 'Final wording is pending approval.';

const _policies = <String, _Policy>{
  'GS19': _Policy('Terms of Use', hasButton: true, [
    (
      'User responsibilities',
      'Draft: This section will set out what users must do to keep their '
          'account secure and accurate. $_legal',
    ),
    (
      'Acceptable platform usage',
      'Draft: This section will list permitted and prohibited uses of '
          'Vocalhive. $_legal',
    ),
    (
      'Content ownership and usage',
      'Draft: This section will explain who owns posted content and how '
          'Vocalhive may use it. $_legal',
    ),
    (
      'Music and creator rights',
      'Draft: This section will cover rights in uploaded music, recordings and '
          'creator works. $_legal',
    ),
    (
      'Virtual gifts and coin usage',
      'Draft: This section will explain how V-Coins and virtual gifts work and '
          'when they can be used. $_legal',
    ),
    (
      'Payments and transactions',
      'Draft: This section will describe payment rules, fees and transaction '
          'records. $_legal',
    ),
    (
      'Account suspension and termination',
      'Draft: This section will explain when accounts may be restricted, '
          'suspended or closed. $_legal',
    ),
    (
      'Dispute resolution',
      'Draft: This section will describe how complaints and disputes are '
          'handled. $_legal',
    ),
    (
      'Policy updates',
      'Draft: This section will explain how changes to these terms are '
          'announced. $_legal',
    ),
  ]),
  'GS20': _Policy('Privacy Policy', hasButton: true, [
    (
      'Personal information collection',
      'Draft: This section will list the personal data Vocalhive collects, such '
          'as profile, contact and usage data. $_legal',
    ),
    (
      'Information usage',
      'Draft: This section will explain why data is used, for example to run '
          'features, secure accounts and improve the app. $_legal',
    ),
    (
      'Data storage',
      'Draft: This section will describe where and how account data is stored '
          'and protected. $_legal',
    ),
    (
      'Information sharing',
      'Draft: This section will explain when data may be shared with service '
          'providers or authorities. $_legal',
    ),
    (
      'Cookies and tracking technologies',
      'Draft: This section will describe cookies and similar tools used in the '
          'app and on the website. $_legal',
    ),
    (
      'User privacy rights',
      'Draft: This section will explain how users can access, correct or export '
          'their data. $_legal',
    ),
    (
      'Data retention',
      'Draft: This section will set out how long different types of data are '
          'kept. $_legal',
    ),
    (
      'Account and personal data deletion',
      'Draft: This section will explain how to request account deletion and '
          'what happens to data. $_legal',
    ),
    (
      'Contact for privacy enquiries',
      'Draft: Privacy questions can be sent to privacy@vocalhive.example. Final '
          'contact details are pending approval.',
    ),
  ]),
  'GS21': _Policy('Community Guidelines', hasButton: true, [
    ('User conduct', 'Draft: Treat other members with respect. $_rules'),
    (
      'Music and content publishing',
      'Draft: Publish only content you own or have permission to share. $_rules',
    ),
    (
      'Live streaming',
      'Draft: Live streams must follow the same rules as posted content. '
          '$_rules',
    ),
    (
      'Harassment and abuse',
      'Draft: Harassment, threats and hate speech are not allowed. $_rules',
    ),
    (
      'Copyright infringement',
      'Draft: Do not upload content that infringes copyright. $_rules',
    ),
    (
      'Fraudulent activities',
      'Draft: Fraud, scams and fake coin or gift offers are not allowed. '
          '$_rules',
    ),
    (
      'Digital gifting',
      'Draft: Gifts and coins must be used honestly and without pressure. '
          '$_rules',
    ),
    (
      'Reporting inappropriate content',
      'Draft: Use Report on any post, stream or profile. Final process is '
          'pending approval.',
    ),
  ]),
  'GS22': _Policy('Copyright Policy', [
    (
      'Ownership of content',
      'Draft: Creators keep ownership of original work they publish. $_legal',
    ),
    (
      'Reporting copyright infringement',
      'Draft: Rights holders can send a takedown request with the work details. '
          '$_legal',
    ),
    (
      'Information required in a report',
      'Draft: A report should identify the work, the infringing content and the '
          'reporter. $_legal',
    ),
    (
      'Counter-notification',
      'Draft: Users may reply if content was removed by mistake. $_legal',
    ),
    (
      'Repeat infringers',
      'Draft: Accounts with repeated valid claims may be restricted. $_legal',
    ),
    (
      'Copyright contact',
      'Draft: Copyright enquiries: copyright@vocalhive.example. Final contact '
          'details are pending approval.',
    ),
  ]),
  'GS23': _Policy('Content Reporting Policy', [
    (
      'How to report content',
      'Draft: Use the Report option on posts, comments, live streams, profiles '
          'and messages. $_wording',
    ),
    (
      'Report categories',
      'Draft: Categories include safety, harassment, spam, fraud and copyright. '
          '$_wording',
    ),
    (
      'Review process',
      'Draft: Reports are reviewed by the Trust & Safety team. $_wording',
    ),
    (
      'Possible outcomes',
      'Draft: Outcomes may include no action, content removal or account '
          'limits. $_wording',
    ),
    (
      'Appeals',
      'Draft: Users can appeal a decision from the notification they receive. '
          '$_wording',
    ),
    (
      'Urgent safety reports',
      'Draft: Immediate danger should be reported to local authorities first. '
          '$_wording',
    ),
  ]),
  'GS24': _Policy('Refund & Cancellation Policy', [
    (
      'Coin purchases',
      'Draft: Rules for unused V-Coin purchases will be listed here. $_wording',
    ),
    (
      'Bill payments and airtime',
      'Draft: Rules for failed or pending bill payments will be listed here. '
          '$_wording',
    ),
    (
      'Subscriptions and studio plans',
      'Draft: Cancellation and renewal rules will be listed here. $_wording',
    ),
    (
      'Contest and event fees',
      'Draft: Entry fee and cancellation rules will be listed here. $_wording',
    ),
    (
      'How to request a refund',
      'Draft: Send a request from Report a Payment or Wallet Issue with the '
          'transaction ID. $_wording',
    ),
    (
      'Processing times',
      'Draft: Refund timing depends on the payment method. $_wording',
    ),
  ]),
  'GS25': _Policy('Cookie Policy', [
    (
      'What cookies are',
      'Draft: Cookies are small files stored on your device to remember '
          'settings. $_wording',
    ),
    (
      'Cookies we use',
      'Draft: Essential, preference, security and analytics categories will be '
          'listed here. $_wording',
    ),
    (
      'Analytics and measurement',
      'Draft: Measurement tools help us understand app performance. $_wording',
    ),
    (
      'Managing cookies',
      'Draft: You can clear or block cookies in your device or browser '
          'settings. $_wording',
    ),
    (
      'Updates to this policy',
      'Draft: Changes will be posted on this page with a new update date. '
          '$_wording',
    ),
  ]),
};

// GS19 to GS25 · one page for every policy (390 x 844).
class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key, required this.code});

  /// GS code of the policy, for example GS19.
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final policy = _policies[code] ?? _policies.values.first;

    return _SettingsPage(
      title: policy.title,
      subtitle: 'Draft for review · $_policiesUpdated',
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
          decoration: BoxDecoration(
            color: _paleOrange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(CupertinoIcons.doc_text, size: 14, color: _draft),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'DRAFT — for design review only. Not an approved policy and '
                  'not legally binding.',
                  style: _inter(_ink, 8.3, FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.doc_text,
                  size: 14,
                  color: vh.brandBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      policy.title,
                      style: _inter(vh.textPrimary, 11, FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Draft v0.1 · $_policiesUpdated',
                      style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                    ),
                  ],
                ),
              ),
              _draftTag,
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, (heading, text))
                  in policy.sections.indexed) ...[
                if (index > 0)
                  Divider(height: 15, thickness: 1, color: vh.border),
                Semantics(
                  header: true,
                  child: Text(
                    '${index + 1}. $heading',
                    style: _inter(vh.textPrimary, 9.3, FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: _inter(vh.textSecondary, 8.3, FontWeight.w400)
                      .copyWith(height: 1.3),
                ),
              ],
            ],
          ),
        ),
        if (policy.hasButton) ...[
          const SizedBox(height: 26),
          _GoldButton(
            label: 'I Understand',
            icon: Icons.check_rounded,
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(Routes.settingsHelp),
          ),
        ],
        const SizedBox(height: 14),
        const _FootNote(
          'Draft v0.1 · $_policiesUpdated · Final text pending approval',
        ),
      ],
    );
  }
}

/// App logo on a white rounded square.
class _LogoTile extends StatelessWidget {
  const _LogoTile(this.size);
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.vh.border),
      ),
      child: Image.asset(
        'assets/images/vocalhive-logo-official.png',
        fit: BoxFit.contain,
        semanticLabel: 'Vocalhive logo',
      ),
    );
  }
}

// GS26 · About Vocalhive (390 x 844).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    const version = 'v${AppConfig.appVersion}';
    void open(String code) => _openScreen(context, code);

    return _SettingsPage(
      title: 'About Vocalhive',
      subtitle: 'Version $version · build $_appBuild',
      children: [
        const Center(child: _LogoTile(84)),
        const SizedBox(height: 11),
        Text(
          AppConfig.appName,
          textAlign: TextAlign.center,
          style: _inter(vh.textPrimary, 16, FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          AppConfig.appTagline,
          textAlign: TextAlign.center,
          style: _inter(const Color(0xFFD97706), 8.8, FontWeight.w500),
        ),
        const SizedBox(height: 7),
        Center(
          child: Container(
            constraints: const BoxConstraints(minWidth: 124, minHeight: 20),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Version $version · Build $_appBuild',
              textAlign: TextAlign.center,
              style: _inter(vh.brandBlue, 7.8, FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 14),
          child: Text(
            'Vocalhive is a music and creator platform. Share music and videos, '
            'create with Vocal Studio, book DJs on Mixhive, enter the VR Music '
            'Contest and manage your wallet in one app.',
            style: _inter(vh.textPrimary, 8.8, FontWeight.w400)
                .copyWith(height: 1.4),
          ),
        ),
        const SizedBox(height: 12),
        _RowGroup([
          _SettingRow(
            icon: Icons.language_rounded,
            title: 'Official website',
            subtitle: _website,
            trailing: const _ActionText('Open'),
            // When the site is live, open it here with url_launcher.
            onTap: () => _notice(context, 'Our website is coming soon.'),
          ),
          _SettingRow(
            icon: Icons.mail_outline_rounded,
            title: 'Contact',
            subtitle: _supportEmail,
            trailing: const _ActionText('Copy'),
            onTap: () => _copy(context, _supportEmail),
          ),
          _SettingRow(
            icon: CupertinoIcons.doc_text,
            title: 'Terms of Use',
            subtitle: 'Draft · $_policiesUpdated',
            onTap: () => open('GS19'),
          ),
          _SettingRow(
            icon: Icons.verified_user,
            title: 'Privacy Policy',
            subtitle: 'Draft · $_policiesUpdated',
            onTap: () => open('GS20'),
          ),
          _SettingRow(
            icon: Icons.people,
            title: 'Community Guidelines',
            subtitle: 'Draft · $_policiesUpdated',
            onTap: () => open('GS21'),
          ),
          _SettingRow(
            icon: Icons.info_outline_rounded,
            title: 'Version Information',
            subtitle: 'Build $_appBuild · release notes',
            onTap: () => open('GS27'),
          ),
        ]),
        const SizedBox(height: 20),
        const _Copyright(),
        const SizedBox(height: 5),
        const _FootNote(
          'Company and registration details are draft and pending approval.',
        ),
      ],
    );
  }
}

class _Copyright extends StatelessWidget {
  const _Copyright();

  @override
  Widget build(BuildContext context) => Text(
        '© 2026 Vocalhive. All rights reserved.',
        textAlign: TextAlign.center,
        style: _inter(context.vh.textSecondary, 8.3, FontWeight.w600),
      );
}

// GS27 · Version Information (390 x 844).
class VersionScreen extends StatelessWidget {
  const VersionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    const version = 'v${AppConfig.appVersion}';
    void open(String code) => _openScreen(context, code);

    return _SettingsPage(
      title: 'Version Information',
      subtitle: 'App release and update status',
      children: [
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
          child: Row(
            children: [
              const _LogoTile(68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConfig.appName,
                      style: _inter(vh.textPrimary, 13, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version $version',
                      style: _inter(vh.brandBlue, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Build $_appBuild · Released $_released',
                      style: _inter(vh.textSecondary, 8.3, FontWeight.w400),
                    ),
                    const SizedBox(height: 6),
                    const _Tag('✓  UP TO DATE', _online, _paleGreen),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SoftButton(
          label: 'Check for Updates',
          icon: Icons.sync_rounded,
          height: 40,
          // Ask the server for the newest version here when it can answer.
          onPressed: () =>
              _notice(context, 'Update checks are coming soon.'),
        ),
        const SizedBox(height: 4),
        const _SectionTitle('App details'),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
          child: _KeyValues([
            ('App version', version, null),
            ('Build number', _appBuild, null),
            ('Release channel', 'Stable', null),
            ('Platform', _platformName(), null),
            ('Last updated', _released, null),
          ]),
        ),
        const SizedBox(height: 4),
        const _SectionTitle("What's new in $version"),
        _Panel(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 1),
          child: Column(
            children: [
              for (final item in _whatsNew)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: vh.brandBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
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
        const SizedBox(height: 12),
        _RowGroup([
          _SettingRow(
            icon: Icons.info_outline_rounded,
            title: 'About Vocalhive',
            subtitle: 'App description and official links',
            onTap: () => open('GS26'),
          ),
          _SettingRow(
            icon: CupertinoIcons.doc_text,
            title: 'Terms of Use',
            subtitle: 'Draft · $_policiesUpdated',
            onTap: () => open('GS19'),
          ),
          _SettingRow(
            icon: Icons.verified_user,
            title: 'Privacy Policy',
            subtitle: 'Draft · $_policiesUpdated',
            onTap: () => open('GS20'),
          ),
        ]),
        const SizedBox(height: 16),
        const _Copyright(),
      ],
    );
  }
}