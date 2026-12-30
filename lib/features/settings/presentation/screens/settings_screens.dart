// General Settings GS01-GS60 (Figma page Vocalhive 2:2).
// GS01 Settings home, GS05 Appearance (light/dark/system), Account, Security, Privacy, Help,
// Legal, plus the shared catalog route for every other GS frame.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_preferences.dart';
import '../../../../core/data/figma_frames.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../auth/domain/auth_models.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';

class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final prefs = ref.watch(appPreferencesProvider);
    final auth = ref.watch(authStateProvider);
    final themeLabel = switch (prefs.themeMode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
    final email = auth is AuthAuthenticated ? auth.session.admin.email : 'Not signed in';

    return Scaffold(
      appBar: VhTopBar(
        title: 'Settings',
        subtitle: 'GS01 · General Settings',
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.more),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(colors: vh.groupBlue)),
                  child: Icon(Icons.person_outline, color: vh.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vocalhive account', style: VhTypography.bodyStrong(vh.textPrimary)),
                      Text(email, style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Appearance', subtitle: 'GS07 · Theme: $themeLabel', icon: Icons.palette_outlined, onTap: () => context.push(Routes.settingsAppearance)),
                VhListTile(title: 'Account', subtitle: 'GS44-GS60 · Profile, sign out', icon: Icons.manage_accounts_outlined, onTap: () => context.push(Routes.settingsAccount)),
                VhListTile(title: 'Security', subtitle: 'GS28-GS39 · PIN, sessions, two-factor', icon: Icons.shield_outlined, onTap: () => context.push(Routes.settingsSecurity)),
                VhListTile(title: 'Privacy', subtitle: 'GS40-GS43 · Privacy controls', icon: Icons.lock_outline, onTap: () => context.push(Routes.settingsPrivacy)),
                VhListTile(title: 'Help & Support', subtitle: 'GS09-GS18 · FAQ, contact', icon: Icons.help_outline, onTap: () => context.push(Routes.settingsHelp)),
                VhListTile(title: 'Legal', subtitle: 'GS19-GS27 · Terms, privacy policy', icon: Icons.gavel_outlined, onTap: () => context.push(Routes.settingsLegal)),
                VhListTile(title: 'All settings screens', subtitle: 'GS01-GS60 · Captured states', icon: Icons.apps, onTap: () => context.push('/settings/screen/GS01')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhSecondaryButton(
            label: 'Sign out',
            icon: Icons.logout,
            height: 48,
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go(Routes.welcome);
            },
          ),
        ],
      ),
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
    final email = auth is AuthAuthenticated ? auth.session.admin.email : 'Not signed in';
    final name = auth is AuthAuthenticated ? auth.session.admin.fullName : 'Vocalhive user';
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

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoListScreen(
      title: 'Help & Support',
      subtitle: 'GS09-GS18 · FAQ and contact',
      items: [
        ('Help center', 'GS09 · Common questions', Icons.help_outline, 'GS09'),
        ('Customer support', 'GS10', Icons.support_agent, 'GS10'),
        ('Submit support ticket', 'GS11-GS12', Icons.confirmation_number_outlined, 'GS11'),
        ('Track support requests', 'GS13-GS14', Icons.track_changes, 'GS13'),
        ('FAQs', 'GS15', Icons.quiz_outlined, 'GS15'),
        ('Live chat support', 'GS16', Icons.chat_bubble_outline, 'GS16'),
        ('Report a technical problem', 'GS17', Icons.report_problem_outlined, 'GS17'),
        ('Report a payment or wallet issue', 'GS18', Icons.account_balance_wallet_outlined, 'GS18'),
      ],
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoListScreen(
      title: 'Legal',
      subtitle: 'GS19-GS27 · Terms and policies',
      items: [
        ('Terms of Use', 'GS19', Icons.description_outlined, 'GS19'),
        ('Privacy Policy', 'GS20', Icons.policy_outlined, 'GS20'),
        ('Community Guidelines', 'GS21', Icons.groups_outlined, 'GS21'),
        ('Copyright Policy', 'GS22', Icons.copyright, 'GS22'),
        ('Content Reporting Policy', 'GS23', Icons.flag_outlined, 'GS23'),
        ('Refund & Cancellation Policy', 'GS24', Icons.currency_exchange, 'GS24'),
        ('Cookie Policy', 'GS25', Icons.cookie_outlined, 'GS25'),
        ('About Vocalhive', 'GS26', Icons.info_outline, 'GS26'),
        ('Version Information', 'GS27', Icons.numbers, 'GS27'),
      ],
    );
  }
}

/// GS catalog helper: lists every captured General Settings frame.
List<FigmaFrame> settingsFrames() =>
    figmaFrames.where((f) => f.module == 'settings').toList(growable: false);
