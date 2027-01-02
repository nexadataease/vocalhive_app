// Music Distribution screens — frames D01-D31 (Figma page Vocalstudio 141:31918).
// D01 Studio Homepage / distribution landing, D02 My Music Library, D03 Music Details,
// D04 Distribute landing, D05-D12 wizard (select music, metadata, artist info, cover
// artwork, platforms, release date, copyright, review), D13-D16 payment confirmation,
// D17-D26 submission status, releases, post-release analytics, D27-D31 states.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../studio/data/studio_seed.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../providers/distribution_controller.dart';

class DistributionHomeScreen extends ConsumerWidget {
  const DistributionHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(distributionControllerProvider);
    return Scaffold(
      appBar: VhTopBar(
        title: 'Music Distribution',
        subtitle: 'D01-D04 · Distribute to the world',
        onBack: () => context.go(Routes.studio),
        actions: [
          VhIconButton(
            icon: Icons.list_alt_rounded,
            filled: false,
            semanticLabel: 'My releases',
            onPressed: () => context.push(Routes.distributionReleases),
          ),
        ],
      ),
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
                Text('D04 · Distribute landing', style: VhTypography.badge(vh.brandGold)),
                const SizedBox(height: 8),
                Text('Put your music on every platform', style: VhTypography.h2(vh.white)),
                const SizedBox(height: 6),
                Text(
                  'Release to Vocalhive, Spotify, Apple Music, YouTube Music, Audiomack and Boomplay in one wizard.',
                  style: VhTypography.body(vh.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 12),
                Text('One-time fee ${VhFormat.naira(DistributionController.releaseFee)} per release (demo)', style: VhTypography.caption(vh.brandGold)),
                const SizedBox(height: 14),
                VhPrimaryButton(
                  label: 'Start a release',
                  height: 46,
                  gradient: false,
                  onPressed: () => context.push(Routes.distributionWizard),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('D02 · My Music Library', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final p in StudioSeed.library)
                  VhListTile(
                    title: p.title,
                    subtitle: '${p.meta} · ${p.duration} · ${p.kind}',
                    icon: Icons.music_note,
                    onTap: () => context.push('/distribution/screen/D03'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          VhSectionHeader(
            title: 'My releases (${state.releases.length})',
            onAction: () => context.push(Routes.distributionReleases),
          ),
          const SizedBox(height: 8),
          if (state.releases.isEmpty)
            VhCard(
              radius: 16,
              child: Row(
                children: [
                  Icon(Icons.cloud_upload_outlined, color: vh.brandBlue, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('No releases yet. Start your first release.', style: VhTypography.caption(vh.textSecondary)),
                  ),
                ],
              ),
            )
          else
            for (final r in state.releases.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VhCard(
                  radius: 14,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.distributionReleases),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${r.artist} · ${r.releaseDate}', style: VhTypography.caption(vh.textSecondary)),
                            Text(r.status, style: VhTypography.caption(vh.brandBlue)),
                          ],
                        ),
                      ),
                      Text('${r.platforms.length} stores', style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ReleaseWizardScreen extends ConsumerStatefulWidget {
  const ReleaseWizardScreen({super.key});

  @override
  ConsumerState<ReleaseWizardScreen> createState() => _ReleaseWizardScreenState();
}

class _ReleaseWizardScreenState extends ConsumerState<ReleaseWizardScreen> {
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _featuring = TextEditingController();
  final _date = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _featuring.dispose();
    _date.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = ref.read(distributionControllerProvider).draft;
    _title.text = d.title;
    _artist.text = d.artist;
    _featuring.text = d.featuring;
    _date.text = d.releaseDate;
  }

  DistributionController get _controller => ref.read(distributionControllerProvider.notifier);

  void _sync() {
    final d = ref.read(distributionControllerProvider).draft;
    _controller.setDraft(d.copyWith(
      title: _title.text,
      artist: _artist.text,
      featuring: _featuring.text,
      releaseDate: _date.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(distributionControllerProvider);
    final d = state.draft;
    final controller = ref.read(distributionControllerProvider.notifier);
    final wallet = ref.watch(walletControllerProvider);

    if (state.status == DistributionStatus.published) {
      final release = state.releases.first;
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: vh.successGreen.withValues(alpha: 0.14), shape: BoxShape.circle),
                  child: Icon(Icons.cloud_done_rounded, color: vh.successGreen, size: 40),
                ),
                const SizedBox(height: 14),
                Text('D18 · Release submitted', style: VhTypography.badge(vh.brandBlue)),
                const SizedBox(height: 6),
                Text(release.title, style: VhTypography.h1(vh.textPrimary), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(
                  '${release.artist} · ${release.releaseDate}\n${release.platforms.join(', ')}\nStatus: ${release.status}',
                  textAlign: TextAlign.center,
                  style: VhTypography.body(vh.textSecondary),
                ),
                const SizedBox(height: 20),
                VhPrimaryButton(
                  label: 'D19 · Track release',
                  onPressed: () {
                    controller.reset();
                    context.pushReplacement(Routes.distributionReleases);
                  },
                ),
                const SizedBox(height: 10),
                VhSecondaryButton(
                  label: 'Back to distribution',
                  onPressed: () {
                    controller.reset();
                    context.go(Routes.distribution);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.status == DistributionStatus.payment) {
      return Scaffold(
        appBar: const VhTopBar(title: 'Payment Confirmation', subtitle: 'D13-D16 · Release fee'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            VhCard(
              radius: 18,
              child: Column(
                children: [
                  _row(vh, 'Release', d.title),
                  _row(vh, 'Artist', d.artist),
                  _row(vh, 'Stores', d.platforms.join(', ')),
                  _row(vh, 'Release date', d.releaseDate),
                  _row(vh, 'Fee', VhFormat.naira(DistributionController.releaseFee)),
                  _row(vh, 'Wallet cash balance', VhFormat.naira(wallet.cash)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const VhBanner(
              isError: false,
              message: 'Demo payment: the fee is debited from your demo wallet cash balance. No real payment is taken.',
            ),
            const SizedBox(height: 14),
            VhPrimaryButton(
              label: 'Pay ${VhFormat.naira(DistributionController.releaseFee)} and submit',
              onPressed: () {
                final ok = controller.publish();
                if (!ok && !wallet.isLive) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Insufficient wallet balance for the release fee.')),
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            VhSecondaryButton(label: 'Back to review', onPressed: controller.back),
          ],
        ),
      );
    }

    final step = d.step;
    final errors = state.errors;

    return Scaffold(
      appBar: VhTopBar(
        title: 'Release Wizard',
        subtitle: 'D05-D12 · Step ${step + 1} of ${DistributionController.stepTitles.length} · ${DistributionController.stepTitles[step]}',
        onBack: () {
          if (step == 0) {
            Navigator.of(context).maybePop();
          } else {
            controller.back();
          }
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: VhProgress(value: (step + 1) / DistributionController.stepTitles.length),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ..._step(step, d, errors, controller, vh),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (step > 0) ...[
                    Expanded(
                      child: VhSecondaryButton(label: 'Back', height: 48, onPressed: controller.back),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: VhPrimaryButton(
                      label: step == DistributionController.stepTitles.length - 1 ? 'Continue to payment' : 'Continue',
                      height: 48,
                      onPressed: () {
                        if (step == 1 || step == 2 || step == 5) _sync();
                        controller.next();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _step(int step, DistributionDraft d, Map<String, String> errors, DistributionController controller, VhColors vh) {
    switch (step) {
      case 0:
        return [
          Text('D05 · Select music', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final p in StudioSeed.library)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                onTap: () => controller.setDraft(d.copyWith(trackId: p.id, title: d.title.isEmpty ? p.title : d.title)),
                child: Row(
                  children: [
                    Icon(
                      d.trackId == p.id ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: d.trackId == p.id ? vh.brandBlue : vh.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${p.meta} · ${p.duration}', style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (errors['track'] != null) VhBanner(message: errors['track']!),
        ];
      case 1:
        return [
          Text('D06 · Metadata', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _title,
            label: 'Song title',
            hint: 'Song title',
            errorText: errors['title'],
            onChanged: (v) => controller.setDraft(d.copyWith(title: v)),
          ),
          const SizedBox(height: 12),
          Text('Genre', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in DistributionController.genres)
                VhChip(label: g, selected: d.genre == g, onTap: () => controller.setDraft(d.copyWith(genre: g))),
            ],
          ),
          if (errors['genre'] != null) ...[
            const SizedBox(height: 6),
            VhBanner(message: errors['genre']!),
          ],
        ];
      case 2:
        return [
          Text('D07 · Artist info', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _artist,
            label: 'Main artist',
            hint: 'Artist name',
            errorText: errors['artist'],
            onChanged: (v) => controller.setDraft(d.copyWith(artist: v)),
          ),
          const SizedBox(height: 12),
          VhTextField(
            controller: _featuring,
            label: 'Featuring (optional)',
            hint: 'Featured artists',
            onChanged: (v) => controller.setDraft(d.copyWith(featuring: v)),
          ),
        ];
      case 3:
        return [
          Text('D08 · Cover artwork', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 4),
          Text('Demo mode: pick a local artwork style. No file upload is sent.', style: VhTypography.caption(vh.textMuted)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: DistributionController.artworks.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (context, i) {
              final id = DistributionController.artworks[i];
              final selected = d.artworkId == id;
              final colors = switch (i) {
                0 => vh.groupBlue,
                1 => vh.groupOrange,
                2 => vh.groupNavy,
                _ => vh.groupGreen,
              };
              return GestureDetector(
                onTap: () => controller.setDraft(d.copyWith(artworkId: id)),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(colors: colors),
                    border: Border.all(color: selected ? vh.textPrimary : Colors.transparent, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.album_rounded, color: vh.white, size: 44),
                      const SizedBox(height: 6),
                      Text(d.title.isEmpty ? 'Cover ${i + 1}' : d.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.badge(vh.white)),
                      if (selected) Icon(Icons.check_circle, color: vh.white, size: 20),
                    ],
                  ),
                ),
              );
            },
          ),
          if (errors['artwork'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['artwork']!),
          ],
        ];
      case 4:
        return [
          Text('D09 · Platforms', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final p in DistributionController.platforms)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                onTap: () {
                  final next = Set<String>.from(d.platforms);
                  if (!next.remove(p)) next.add(p);
                  controller.setDraft(d.copyWith(platforms: next));
                },
                child: Row(
                  children: [
                    Icon(
                      d.platforms.contains(p) ? Icons.check_box : Icons.check_box_outline_blank,
                      color: d.platforms.contains(p) ? vh.brandBlue : vh.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p, style: VhTypography.bodyStrong(vh.textPrimary))),
                  ],
                ),
              ),
            ),
          if (errors['platforms'] != null) VhBanner(message: errors['platforms']!),
        ];
      case 5:
        return [
          Text('D10 · Release date', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _date,
            label: 'Release date',
            hint: 'YYYY-MM-DD',
            errorText: errors['releaseDate'],
            onChanged: (v) => controller.setDraft(d.copyWith(releaseDate: v)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final preset in ['2027-01-15', '2027-02-01', '2027-03-01'])
                VhChip(
                  label: preset,
                  selected: d.releaseDate == preset,
                  onTap: () {
                    _date.text = preset;
                    controller.setDraft(d.copyWith(releaseDate: preset));
                  },
                ),
            ],
          ),
        ];
      case 6:
        return [
          Text('D11 · Copyright', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            radius: 14,
            onTap: () => controller.setDraft(d.copyWith(copyright: !d.copyright)),
            child: Row(
              children: [
                Icon(d.copyright ? Icons.check_box : Icons.check_box_outline_blank, color: d.copyright ? vh.brandBlue : vh.textMuted),
                const SizedBox(width: 10),
                const Expanded(child: Text('I own the rights to this recording and composition.')),
              ],
            ),
          ),
          const SizedBox(height: 10),
          VhCard(
            radius: 14,
            onTap: () => controller.setDraft(d.copyWith(ownership: !d.ownership)),
            child: Row(
              children: [
                Icon(d.ownership ? Icons.check_box : Icons.check_box_outline_blank, color: d.ownership ? vh.brandBlue : vh.textMuted),
                const SizedBox(width: 10),
                const Expanded(child: Text('This recording is original and does not copy another work.')),
              ],
            ),
          ),
          if (errors['copyright'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['copyright']!),
          ],
          if (errors['ownership'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['ownership']!),
          ],
        ];
      default:
        return [
          Text('D12 · Review', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            radius: 18,
            child: Column(
              children: [
                _row(vh, 'Track', d.trackId == null ? '-' : DistributionController.trackTitle(d.trackId!)),
                _row(vh, 'Title', d.title),
                _row(vh, 'Genre', d.genre),
                _row(vh, 'Artist', d.featuring.isEmpty ? d.artist : '${d.artist} ft. ${d.featuring}'),
                _row(vh, 'Artwork', d.artworkId ?? '-'),
                _row(vh, 'Platforms', d.platforms.join(', ')),
                _row(vh, 'Release date', d.releaseDate),
                _row(vh, 'Rights confirmed', d.copyright && d.ownership ? 'Yes' : 'No'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          VhBanner(
            isError: false,
            message: 'Continue to payment confirmation. The release fee is ${VhFormat.naira(DistributionController.releaseFee)}.',
          ),
        ];
    }
  }
}

class ReleasesScreen extends ConsumerWidget {
  const ReleasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final releases = ref.watch(distributionControllerProvider).releases;
    return Scaffold(
      appBar: const VhTopBar(title: 'My Releases', subtitle: 'D19-D26 · Submission status and analytics'),
      body: releases.isEmpty
          ? VhEmptyState(
              title: 'No releases yet',
              message: 'Start a release from the distribution landing.',
              icon: Icons.cloud_upload_outlined,
              actionLabel: 'Start a release',
              onAction: () => context.push(Routes.distributionWizard),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: releases.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = releases[i];
                return VhCard(
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(r.title, style: VhTypography.cardTitle(vh.textPrimary))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: vh.brandBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                            child: Text('Submitted', style: VhTypography.badge(vh.brandBlue)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${r.artist} · ${r.releaseDate} · fee ${VhFormat.naira(r.fee)}', style: VhTypography.caption(vh.textSecondary)),
                      const SizedBox(height: 6),
                      Text(r.platforms.join(' · '), style: VhTypography.caption(vh.textSecondary)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.bar_chart_rounded, size: 16, color: vh.textMuted),
                          const SizedBox(width: 4),
                          Text('Post-release analytics appear here after the release date.', style: VhTypography.caption(vh.textMuted)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

Widget _row(VhColors vh, String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: Text(label, style: VhTypography.caption(vh.textSecondary))),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
