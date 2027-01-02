// Vocal Studio tool screens — frames S24-S54 (Figma page Vocalstudio 141:31918).
// S24-S31 Voice Studio (my voice studio, upload recording, record, consent, processing,
// profile ready, generate with my voice, delete confirmation), S32-S36 Reference Audio &
// Player (upload, settings, now playing, synchronized lyrics, static lyrics), S37-S42
// Editor & Mastering (waveform editor, extend/remix, stem separation, save/export,
// mastering dashboard/processing/result), S43-S45 Library & project details, S46-S49
// Studio Wallet (wallet, buy coins, transactions), S50-S53 Publish (form, rights, success,
// share sheet), S53-S54 Studio settings & admin console.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/studio_seed.dart';

class VoiceStudioScreen extends ConsumerStatefulWidget {
  const VoiceStudioScreen({super.key});

  @override
  ConsumerState<VoiceStudioScreen> createState() => _VoiceStudioScreenState();
}

class _VoiceStudioScreenState extends ConsumerState<VoiceStudioScreen> {
  bool _consent = false;
  bool _recording = false;
  int _seconds = 0;
  bool _processing = false;
  bool _profileReady = true;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'My Voice Studio', subtitle: 'S24-S31 · Voice clone & consent'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const VhBanner(
            isError: false,
            message: 'Demo mode: recording, processing and voice profiles are simulated. No audio is captured or uploaded.',
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S25 · S26 · Record or upload', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 6),
                Text('Read a short passage for 30 seconds in a quiet room.', style: VhTypography.body(vh.textSecondary)),
                const SizedBox(height: 12),
                const VhWaveform(bars: 26, height: 56, activeFraction: 0.4),
                const SizedBox(height: 10),
                Text(
                  _recording ? 'Recording... 0:${_seconds.toString().padLeft(2, '0')}' : 'Ready to record',
                  style: VhTypography.caption(_recording ? vh.liveRed : vh.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: VhPrimaryButton(
                        label: _recording ? 'Stop recording' : 'S26 · Record My Voice',
                        height: 44,
                        icon: _recording ? Icons.stop_rounded : Icons.mic,
                        onPressed: () => setState(() {
                          if (_recording) {
                            _recording = false;
                            _processing = true;
                            Future<void>.delayed(const Duration(milliseconds: 600), () {
                              if (mounted) setState(() => _processing = false);
                            });
                          } else {
                            _seconds = 0;
                            _recording = true;
                          }
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: VhSecondaryButton(
                        label: 'S25 · Upload recording',
                        height: 44,
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('File picking needs a device build.')),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 16,
            onTap: () => setState(() => _consent = !_consent),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: Text(
                    'S27 · Voice Consent — I confirm this is my own voice and I agree to the Vocalhive AI voice policy.',
                    style: VhTypography.caption(vh.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_processing)
                  Row(
                    children: [
                      Icon(Icons.hourglass_top, color: vh.brandOrange, size: 20),
                      const SizedBox(width: 8),
                      Text('S28 · Profile processing...', style: VhTypography.bodyStrong(vh.textPrimary)),
                    ],
                  )
                else if (_profileReady)
                  Row(
                    children: [
                      Icon(Icons.verified, color: vh.successGreen, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'S29 · Voice Profile Ready — ${StudioSeed.voiceProfiles.first.$1}',
                          style: VhTypography.bodyStrong(vh.textPrimary),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                VhPrimaryButton(
                  label: 'S30 · Generate With My Voice',
                  height: 44,
                  onPressed: _consent
                      ? () => context.push(Routes.studioGeneration)
                      : () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Accept the voice consent first.')),
                        ),
                ),
                const SizedBox(height: 10),
                VhSecondaryButton(
                  label: 'S31 · Delete Voice Profile',
                  height: 44,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete voice profile?'),
                      content: const Text('S31 · Delete Voice Confirmation. Generated songs keep their audio, but the voice profile is removed.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            setState(() => _profileReady = false);
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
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

class ReferenceAudioScreen extends ConsumerWidget {
  const ReferenceAudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Reference Audio', subtitle: 'S32-S36 · Player and lyrics'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Column(
              children: [
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(colors: vh.groupNavy),
                  ),
                  child: Icon(Icons.library_music, color: vh.white.withValues(alpha: 0.8), size: 54),
                ),
                const SizedBox(height: 12),
                Text('S32 · Upload Reference Audio', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 4),
                Text('Use a reference track to set tempo, key and arrangement.', style: VhTypography.caption(vh.textSecondary)),
                const SizedBox(height: 10),
                VhSecondaryButton(
                  label: 'Choose reference file',
                  height: 44,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('File picking needs a device build.')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S33 · Reference Settings', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final label in ['Match tempo', 'Match key', 'Match mood'])
                      VhChip(label: label, selected: true, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 14),
                Text('S34 · Now Playing', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                const VhWaveform(bars: 32, height: 56, activeFraction: 0.45, seed: 3),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('1:12', style: VhTypography.caption(vh.textSecondary)),
                    const SizedBox(width: 8),
                    const Expanded(child: VhProgress(value: 0.45)),
                    const SizedBox(width: 8),
                    Text('2:40', style: VhTypography.caption(vh.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S35 · Synchronized Lyrics', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      ['Turn the lights down, feel the bassline rise,', 'Every dream is dancing in our eyes,', 'From the city streets to the open sky,', 'Take my hand and let the moment fly.'][i],
                      style: i == 1
                          ? VhTypography.bodyStrong(vh.brandBlue)
                          : VhTypography.body(vh.textSecondary),
                    ),
                  ),
                const SizedBox(height: 10),
                Text('S36 · Static Lyrics', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Turn the lights down, feel the bassline rise,\nEvery dream is dancing in our eyes,\nFrom the city streets to the open sky,\nTake my hand and let the moment fly.',
                  style: VhTypography.body(vh.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MasteringScreen extends ConsumerStatefulWidget {
  const MasteringScreen({super.key});

  @override
  ConsumerState<MasteringScreen> createState() => _MasteringScreenState();
}

class _MasteringScreenState extends ConsumerState<MasteringScreen> {
  int _stage = 0; // 0 dashboard, 1 processing, 2 result.
  final _presets = const ['Balanced', 'Warm', 'Bright', 'Club'];
  String _preset = 'Balanced';

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Mastering & Editor', subtitle: 'S37-S42 · Waveform, stems, mastering'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S37 · Waveform Editor', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                const VhWaveform(bars: 34, height: 70, activeFraction: 0.5, seed: 11),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: VhSecondaryButton(label: 'S38 · Extend / Remix', height: 42, onPressed: () => _notify(context, 'S38 · Extend / Remix sheet opened.'))),
                    const SizedBox(width: 10),
                    Expanded(child: VhSecondaryButton(label: 'S39 · Stem Separation', height: 42, onPressed: () => _notify(context, 'S39 · Stem Separation: vocals, drums, bass and other.'))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S40 · Mastering Dashboard', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in _presets)
                      VhChip(label: p, selected: _preset == p, onTap: () => setState(() => _preset = p)),
                  ],
                ),
                const SizedBox(height: 12),
                if (_stage == 0)
                  VhPrimaryButton(
                    label: 'S40 · Master track · ${StudioSeed.masteringCost} V-Coins',
                    onPressed: () {
                      final ok = ref.read(walletControllerProvider.notifier).spendCoins(
                            StudioSeed.masteringCost,
                            reason: 'Mastering · $_preset',
                          );
                      if (!ok) {
                        if (!ref.read(walletControllerProvider).isLive) {
                          _notify(context, 'Not enough V-Coins to master this track.');
                        }
                        return;
                      }
                      setState(() => _stage = 1);
                      Future<void>.delayed(const Duration(milliseconds: 800), () {
                        if (mounted) setState(() => _stage = 2);
                      });
                    },
                  )
                else if (_stage == 1)
                  const Center(child: VhLoading(lines: 1))
                else ...[
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: vh.successGreen, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('S42 · Mastered Result · $_preset', style: VhTypography.bodyStrong(vh.textPrimary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const VhWaveform(bars: 30, height: 44, activeFraction: 1, seed: 5),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: VhSecondaryButton(label: 'S41 · Save Version / Export', height: 42, onPressed: () => _notify(context, 'Exported master to My Studio Library.'))),
                      const SizedBox(width: 10),
                      Expanded(child: VhSecondaryButton(label: 'Publish Song', height: 42, onPressed: () => context.push(Routes.studioPublish))),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _notify(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class StudioLibraryScreen extends StatelessWidget {
  const StudioLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'My Studio Library', subtitle: 'S43-S45 · Projects and beats'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final p in StudioSeed.library)
                  VhListTile(
                    title: p.title,
                    subtitle: '${p.meta} · ${p.kind} · ${p.duration}',
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(colors: vh.groupBlue),
                      ),
                      child: Icon(Icons.music_note, color: vh.white, size: 20),
                    ),
                    onTap: () => context.push('/studio/screen/S45'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Generated beats', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final b in StudioSeed.beats)
                  VhListTile(
                    title: b.title,
                    subtitle: '${b.meta} · ${b.duration}',
                    icon: Icons.graphic_eq,
                    onTap: () => context.push(Routes.studioBeat),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhSecondaryButton(
            label: 'S45 · Project Details & Distribution',
            onPressed: () => context.push(Routes.distribution),
          ),
        ],
      ),
    );
  }
}

class StudioWalletScreen extends ConsumerWidget {
  const StudioWalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    return Scaffold(
      appBar: const VhTopBar(title: 'Studio Wallet', subtitle: 'S46-S49 · V-Coins and transactions'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S46 · Studio Wallet · V-Coin balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                const SizedBox(height: 6),
                Text('${VhFormat.thousands(wallet.coins)} V-Coins', style: VhTypography.h1(vh.white)),
                const SizedBox(height: 4),
                Text('Cash balance ${VhFormat.naira(wallet.cash)}', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('S47 · Buy Coins', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final pack in StudioSeed.coinPacks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                onTap: () {
                  final ok = controller.addMoney(pack.$2);
                  if (!ok && wallet.isLive) return;
                  if (ok) controller.creditCoins(pack.$1, reason: 'Coin pack purchase');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? '${pack.$1} V-Coins added (demo purchase).'
                            : 'Could not complete the demo purchase.',
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Icon(Icons.toll_rounded, color: vh.brandGold, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('${VhFormat.thousands(pack.$1)} V-Coins', style: VhTypography.bodyStrong(vh.textPrimary)),
                    ),
                    Text(VhFormat.naira(pack.$2), style: VhTypography.label(vh.brandBlue).copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Demo mode: coin packs add demo balance only. No real payment is taken.',
            style: VhTypography.caption(vh.textMuted),
          ),
          const SizedBox(height: 16),
          Text('S48 · Transactions', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final t in wallet.transactions.take(6))
                  VhListTile(
                    title: t.title,
                    subtitle: '${t.subtitle} · ${t.time}',
                    trailing: Text(
                      t.signedAmount,
                      style: VhTypography.label(t.isCredit ? vh.successGreen : vh.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    showChevron: false,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key});

  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  final _title = TextEditingController(text: 'Untitled Song');
  final _artist = TextEditingController(text: 'Vocalhive Member');
  final _lyrics = TextEditingController();
  bool _rights = false;
  bool _published = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _lyrics.dispose();
    super.dispose();
  }

  void _publish() {
    if (_title.text.trim().isEmpty || _artist.text.trim().isEmpty) {
      setState(() => _error = 'Enter a song title and artist name.');
      return;
    }
    if (!_rights) {
      setState(() => _error = 'You must confirm the rights to publish this song.');
      return;
    }
    setState(() {
      _error = null;
      _published = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    if (_published) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: vh.successGreen.withValues(alpha: 0.14), shape: BoxShape.circle),
                  child: Icon(Icons.publish_rounded, color: vh.successGreen, size: 40),
                ),
                const SizedBox(height: 14),
                Text('S51 · Publish Success', style: VhTypography.badge(vh.brandBlue)),
                const SizedBox(height: 6),
                Text('Song published', style: VhTypography.h1(vh.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  '"${_title.text}" is now on your Vocalhive profile and Music tab (demo state).',
                  textAlign: TextAlign.center,
                  style: VhTypography.body(vh.textSecondary),
                ),
                const SizedBox(height: 20),
                VhPrimaryButton(
                  label: 'S52 · Share Song',
                  onPressed: () => showVhSheet<void>(
                    context: context,
                    builder: (sheetContext) => VhSheet(
                      title: 'Share song',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final target in ['Copy link', 'Share to Story', 'Share to Messages', 'Share to Community'])
                            VhListTile(
                              title: target,
                              icon: Icons.share_outlined,
                              showChevron: false,
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$target: song shared.')),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                VhSecondaryButton(label: 'Publish another', onPressed: () => setState(() => _published = false)),
                const SizedBox(height: 10),
                VhSecondaryButton(label: 'Back to studio', onPressed: () => context.go(Routes.studio)),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: const VhTopBar(title: 'Publish Song', subtitle: 'S50-S53 · Publish, rights, success'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhTextField(controller: _title, label: 'Song title', hint: 'Untitled Song'),
          const SizedBox(height: 12),
          VhTextField(controller: _artist, label: 'Artist', hint: 'Vocalhive Member'),
          const SizedBox(height: 12),
          VhTextField(controller: _lyrics, label: 'Lyrics (optional)', hint: 'Paste the lyrics', maxLines: 4),
          const SizedBox(height: 12),
          VhCard(
            radius: 16,
            onTap: () => setState(() => _rights = !_rights),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _rights ? vh.brandBlue : vh.bgSurfaceBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: _rights ? Icon(Icons.check, size: 15, color: vh.white) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'S50 · Rights Confirmation — I own or have the rights to publish this song and its lyrics.',
                    style: VhTypography.caption(vh.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            VhBanner(message: _error!),
          ],
          const SizedBox(height: 16),
          VhPrimaryButton(label: 'Publish', icon: Icons.publish, onPressed: _publish),
        ],
      ),
    );
  }
}

class StudioSettingsScreen extends ConsumerStatefulWidget {
  const StudioSettingsScreen({super.key});

  @override
  ConsumerState<StudioSettingsScreen> createState() => _StudioSettingsScreenState();
}

class _StudioSettingsScreenState extends ConsumerState<StudioSettingsScreen> {
  String _defaultProvider = 'Mureka';
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Studio Settings', subtitle: 'S53-S54 · Settings and admin console'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Default provider', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                for (final p in StudioSeed.providers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Opacity(
                      opacity: p.$3 ? 1 : 0.55,
                      child: VhChip(
                        label: p.$1,
                        selected: _defaultProvider == p.$1,
                        onTap: () {
                          if (p.$3) setState(() => _defaultProvider = p.$1);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            radius: 16,
            child: SwitchListTile(
              title: Text('Generation notifications', style: VhTypography.bodyStrong(vh.textPrimary)),
              subtitle: Text('Tell me when a song or video finishes.', style: VhTypography.caption(vh.textSecondary)),
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),
          ),
          const SizedBox(height: 12),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Studio Wallet', icon: Icons.account_balance_wallet_outlined, onTap: () => context.push(Routes.studioWallet)),
                VhListTile(title: 'Admin Console (demo)', subtitle: 'S54 · Preview', icon: Icons.admin_panel_settings_outlined, onTap: () => context.push('/studio/screen/S54')),
                VhListTile(title: 'General Settings', icon: Icons.settings_outlined, onTap: () => context.push(Routes.settings)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
