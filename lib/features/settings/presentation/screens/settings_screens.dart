// General Settings GS01-GS60 (Figma page Vocalhive 2:2).
// GS02 General Settings, GS09 Help Center, GS07 Appearance (light/dark/system), Account, Security, Privacy, Help,
// Legal, plus the shared catalog route for every other GS frame.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_preferences.dart';
import '../../../../core/catalog/catalog_screen.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/data/figma_frames.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_media.dart';
import '../../../auth/domain/auth_models.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';

// These two files belong to this one and must sit in the same folder.
part 'support_screens.dart';
part 'legal_screens.dart';

// DEMO DATA — replace when the profile and support endpoints are available.
const _profileName = 'Ada Vibes';
const _profileHandle = '@adavibes';
const _profilePhoto = 'assets/images/profile-ada.jpg';
const _twoFactorOn = false;
const _policiesUpdated = 'Updated 23 Dec 2026';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _ink = Color(0xFF0B1B3F);
const _draft = Color(0xFFB45309);
const _paleOrange = Color(0xFFFFF4E5);
const _paleGreen = Color(0xFFE7F7EF);
const _draftTag = _Tag('DRAFT', _draft, _paleOrange);
const _online = Color(0xFF15803D);

/// Inter at an exact Figma size, with the variable font's weight axis set.
/// Texts under 8 px in the design are a little larger here, for readability.
TextStyle _inter(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

/// Opens the built screen for a GS code. Codes without a screen yet open the
/// placeholder catalog page.
Widget settingsScreenFor(String code, {Object? extra}) => switch (code) {
      'GS10' => const CustomerSupportScreen(),
      'GS11' => const SubmitTicketScreen(),
      'GS12' => TicketScreen(view: extra is TicketView ? extra : null),
      'GS13' => const SupportRequestsScreen(),
      'GS14' => const SupportStatesScreen(),
      'GS15' => const FaqScreen(),
      'GS16' => const LiveChatScreen(),
      'GS17' => const ReportProblemScreen(),
      'GS18' => const ReportPaymentScreen(),
      'GS19' || 'GS20' || 'GS21' || 'GS22' || 'GS23' || 'GS24' || 'GS25' =>
        PolicyScreen(code: code),
      'GS26' => const AboutScreen(),
      'GS27' => const VersionScreen(),
      _ => FigmaCatalogScreen(module: 'settings', code: code),
    };

void _openScreen(BuildContext context, String code) =>
    context.push('/settings/screen/$code');

void _notice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

// GS02 · General Settings — Figma frame 319:16649 (390 x 844).
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final theme = switch (ref.watch(appPreferencesProvider).themeMode) {
      ThemeMode.light => 'White',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };

    return _SettingsPage(
      title: 'General Settings',
      subtitle: 'Manage your Vocalhive experience',
      children: [
        const _ProfileCard(),
        const _SectionTitle('Preferences'),
        _RowGroup([
          _SettingRow(
            icon: Icons.translate_rounded,
            title: 'Language Settings',
            subtitle: 'App language · English (UK)',
            onTap: () => _openScreen(context, 'GS05'),
          ),
          _SettingRow(
            icon: CupertinoIcons.moon_fill,
            title: 'Appearance & Theme',
            subtitle: 'White, dark or system default',
            value: theme,
            onTap: () => context.push(Routes.settingsAppearance),
          ),
        ]),
        const _SectionTitle('Support & legal'),
        _RowGroup([
          _SettingRow(
            icon: Icons.help_outline_rounded,
            title: 'Help Center',
            subtitle: 'Customer support, policies and legal',
            onTap: () => context.push(Routes.settingsHelp),
          ),
          _SettingRow(
            icon: Icons.info_outline_rounded,
            title: 'About Vocalhive',
            subtitle: 'Version v${AppConfig.appVersion}',
            onTap: () => _openScreen(context, 'GS26'),
          ),
        ]),
        const _SectionTitle('Security & privacy'),
        _RowGroup([
          _SettingRow(
            icon: Icons.verified_user,
            title: 'Security Settings',
            subtitle: 'Password, 2FA and active devices',
            value: _twoFactorOn ? '2FA on' : '2FA off',
            valueColor: _twoFactorOn ? _online : const Color(0xFFD97706),
            onTap: () => context.push(Routes.settingsSecurity),
          ),
          _SettingRow(
            icon: Icons.lock,
            title: 'Privacy Settings',
            subtitle: 'Visibility, messages and activity',
            onTap: () => context.push(Routes.settingsPrivacy),
          ),
        ]),
        const _SectionTitle('Account'),
        _RowGroup([
          _SettingRow(
            icon: Icons.person,
            title: 'Account Management',
            subtitle: 'Email, phone, data and account status',
            onTap: () => context.push(Routes.settingsAccount),
          ),
        ]),
        const SizedBox(height: 14),
        Text(
          'Vocalhive v${AppConfig.appVersion}',
          textAlign: TextAlign.center,
          style: _inter(vh.textSecondary, 8, FontWeight.w400),
        ),
      ],
    );
  }
}

// GS09 · Help Center (390 x 844).
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(String code) => _openScreen(context, code);

    final openTickets = [
      for (final ticket
          in ref.watch(supportRequestsProvider).value ?? const <SupportTicket>[])
        if (!ticket.resolved) ticket,
    ];
    return _SettingsPage(
      title: 'Help Center',
      subtitle: 'Support, policies and app information',
      children: [
        _HelpBanner(
          title: 'How can we help?',
          message: 'We usually reply within 24 hours.',
          button: 'Contact Support',
          onTap: () => open('GS10'),
        ),
        const _SectionTitle('Support'),
        _RowGroup([
          _SettingRow(
            icon: Icons.headphones_rounded,
            title: 'Customer Support',
            subtitle: 'Contact, report a problem and track requests',
            onTap: () => open('GS10'),
          ),
          _SettingRow(
            icon: CupertinoIcons.ticket_fill,
            title: 'Submit a Support Ticket',
            subtitle: 'Tell us what happened and attach files',
            onTap: () => open('GS11'),
          ),
          _SettingRow(
            icon: CupertinoIcons.tray,
            title: 'Track Support Requests',
            subtitle: switch (openTickets.length) {
              0 => 'No open tickets',
              1 => '1 open ticket · ${openTickets.first.reference}',
              final count => '$count open tickets',
            },
            tag: openTickets.isEmpty
                ? null
                : _Tag(
                    '${openTickets.length} OPEN',
                    context.vh.brandBlue,
                    context.vh.bgSurfaceBlue,
                  ),
            onTap: () => open('GS13'),
          ),
          _SettingRow(
            icon: Icons.sms,
            title: 'Live Chat Support',
            subtitle: 'Chat with an agent · Online now',
            tag: const _Tag('ONLINE', _online, _paleGreen),
            onTap: () => open('GS16'),
          ),
          _SettingRow(
            icon: Icons.help_outline_rounded,
            title: 'FAQs',
            subtitle: 'Quick answers to common questions',
            onTap: () => open('GS15'),
          ),
        ]),
        const _SectionTitle(
          'Policies & legal',
          note: 'Drafts · $_policiesUpdated',
        ),
        _RowGroup([
          _SettingRow(
            icon: CupertinoIcons.doc_text,
            title: 'Terms of Use',
            subtitle: 'User rules, content, coins & payments',
            tag: _draftTag,
            onTap: () => open('GS19'),
          ),
          _SettingRow(
            icon: Icons.verified_user,
            title: 'Privacy Policy',
            subtitle: 'Data collection, storage & your rights',
            tag: _draftTag,
            onTap: () => open('GS20'),
          ),
          _SettingRow(
            icon: Icons.people,
            title: 'Community Guidelines',
            subtitle: 'Conduct, live streams & gifting',
            tag: _draftTag,
            onTap: () => open('GS21'),
          ),
          _SettingRow(
            icon: CupertinoIcons.book,
            title: 'More policies & legal',
            subtitle: 'Copyright, reporting, refunds, cookies',
            onTap: () => context.push(Routes.settingsLegal),
          ),
        ]),
      ],
    );
  }
}

/// Brand header, page title and bottom bar shared by the pages in these files.
class _SettingsPage extends ConsumerWidget {
  const _SettingsPage({
    required this.title,
    required this.subtitle,
    required this.children,
    this.action,
    this.footer,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// Sits at the right of the title.
  final Widget? action;

  /// Stays above the bottom bar while the page scrolls.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Scaffold(
        backgroundColor: vh.bgSurface,
        bottomNavigationBar: VhBottomNav(
          currentIndex: 3,
          onTap: (index) => context.go(
            const [
              Routes.home,
              Routes.discover,
              Routes.contests,
              Routes.more,
            ][index],
          ),
          onCreate: () => showCreateSheet(context),
        ),
        body: Column(
          children: [
            ColoredBox(
              color: vh.bgBase,
              child: SafeArea(
                bottom: false,
                child: _BrandHeader(
                  unread: ref.watch(unreadNotificationsProvider),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.more),
                    constraints:
                        const BoxConstraints.tightFor(width: 34, height: 40),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      CupertinoIcons.chevron_back,
                      size: 18,
                      color: vh.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: _inter(vh.textPrimary, 14, FontWeight.w700),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          style: _inter(
                            vh.textSecondary,
                            8.5,
                            FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (action case final widget?) widget,
                ],
              ),
            ),
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                children: children,
              ),
            ),
            if (footer case final widget?) widget,
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            Image.asset(
              'assets/images/logob.png',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stack) =>
                  const SizedBox(width: 40),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConfig.appName,
                      style: _inter(vh.brandBlue, 20.3, FontWeight.w700),
                    ),
                    Text(
                      AppConfig.appTagline,
                      style: _inter(vh.textSecondary, 8.4, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
            Semantics(
              button: true,
              label: 'Notifications, $unread unread',
              excludeSemantics: true,
              onTap: () => context.push(Routes.notifications),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push(Routes.notifications),
                child: SizedBox(
                  width: 40,
                  height: 42,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 27,
                        color: vh.textPrimary,
                      ),
                      if (unread > 0)
                        Positioned(
                          top: 2,
                          right: 3,
                          child: Container(
                            height: 13,
                            constraints: const BoxConstraints(minWidth: 13),
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: vh.liveRed,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              unread > 9 ? '9+' : '$unread',
                              textScaler: TextScaler.noScaling,
                              style: _inter(_white, 7.5, FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Your profile',
              child: GestureDetector(
                onTap: () => context.push(Routes.profile),
                child: const _RingPhoto(size: 38, ring: 2, gap: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile photo inside a gold ring.
class _RingPhoto extends StatelessWidget {
  const _RingPhoto({required this.size, required this.ring, required this.gap});
  final double size;
  final double ring;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFF5A50F), Color(0xFFFBBF2F)],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(gap),
        decoration: BoxDecoration(color: vh.bgBase, shape: BoxShape.circle),
        child: ClipOval(
          child: Image.asset(
            _profilePhoto,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stack) => ColoredBox(
              color: vh.bgSurfaceBlue,
              child: Icon(Icons.person, size: size / 2, color: vh.brandBlue),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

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
        onTap: () => context.push(Routes.profile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
          child: Row(
            children: [
              const _RingPhoto(size: 52, ring: 3.5, gap: 2.5),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _profileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(vh.textPrimary, 12, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle, size: 13, color: vh.brandBlue),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _profileHandle,
                      style: _inter(vh.textSecondary, 9, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpBanner extends StatelessWidget {
  const _HelpBanner({
    required this.title,
    required this.message,
    required this.button,
    required this.onTap,
  });
  final String title;
  final String message;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 78),
      padding: const EdgeInsets.fromLTRB(12, 9, 36, 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment(-0.35, 1),
          end: Alignment(0.35, -1),
          colors: [Color(0xFF1D3FA8), Color(0xFF3B6CF2)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _inter(_white, 13, FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: _inter(
                    _white.withValues(alpha: 0.9),
                    8.5,
                    FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: _white,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: Container(
                      width: 124,
                      constraints: const BoxConstraints(minHeight: 25),
                      alignment: Alignment.center,
                      child: Text(
                        button,
                        style: _inter(
                          const Color(0xFF0B1F4B),
                          9,
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headphones_rounded,
              size: 22,
              color: _white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.note});
  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final details = note;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 7),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 11,
            decoration: BoxDecoration(
              color: _amber,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
            ),
          ),
          if (details != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                details,
                style: _inter(vh.brandBlue, 8.2, FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

/// White card that holds rows with a thin line between them.
class _RowGroup extends StatelessWidget {
  const _RowGroup(this.rows);
  final List<Widget> rows;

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
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 13,
                endIndent: 13,
                color: vh.border,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.value,
    this.valueColor,
    this.tag,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Current choice, shown before the arrow.
  final String? value;
  final Color? valueColor;
  final Widget? tag;

  /// Replaces the arrow.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final current = value;
    final badge = tag;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 51),
        padding: const EdgeInsets.fromLTRB(11, 8, 8, 8),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: vh.bgSurfaceBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: vh.brandBlue),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              badge,
              const SizedBox(width: 24),
            ],
            if (current != null) ...[
              const SizedBox(width: 8),
              Text(
                current,
                style: _inter(
                  valueColor ?? vh.brandBlue,
                  9,
                  FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
            ],
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: vh.textSecondary,
                ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color, this.background);
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(label, style: _inter(color, 7.3, FontWeight.w700)),
    );
  }
}

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final mode = ref.watch(themeModeProvider);
    final controller = ref.read(appPreferencesProvider.notifier);
    const options = <(ThemeMode, String, String, IconData)>[
      (ThemeMode.system, 'System', 'Follow the device setting', Icons.brightness_auto_outlined),
      (ThemeMode.light, 'Light', 'White and soft blue surfaces', Icons.light_mode_outlined),
      (ThemeMode.dark, 'Dark', 'Deep navy surfaces for low light', Icons.dark_mode_outlined),
    ];
    return Scaffold(
      appBar: const VhTopBar(title: 'Appearance', subtitle: 'GS07 · Appearance & Theme'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                onTap: () => controller.setThemeMode(o.$1),
                child: Row(
                  children: [
                    Icon(o.$4, color: vh.brandBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.$2, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text(o.$3, style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Icon(
                      mode == o.$1 ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: mode == o.$1 ? vh.brandBlue : vh.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const VhBanner(isError: false, message: 'The theme choice is saved on this device and persists after you restart the app.'),
        ],
      ),
    );
  }
}

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final auth = ref.watch(authStateProvider);
    final email = auth is AuthAuthenticated ? auth.session.member.email : 'Not signed in';
    final name = auth is AuthAuthenticated ? auth.session.member.fullName : 'Vocalhive user';
    return Scaffold(
      appBar: const VhTopBar(title: 'Account', subtitle: 'GS44-GS60 · Profile, account and sign out'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 4),
                Text(email, style: VhTypography.caption(vh.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Edit account information', subtitle: 'GS45', icon: Icons.edit_outlined, onTap: () => context.push('/settings/screen/GS45')),
                VhListTile(title: 'Change e-mail address', subtitle: 'GS46', icon: Icons.alternate_email, onTap: () => context.push('/settings/screen/GS46')),
                VhListTile(title: 'Change phone number', subtitle: 'GS47', icon: Icons.phone_iphone, onTap: () => context.push('/settings/screen/GS47')),
                VhListTile(title: 'Connected accounts', subtitle: 'GS48', icon: Icons.link, onTap: () => context.push('/settings/screen/GS48')),
                VhListTile(title: 'Download my data', subtitle: 'GS49-GS50', icon: Icons.download_outlined, onTap: () => context.push('/settings/screen/GS49')),
                VhListTile(title: 'Deactivate or delete account', subtitle: 'GS51-GS60', icon: Icons.delete_outline, onTap: () => context.push('/settings/screen/GS51')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: 'Sign out',
            icon: Icons.logout,
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go(Routes.welcome);
            },
          ),
          const SizedBox(height: 8),
          Text('Sign out removes the saved session tokens and returns to the Welcome screen.', style: VhTypography.caption(vh.textMuted)),
        ],
      ),
    );
  }
}

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPin = ref.watch(walletControllerProvider.select((s) => s.pinHash != null));
    return Scaffold(
      appBar: const VhTopBar(title: 'Security', subtitle: 'GS28-GS39 · PIN and sessions'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(
                  title: hasPin ? 'Change transaction PIN' : 'Set transaction PIN',
                  subtitle: 'Demo only · stored on this device, not sent to the server',
                  icon: Icons.pin_outlined,
                  onTap: () => context.push(Routes.pin),
                ),
                VhListTile(title: 'Change password', subtitle: 'GS29-GS31', icon: Icons.password_outlined, onTap: () => context.push('/settings/screen/GS29')),
                VhListTile(title: 'Two-factor authentication', subtitle: 'GS32-GS35 · Managed by the backend account', icon: Icons.verified_user_outlined, onTap: () => context.push('/settings/screen/GS32')),
                VhListTile(title: 'Active devices & sessions', subtitle: 'GS36-GS38 · Sign out of other devices', icon: Icons.devices_outlined, onTap: () => context.push('/settings/screen/GS36')),
                VhListTile(title: 'Security activity history', subtitle: 'GS39', icon: Icons.history, onTap: () => context.push('/settings/screen/GS39')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const VhBanner(isError: false, message: 'The PIN is a local demo lock for wallet purchases. Real authentication uses the backend token session.'),
        ],
      ),
    );
  }
}

class _InfoListScreen extends ConsumerWidget {
  const _InfoListScreen({
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<(String, String, IconData, String)> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: VhTopBar(title: title, subtitle: subtitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final item in items)
                  VhListTile(title: item.$1, subtitle: item.$2, icon: item.$3, onTap: () => context.push('/settings/screen/${item.$4}')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoListScreen(
      title: 'Privacy',
      subtitle: 'GS40-GS43 · Privacy controls',
      items: [
        ('Privacy settings', 'GS40', Icons.lock_outline, 'GS40'),
        ('Audience selector', 'GS41 · Who can see your activity', Icons.visibility_outlined, 'GS41'),
        ('Blocked & muted users', 'GS42', Icons.block, 'GS42'),
        ('Saved & error states', 'GS43 · Privacy save states', Icons.rule, 'GS43'),
      ],
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SettingsPage(
      title: 'Policies & Legal',
      subtitle: 'Drafts · $_policiesUpdated',
      children: [
        _RowGroup([
          for (final (code, title, icon) in const [
            ('GS19', 'Terms of Use', CupertinoIcons.doc_text),
            ('GS20', 'Privacy Policy', Icons.verified_user),
            ('GS21', 'Community Guidelines', Icons.people),
            ('GS22', 'Copyright Policy', Icons.copyright_rounded),
            ('GS23', 'Content Reporting Policy', Icons.flag_rounded),
            ('GS24', 'Refund & Cancellation Policy', Icons.currency_exchange),
            ('GS25', 'Cookie Policy', Icons.cookie),
          ])
            _SettingRow(
              icon: icon,
              title: title,
              subtitle: 'Draft · $_policiesUpdated',
              tag: _draftTag,
              onTap: () => _openScreen(context, code),
            ),
        ]),
        const SizedBox(height: 10),
        _RowGroup([
          _SettingRow(
            icon: Icons.info_outline_rounded,
            title: 'About Vocalhive',
            subtitle: 'App description and official links',
            onTap: () => _openScreen(context, 'GS26'),
          ),
          _SettingRow(
            icon: Icons.system_update_rounded,
            title: 'Version Information',
            subtitle: 'App release and update status',
            onTap: () => _openScreen(context, 'GS27'),
          ),
        ]),
      ],
    );
  }
}

/// GS catalog helper: lists every captured General Settings frame.
List<FigmaFrame> settingsFrames() =>
    figmaFrames.where((f) => f.module == 'settings').toList(growable: false);