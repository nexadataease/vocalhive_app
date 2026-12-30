// Vocal Studio creative screens — frames S02-S23, S55-S56 (Figma page Vocalstudio 141:31918).
// S03 Songwriting Workspace, S04 AI Assistant, S05 Lyric Template Library, S06 Save Project,
// S09 Style & Tone, S10 AI Lyric Generator (197:7), S11 Generating, S12 Generated Lyrics,
// S13 Lyric Assistant, S14 Song Structure, S15 Version History, S16 Music Generation (197:543),
// S17 Song Settings, S18 Provider & Advanced (Mureka active, Suno awaiting access),
// S19 Generation Confirmation, S20 Insufficient V-Coins, S21 Progress, S22 Results,
// S23 Failed & refund, S55 Beat Generation (197:6203), S56 Generated Beat.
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
import '../providers/studio_controller.dart';

class _Tag extends StatelessWidget {
  const _Tag({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: vh.bgSurfaceBlue, borderRadius: BorderRadius.circular(999)),
        child: Text(code, style: VhTypography.badge(vh.brandBlue)),
      ),
    );
  }
}

class SongwritingScreen extends ConsumerStatefulWidget {
  const SongwritingScreen({super.key});

  @override
  ConsumerState<SongwritingScreen> createState() => _SongwritingScreenState();
}

class _SongwritingScreenState extends ConsumerState<SongwritingScreen> {
  final _title = TextEditingController(text: 'Untitled Song');
  final _lyrics = TextEditingController();
  final _assistant = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _lyrics.dispose();
    _assistant.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final lyrics = ref.watch(lyricsControllerProvider);
    final controller = ref.read(lyricsControllerProvider.notifier);
    return Scaffold(
      appBar: VhTopBar(
        title: 'Songwriting',
        subtitle: 'S03 · S04 · S05 · S06 · S09',
        actions: [
          TextButton(
            onPressed: () => _save(context),
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _Tag(code: 'S03 · Songwriting Workspace'),
          const SizedBox(height: 10),
          VhTextField(controller: _title, label: 'Song title', hint: 'Untitled Song'),
          const SizedBox(height: 14),
          Text('S09 · Style & Tone', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in StudioSeed.styles)
                VhChip(label: s, selected: lyrics.style == s, onTap: () => controller.setStyle(s)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in StudioSeed.tones)
                VhChip(label: t, selected: lyrics.tone == t, onTap: () => controller.setTone(t)),
            ],
          ),
          const SizedBox(height: 14),
          VhTextField(
            controller: _lyrics,
            label: 'Lyrics',
            hint: 'Write your lyrics here, or generate them with the Lyrics Generator.',
            maxLines: 8,
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(
            label: 'Open Lyrics Generator (S10)',
            onPressed: () => context.push(Routes.studioLyrics),
          ),
          const SizedBox(height: 18),
          Text('S05 · Lyric Template Library', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in StudioSeed.templates)
                VhChip(
                  label: t.$1,
                  selected: lyrics.title == t.$1,
                  onTap: () {
                    _title.text = t.$1;
                    final lines = StudioSeed.lyricsTemplates[t.$1] ?? StudioSeed.lyricsTemplates['default']!;
                    _lyrics.text = lines.join('\n');
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text('S04 · AI Assistant', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _assistant,
            hint: 'Ask the assistant, e.g. "add a bridge about hope"',
            trailing: IconButton(
              tooltip: 'Ask assistant',
              icon: Icon(Icons.send_rounded, color: vh.brandBlue),
              onPressed: () {
                final text = _assistant.text.trim();
                if (text.isEmpty) return;
                controller.setPrompt(_lyrics.text.isEmpty ? 'song' : _lyrics.text.split('\n').first);
                _assistant.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Assistant note added to your lyrics draft in Lyrics Generator.')),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: VhSecondaryButton(
                  label: 'Song Structure (S14)',
                  onPressed: () => _showStructure(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VhSecondaryButton(
                  label: 'Versions (S15)',
                  onPressed: () => context.push(Routes.studioLyrics),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _save(BuildContext context) {
    showVhSheet<void>(
      context: context,
      builder: (sheetContext) => VhSheet(
        title: 'S06 · Save Project',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Save "${_title.text}" to My Studio Library.', style: VhTypography.body(sheetContext.vh.textSecondary)),
            const SizedBox(height: 16),
            VhPrimaryButton(
              label: 'Save project',
              onPressed: () {
                Navigator.of(sheetContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Project saved to My Studio Library (demo state).')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

void _showStructure(BuildContext context) {
  showVhSheet<void>(
    context: context,
    builder: (sheetContext) {
      final vh = sheetContext.vh;
      return VhSheet(
        title: 'S14 · Song Structure',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final part in StudioSeed.songStructure)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 90, child: Text(part.$1, style: VhTypography.bodyStrong(vh.textPrimary))),
                    Expanded(child: Text(part.$2, style: VhTypography.caption(vh.textSecondary))),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

class LyricsScreen extends ConsumerStatefulWidget {
  const LyricsScreen({super.key});

  @override
  ConsumerState<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends ConsumerState<LyricsScreen> {
  final _prompt = TextEditingController();
  final _assistant = TextEditingController();

  @override
  void dispose() {
    _prompt.dispose();
    _assistant.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(lyricsControllerProvider);
    final controller = ref.read(lyricsControllerProvider.notifier);

    return Scaffold(
      appBar: VhTopBar(
        title: 'AI Lyric Generator',
        subtitle: 'S10-S15 · Frame 197:7',
        actions: [
          if (state.status == LyricsStatus.result)
            TextButton(onPressed: controller.reset, child: const Text('New')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (state.status == LyricsStatus.idle) ...[
            const _Tag(code: 'S10 · AI Lyric Generator'),
            const SizedBox(height: 10),
            VhTextField(
              controller: _prompt,
              label: 'Describe your song idea',
              hint: 'e.g. a song about hope and new beginnings',
              maxLines: 3,
              onChanged: controller.setPrompt,
            ),
            const SizedBox(height: 14),
            Text('Style', style: VhTypography.label(vh.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in StudioSeed.styles)
                  VhChip(label: s, selected: state.style == s, onTap: () => controller.setStyle(s)),
              ],
            ),
            const SizedBox(height: 10),
            Text('Tone', style: VhTypography.label(vh.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in StudioSeed.tones)
                  VhChip(label: t, selected: state.tone == t, onTap: () => controller.setTone(t)),
              ],
            ),
            const SizedBox(height: 16),
            VhPrimaryButton(
              label: 'Generate Lyrics · ${StudioSeed.lyricsCost} V-Coins',
              icon: Icons.auto_awesome,
              onPressed: () {
                controller.generate();
              },
            ),
            if (state.assistantReply.isNotEmpty) ...[
              const SizedBox(height: 10),
              VhBanner(message: state.assistantReply, isError: true),
            ],
            const SizedBox(height: 12),
            Text(
              'Demo mode: lyrics are produced from local templates. No AI provider is called and no coins are debited for lyrics.',
              style: VhTypography.caption(vh.textMuted),
            ),
          ] else if (state.status == LyricsStatus.generating) ...[
            const _Tag(code: 'S11 · Generating Lyrics'),
            const SizedBox(height: 24),
            const VhLoading(lines: 4),
          ] else ...[
            const _Tag(code: 'S12 · Generated Lyrics'),
            const SizedBox(height: 10),
            Text(state.title, style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 4),
            Text('${state.style} · ${state.tone}', style: VhTypography.caption(vh.brandBlue)),
            const SizedBox(height: 10),
            VhCard(
              radius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in state.lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        line,
                        style: line.startsWith('[')
                            ? VhTypography.caption(vh.brandBlue).copyWith(fontWeight: FontWeight.w700)
                            : VhTypography.body(vh.textPrimary),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: VhSecondaryButton(
                    label: 'Song structure',
                    onPressed: () => _showStructure(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: VhSecondaryButton(
                    label: 'Regenerate',
                    onPressed: () {
                      controller.generate();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('S13 · Lyric Assistant', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
            VhTextField(
              controller: _assistant,
              hint: 'Ask for a change, e.g. "make it shorter"',
              trailing: IconButton(
                tooltip: 'Send instruction',
                icon: Icon(Icons.send_rounded, color: vh.brandBlue),
                onPressed: () {
                  if (_assistant.text.trim().isEmpty) return;
                  controller.applyAssistant(_assistant.text);
                  _assistant.clear();
                },
              ),
            ),
            if (state.assistantReply.isNotEmpty) ...[
              const SizedBox(height: 8),
              VhBanner(message: state.assistantReply, isError: false),
            ],
            const SizedBox(height: 18),
            Text('S15 · Version History', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 6),
            for (var i = state.versions.length - 1; i >= 0; i--)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: VhListTile(
                  title: state.versions[i],
                  icon: Icons.history,
                  showChevron: false,
                  onTap: () => controller.restoreVersion(i),
                ),
              ),
            const SizedBox(height: 10),
            VhPrimaryButton(
              label: 'Use in Music Generation',
              onPressed: () => context.push(Routes.studioGeneration),
            ),
          ],
        ],
      ),
    );
  }
}

class MusicGenerationScreen extends ConsumerWidget {
  const MusicGenerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(musicGenControllerProvider);
    final controller = ref.read(musicGenControllerProvider.notifier);
    final wallet = ref.watch(walletControllerProvider);
    final lyrics = ref.watch(lyricsControllerProvider);

    return Scaffold(
      appBar: VhTopBar(
        title: 'Music Generation',
        subtitle: 'S16-S23 · Frame 197:543',
        onBack: () {
          if (state.step == GenStep.settings) {
            Navigator.of(context).maybePop();
          } else if (state.step != GenStep.progress) {
            controller.backToSettings();
          }
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (state.step == GenStep.settings) ...[
            const _Tag(code: 'S16 · S17 · Song Settings'),
            const SizedBox(height: 10),
            VhCard(
              radius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lyrics source', style: VhTypography.caption(vh.textSecondary)),
                  const SizedBox(height: 4),
                  Text(
                    lyrics.status == LyricsStatus.result
                        ? '${lyrics.title} (from Lyrics Generator)'
                        : 'No generated lyrics yet. Write your own or use the Lyrics Generator.',
                    style: VhTypography.body(vh.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('S17 · Song Settings', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final d in [30, 60, 90, 120])
                  VhChip(
                    label: '${d}s · ${300 + d * 5} coins',
                    selected: state.durationSec == d,
                    onTap: () => controller.setDuration(d),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            VhCard(
              radius: 14,
              onTap: () => controller.setInstrumental(!state.instrumental),
              child: Row(
                children: [
                  Icon(
                    state.instrumental ? Icons.check_circle : Icons.circle_outlined,
                    color: state.instrumental ? vh.brandBlue : vh.textMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Instrumental (no vocals)')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('S18 · Provider & Advanced', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
            for (final p in StudioSeed.providers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Opacity(
                  opacity: p.$3 ? 1 : 0.55,
                  child: VhCard(
                    radius: 14,
                    onTap: p.$3 ? () => controller.setProvider(p.$1) : null,
                    child: Row(
                      children: [
                        Icon(
                          state.provider == p.$1 ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: state.provider == p.$1 ? vh.brandBlue : vh.textMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                              Text(p.$2, style: VhTypography.caption(vh.textSecondary)),
                            ],
                          ),
                        ),
                        if (!p.$3)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: vh.bgSurfaceBlue, borderRadius: BorderRadius.circular(999)),
                            child: Text('Awaiting access', style: VhTypography.badge(vh.textSecondary)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            VhCard(
              radius: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cost', style: VhTypography.caption(vh.textSecondary)),
                        Text('${state.cost} V-Coins', style: VhTypography.h2(vh.brandBlue)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Your balance', style: VhTypography.caption(vh.textSecondary)),
                      Text(VhFormat.thousands(wallet.coins), style: VhTypography.bodyStrong(vh.textPrimary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            VhPrimaryButton(label: 'Continue to confirmation', onPressed: controller.review),
          ] else if (state.step == GenStep.confirmation) ...[
            const _Tag(code: 'S19 · Generation Confirmation'),
            const SizedBox(height: 10),
            VhCard(
              radius: 18,
              child: Column(
                children: [
                  _row(vh, 'Provider', state.provider),
                  _row(vh, 'Duration', '${state.durationSec}s'),
                  _row(vh, 'Instrumental', state.instrumental ? 'Yes' : 'No'),
                  _row(vh, 'Cost', '${state.cost} V-Coins'),
                  _row(vh, 'Balance', '${wallet.coins} V-Coins'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const VhBanner(
              isError: false,
              message: 'Demo only: no AI provider is called. Confirming debits V-Coins and shows demo results.',
            ),
            const SizedBox(height: 14),
            VhPrimaryButton(
              label: 'Confirm Generation · ${state.cost} V-Coins',
              onPressed: () => controller.confirm(),
            ),
            const SizedBox(height: 10),
            VhSecondaryButton(label: 'Back to settings', onPressed: controller.backToSettings),
          ] else if (state.step == GenStep.insufficient) ...[
            const _Tag(code: 'S20 · Insufficient V-Coins'),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(color: vh.liveRed.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.toll_outlined, color: vh.liveRed, size: 40),
              ),
            ),
            const SizedBox(height: 14),
            Center(child: Text('Not enough V-Coins', style: VhTypography.h2(vh.textPrimary))),
            const SizedBox(height: 6),
            Center(
              child: Text(
                state.error ?? 'Insufficient balance.',
                textAlign: TextAlign.center,
                style: VhTypography.body(vh.textSecondary),
              ),
            ),
            const SizedBox(height: 18),
            VhPrimaryButton(label: 'Buy V-Coins', onPressed: () => context.push(Routes.studioWallet)),
            const SizedBox(height: 10),
            VhSecondaryButton(label: 'Back to settings', onPressed: controller.backToSettings),
          ] else if (state.step == GenStep.progress) ...[
            const _Tag(code: 'S21 · Generation Progress'),
            const SizedBox(height: 24),
            VhCard(
              radius: 20,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const VhWaveform(bars: 30, height: 70, activeFraction: 0.55),
                  const SizedBox(height: 16),
                  const VhProgress(value: 0.6),
                  const SizedBox(height: 10),
                  Text('Generating your song...', style: VhTypography.cardTitle(vh.textPrimary)),
                  const SizedBox(height: 14),
                  VhPrimaryButton(label: 'Finish run', onPressed: controller.complete),
                  const SizedBox(height: 10),
                  VhSecondaryButton(label: 'Simulate failure (S23)', onPressed: controller.fail),
                ],
              ),
            ),
          ] else if (state.step == GenStep.results) ...[
            const _Tag(code: 'S22 · Results'),
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: vh.groupBlue),
                ),
                child: Icon(Icons.music_note_rounded, color: vh.white, size: 42),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text('${state.provider} demo song ready', style: VhTypography.h2(vh.textPrimary))),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '${state.durationSec}s · ${state.instrumental ? 'Instrumental' : 'Vocals'} · ${state.cost} V-Coins',
                style: VhTypography.caption(vh.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            VhCard(
              radius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Demo audio placeholder', style: VhTypography.caption(vh.textSecondary)),
                  const SizedBox(height: 8),
                  const VhWaveform(bars: 28, height: 50, activeFraction: 1),
                ],
              ),
            ),
            const SizedBox(height: 14),
            VhPrimaryButton(
              label: 'Master & Publish',
              onPressed: () => context.push(Routes.studioPublish),
            ),
            const SizedBox(height: 10),
            VhSecondaryButton(label: 'Back to settings', onPressed: controller.backToSettings),
          ] else ...[
            const _Tag(code: 'S23 · Failed & refund'),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(color: vh.liveRed.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.error_outline, color: vh.liveRed, size: 40),
              ),
            ),
            const SizedBox(height: 14),
            Center(child: Text('Generation failed', style: VhTypography.h2(vh.textPrimary))),
            const SizedBox(height: 6),
            Center(
              child: Text(
                state.error ?? 'Something went wrong. Coins refunded.',
                textAlign: TextAlign.center,
                style: VhTypography.body(vh.textSecondary),
              ),
            ),
            const SizedBox(height: 18),
            VhPrimaryButton(label: 'Back to settings', onPressed: controller.backToSettings),
          ],
        ],
      ),
    );
  }

  Widget _row(VhColors vh, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: VhTypography.caption(vh.textSecondary))),
          Expanded(
            child: Text(value, style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class BeatScreen extends ConsumerWidget {
  const BeatScreen({super.key});

  static const _styles = ['Afrobeat Bounce', 'Night Groove', 'Street Drill', 'Amapiano Log', 'Trap Soul'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(beatControllerProvider);
    final controller = ref.read(beatControllerProvider.notifier);
    final coins = ref.watch(walletControllerProvider).coins;
    return Scaffold(
      appBar: const VhTopBar(title: 'Beat Generation', subtitle: 'S55-S56 · Frame 197:6203'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _Tag(code: 'S55 · Beat Generation'),
          const SizedBox(height: 10),
          Text('Style', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _styles)
                VhChip(label: s, selected: state.style == s, onTap: () => controller.setStyle(s)),
            ],
          ),
          const SizedBox(height: 14),
          Text('Tempo · ${state.bpm} BPM', style: VhTypography.label(vh.textSecondary)),
          Slider(
            value: state.bpm.toDouble(),
            min: 60,
            max: 180,
            divisions: 120,
            label: '${state.bpm} BPM',
            onChanged: (v) => controller.setBpm(v.round()),
          ),
          const SizedBox(height: 6),
          VhCard(
            radius: 16,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cost per beat', style: VhTypography.caption(vh.textSecondary)),
                      Text('${StudioSeed.beatCost} V-Coins', style: VhTypography.h2(vh.brandBlue)),
                    ],
                  ),
                ),
                Text('Balance ${VhFormat.thousands(coins)}', style: VhTypography.caption(vh.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: 'Generate Beat · ${StudioSeed.beatCost} V-Coins',
            icon: Icons.graphic_eq,
            onPressed: () {
              final ok = controller.generateBeat();
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Not enough V-Coins for a beat. Buy coins in Studio Wallet.')),
                );
              }
            },
          ),
          const SizedBox(height: 18),
          if (state.generated) ...[
            const _Tag(code: 'S56 · Generated Beat'),
            const SizedBox(height: 10),
            VhCard(
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(colors: vh.groupNavy),
                        ),
                        child: Icon(Icons.play_arrow_rounded, color: vh.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.style, style: VhTypography.cardTitle(vh.textPrimary)),
                            Text('${state.bpm} BPM · 30s loop · demo audio placeholder', style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const VhWaveform(bars: 30, height: 44, activeFraction: 1),
                ],
              ),
            ),
          ] else
            Text(
              'Generate a beat from a style and tempo. Demo mode: no AI provider is called.',
              style: VhTypography.caption(vh.textMuted),
            ),
        ],
      ),
    );
  }
}
