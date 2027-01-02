// Music Video — Figma: the empty library M21, Generation History M22 (M23 when
// it is empty) and the loading and error states M24.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../domain/music_video.dart';
import '../providers/music_video_controller.dart';
import 'mv_widgets.dart';

// -------------------------------------------------------------- Empty pages

/// Picture, title, text and two buttons for a page without content.
class _EmptyHero extends StatelessWidget {
  const _EmptyHero({
    required this.icon,
    required this.colors,
    required this.extras,
    required this.title,
    required this.text,
    required this.buttons,
  });
  final IconData icon;
  final VideoColors colors;

  /// Small marks on the edge of the circle.
  final List<Widget> extras;
  final String title;
  final String text;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: vh.bgBase,
                  shape: BoxShape.circle,
                  border: Border.all(color: vh.border),
                ),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: mvGradient(colors),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 21, color: Colors.white),
                ),
              ),
              ...extras,
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: mvText(vh.textPrimary, 13.6, mvBold),
        ),
        const SizedBox(height: 4),
        Text(
          text,
          textAlign: TextAlign.center,
          style: mvText(vh.textSecondary, 8.2).copyWith(height: 1.58),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: buttons),
        ),
      ],
    );
  }
}

class _Explained extends StatelessWidget {
  const _Explained({
    required this.icon,
    required this.title,
    required this.text,
    this.size = 24,
    this.color,
  });

  /// An icon, or the gold coin when null.
  final IconData? icon;
  final String title;
  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        if (icon case final symbol?)
          MvIconDot(symbol, size: size, color: color)
        else
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              shape: BoxShape.circle,
            ),
            child: const MvCoin(12),
          ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: mvText(vh.textPrimary, 8.6, mvBold)),
              const SizedBox(height: 3),
              Text(text, style: mvText(vh.textSecondary, 7.3)),
            ],
          ),
        ),
      ],
    );
  }
}

/// M21 · My Music Videos without videos.
class MvEmptyLibrary extends ConsumerWidget {
  const MvEmptyLibrary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        children: [
          const SizedBox(height: 16),
          _EmptyHero(
            icon: CupertinoIcons.film,
            colors: const (Color(0xFF7C3AED), Color(0xFF1E40AF)),
            extras: const [
              Positioned(
                right: 15,
                top: 10,
                child: Icon(
                  Icons.auto_awesome,
                  size: 15,
                  color: Color(0xFFF59E0B),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 22,
                child: Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ],
            title: 'No music videos yet',
            text: 'Turn your songs into visuals.\n'
                'Start with a track from your Studio,\n'
                'or upload your own audio.',
            buttons: [
              MvButton(
                label: 'Create Music Video',
                icon: Icons.auto_awesome,
                height: 42,
                onTap: () => context.push(Routes.musicVideoCreate),
              ),
              const SizedBox(height: 10),
              MvButton(
                label: 'Try Lyrics Video',
                icon: Icons.subtitles_outlined,
                look: MvLook.blue,
                height: 36,
                onTap: () => context.push(Routes.musicVideoLyrics),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MvCard(
            minHeight: 108,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              children: [
                const _Explained(
                  icon: CupertinoIcons.film,
                  title: 'Music Video',
                  text: 'Song, upload or audio URL → AI video',
                  size: 28,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Divider(height: 1, color: context.vh.border),
                ),
                const _Explained(
                  icon: Icons.subtitles_outlined,
                  title: 'Lyrics Video',
                  text: '7 animated lyric layouts · 4 ratios',
                  size: 28,
                  color: mvOrange,
                ),
              ],
            ),
          ),
        ],
      );
}

/// M23 · Generation History without requests.
class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SizedBox(height: 50),
          _EmptyHero(
            icon: Icons.schedule,
            colors: const (Color(0xFF1D4ED8), Color(0xFF3B82F6)),
            extras: const [
              Positioned(right: 7, bottom: 34, child: MvCoin(26)),
            ],
            title: 'No generation history yet',
            text: 'Music video tasks, coin charges and refunds\n'
                'will appear here with their wallet references.',
            buttons: [
              MvButton(
                label: 'Create Music Video',
                icon: Icons.auto_awesome,
                height: 42,
                onTap: () => context.push(Routes.musicVideoCreate),
              ),
              const SizedBox(height: 10),
              MvButton(
                label: 'Open Coin Wallet',
                icon: Icons.account_balance_wallet,
                look: MvLook.blue,
                height: 36,
                onTap: () => context.push(Routes.wallet),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MvCard(
            minHeight: 126,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What history shows',
                  style: mvText(context.vh.textPrimary, 8.6, mvBold),
                ),
                const SizedBox(height: 9),
                const _Explained(
                  icon: Icons.article_outlined,
                  title: 'Task reference and status',
                  text: 'Completed, failed or expired',
                ),
                const SizedBox(height: 7),
                const _Explained(
                  icon: null,
                  title: 'Coin cost and refund',
                  text: 'Charge, hold, release and refund',
                ),
                const SizedBox(height: 7),
                const _Explained(
                  icon: Icons.account_balance_wallet,
                  title: 'Wallet transaction link',
                  text: 'TX and RF references in the ledger',
                ),
              ],
            ),
          ),
        ],
      );
}

// M22 · Generation History.
class MusicVideoHistoryScreen extends ConsumerStatefulWidget {
  const MusicVideoHistoryScreen({super.key, this.previewEmpty = false});

  /// Shows the page as it looks without requests (M23).
  final bool previewEmpty;

  @override
  ConsumerState<MusicVideoHistoryScreen> createState() =>
      _MusicVideoHistoryScreenState();
}

class _MusicVideoHistoryScreenState
    extends ConsumerState<MusicVideoHistoryScreen> {
  /// Shows every line when null.
  CoinMove? _move;

  /// Shows both kinds when null.
  VideoKind? _kind;

  Future<void> _filter() => showVhSheet<void>(
        context: context,
        builder: (sheet) => VhSheet(
          title: 'Show',
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (label, kind) in const [
                  ('All videos', null),
                  ('Music videos', VideoKind.music),
                  ('Lyrics videos', VideoKind.lyrics),
                ])
                  ListTile(
                    title: Text(label),
                    trailing: MvRadio(_kind == kind, size: 18),
                    onTap: () {
                      setState(() => _kind = kind);
                      Navigator.of(sheet).pop();
                    },
                  ),
              ],
            ),
          ),
        ),
      );

  void _open(VideoJob job) => job.isDeleted
      ? mvNotice(context, 'This video was deleted.')
      : context.push('/music-video/job/${job.id}');

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final jobs = widget.previewEmpty
        ? const <VideoJob>[]
        : ref.watch(musicVideoControllerProvider.select((s) => s.jobs));
    const title = 'Generation History';
    const subtitle = 'Music video tasks and V-Coin transactions';
    void wallet() => context.push(Routes.wallet);

    if (jobs.isEmpty) {
      return MvPage(
        title: title,
        subtitle: subtitle,
        action: 'Wallet',
        onAction: wallet,
        children: const [_EmptyHistory()],
      );
    }

    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final lines = [
      for (final line in VideoCoinLine.of(jobs))
        if ((_move == null || line.move == _move) &&
            (_kind == null || line.job.setup.kind == _kind))
          line,
    ];
    return MvPage(
      title: title,
      subtitle: subtitle,
      action: _kind == null ? 'Filter' : 'Filter · 1',
      onAction: _filter,
      children: [
        MvCard(
          minHeight: 42,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(
            children: [
              const MvCoin(24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vocalhive Coin Wallet',
                      style: mvText(vh.textSecondary, 7.3),
                    ),
                    Text(
                      mvCoins(coins),
                      style: mvText(vh.textPrimary, 10, mvBold),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 74,
                child: MvButton(
                  label: 'Open Wallet',
                  look: MvLook.blue,
                  height: 22,
                  size: 7.4,
                  onTap: wallet,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final (label, move) in const [
              ('All', null),
              ('Charges', CoinMove.charge),
              ('Refunds', CoinMove.refund),
              ('Holds', CoinMove.hold),
            ])
              MvChip(
                label: label,
                selected: _move == move,
                onTap: () => setState(() => _move = move),
              ),
          ],
        ),
        const SizedBox(height: 10),
        MvCard(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            children: [
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    'Nothing here yet.',
                    style: mvText(vh.textSecondary, 9),
                  ),
                ),
              for (final (index, line) in lines.indexed) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 14,
                    endIndent: 12,
                    color: vh.border,
                  ),
                _HistoryLine(line, onTap: () => _open(line.job)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        const MvNote(
          title: 'Every task is traceable',
          icon: Icons.verified_user,
          text: 'Each charge, hold and refund links the task ID to a Vocalhive '
              'wallet transaction. Records match the Coin Wallet history.',
        ),
        const SizedBox(height: 24),
        MvButton(
          label: 'Open Wallet Transactions',
          icon: Icons.account_balance_wallet,
          look: MvLook.blue,
          height: 34,
          size: 8.6,
          onTap: () => context.push(Routes.walletHistory),
        ),
      ],
    );
  }
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine(this.line, {required this.onTap});
  final VideoCoinLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final job = line.job;
    final reason = job.errorCode == 'cancelled' ? 'cancelled' : 'failed';
    final (color, details) = switch (line.move) {
      CoinMove.hold => (mvOrange, 'hold · ${job.chargeReference}'),
      CoinMove.charge => (vh.textPrimary, 'charged · ${job.chargeReference}'),
      CoinMove.refund => (mvGreen, 'refund · wallet'),
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.isRefund ? 'Refund · $reason task ${job.id}' : job.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mvText(vh.textPrimary, 8.5, mvBold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${videoDateTime(line.time)} · '
                    '${line.isRefund ? job.refundReference : job.id}',
                    style: mvText(vh.textSecondary, 7.2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${line.isRefund ? '+' : '−'} ${mvCoins(job.cost)}',
                  style: mvText(color, 8.4, mvBold),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: mvText(vh.textPrimary, 7.1, FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------- Loading and errors

/// Grey shape of a video card while the list loads.
class MvSkeletonCard extends StatefulWidget {
  const MvSkeletonCard({super.key});

  @override
  State<MvSkeletonCard> createState() => _MvSkeletonCardState();
}

class _MvSkeletonCardState extends State<MvSkeletonCard>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = mvDark(context);
    final strong = dark ? vh.border : const Color(0xFFE1E8F4);
    final soft =
        dark ? vh.border.withValues(alpha: 0.6) : const Color(0xFFE9EEF8);
    Widget block(double width, double height, Color color, double radius) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
          ),
        );
    return Semantics(
      label: 'Loading',
      child: Container(
        height: 62,
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        decoration: BoxDecoration(
          color: dark ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
          borderRadius: BorderRadius.circular(14),
        ),
        child: FadeTransition(
          opacity: Tween(begin: 0.55, end: 1.0).animate(_pulse),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              block(76, 46, strong, 10),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    block(150, 10, strong, 5),
                    const SizedBox(height: 6),
                    block(112, 8, soft, 4),
                    const SizedBox(height: 6),
                    block(66, 13, soft, 6),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: block(58, 16, soft, 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red or yellow card that says what is wrong, with one button.
class MvErrorCard extends StatelessWidget {
  /// The app cannot reach the server.
  const MvErrorCard.offline({super.key, required this.onTap})
      : icon = Icons.cloud_outlined,
        title = 'Could not reach Vocalhive',
        text = 'Check your connection and try again. Your task keeps running '
            'on the server.',
        button = 'Try Again',
        red = true;

  /// The video service's own link has ended.
  const MvErrorCard.expired({super.key, required this.onTap})
      : icon = Icons.schedule,
        title = 'Mureka source link expired',
        text = 'The 24-hour Mureka link has ended. Your Vocalhive stored copy '
            'is still available in My Music Videos.',
        button = 'Open My Videos',
        red = false;

  final IconData icon;
  final String title;
  final String text;
  final String button;
  final bool red;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = mvDark(context);
    final color = red ? mvRed : mvOrange;
    final ink = red
        ? (dark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B))
        : (dark ? const Color(0xFFFFC46B) : const Color(0xFF92400E));
    final pale = dark
        ? color.withValues(alpha: 0.24)
        : red
            ? Colors.white
            : const Color(0xFFFFE9C7);
    return Container(
      constraints: const BoxConstraints(minHeight: 86),
      padding: const EdgeInsets.fromLTRB(12, 11, 14, 8),
      decoration: BoxDecoration(
        color: dark
            ? color.withValues(alpha: 0.14)
            : red
                ? const Color(0xFFFDECEC)
                : const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: red ? const Color(0xFFF5B5B5) : const Color(0xFFF5D9A6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: MvIconDot(
                  icon,
                  size: 30,
                  iconSize: 15,
                  color: red ? mvRed : ink,
                  background: pale,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: mvText(ink, 8.9, mvBold)),
                    const SizedBox(height: 4),
                    Text(text, style: mvText(ink, 7.6).copyWith(height: 1.25)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Material(
            color: pale,
            borderRadius: BorderRadius.circular(11),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 23, vertical: 7),
                child: Text(
                  button,
                  style: mvText(red && !dark ? mvRed : ink, 7.8, mvBold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// M24 · Loading and Error States. A page for the team to look at them all.
class MusicVideoStatesScreen extends StatelessWidget {
  const MusicVideoStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    void tryAgain() =>
        mvNotice(context, 'Here the app asks the server again.');
    void videos() => context.push(Routes.musicVideoLibrary);

    Widget tile((String, String, String) state) => Expanded(
          child: MvCard(
            minHeight: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            onTap: () => context.push(state.$3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.$1, style: mvText(vh.textPrimary, 8.3, mvBold)),
                const SizedBox(height: 3),
                Text(state.$2, style: mvText(vh.textSecondary, 7.1)),
              ],
            ),
          ),
        );

    return MvPage(
      title: 'States',
      subtitle: 'Loading, connection and expired-link states',
      action: 'Help',
      onAction: () => context.push(Routes.settingsHelp),
      children: [
        const MvHeading('Loading · My Music Videos', note: 'Skeleton', top: 0),
        const MvSkeletonCard(),
        const SizedBox(height: 8),
        const MvSkeletonCard(),
        const SizedBox(height: 4),
        MvHeading(
          'Error · Connection interrupted',
          note: 'Retry',
          onNote: tryAgain,
        ),
        MvErrorCard.offline(onTap: tryAgain),
        const SizedBox(height: 6),
        const MvHeading(
          'Error · Video link expired',
          note: 'Stored copy safe',
        ),
        MvErrorCard.expired(onTap: videos),
        const SizedBox(height: 8),
        const MvHeading('More states in this module'),
        Row(
          spacing: 4,
          children: [
            tile((
              'M12 · Completed',
              'Video ready with actions',
              '/music-video/job/MV-48213',
            )),
            tile((
              'M18 · Generation failed',
              'Error, refund and retry',
              '/music-video/job/MV-48190',
            )),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          spacing: 4,
          children: [
            tile((
              'M21 · Empty library',
              'No music videos yet',
              '${Routes.musicVideoLibrary}?empty=1',
            )),
            tile((
              'M23 · Empty history',
              'No tasks yet',
              '${Routes.musicVideoHistory}?empty=1',
            )),
          ],
        ),
      ],
    );
  }
}
