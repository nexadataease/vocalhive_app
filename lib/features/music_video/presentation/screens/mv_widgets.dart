// Parts shared by the Music Video screens.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../vocalhive/data/home_seed.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../domain/music_video.dart';

const mvGreen = Color(0xFF0B815A);
const mvRed = Color(0xFFDC2626);
const mvOrange = Color(0xFFD97706);
const mvInk = Color(0xFF0B1B3F);
const mvHeroSub = Color(0xFFDCE7FF);
const mvGold = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFC24A), Color(0xFFF59E0B)],
);
const mvHero = LinearGradient(
  begin: Alignment(0.3, -1),
  end: Alignment(-0.3, 1),
  colors: [Color(0xFF3B6FF2), Color(0xFF1E3FA5)],
);

/// Inter at an exact size, with the variable font's weight axis set.
/// The smallest texts are a little larger than in Figma, to stay readable.
TextStyle mvText(Color color, double size, [FontWeight weight = FontWeight.w400]) =>
    TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

const mvBold = FontWeight.w700;
const mvSemi = FontWeight.w600;

bool mvDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// "500 V-Coins".
String mvCoins(num value) => '${VhFormat.thousands(value)} V-Coins';

void mvNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

LinearGradient mvGradient(VideoColors colors) => LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [colors.$1, colors.$2],
    );

/// Logo bar, title, the page and the bottom bar.
class MvPage extends ConsumerWidget {
  const MvPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.action,
    this.onAction,
    this.bottom,
  });
  final String title;
  final String subtitle;
  final List<Widget> children;

  /// Blue text on the right of the title.
  final String? action;
  final VoidCallback? onAction;

  /// Buttons that stay above the bottom bar.
  final Widget? bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);
    return Scaffold(
      backgroundColor: vh.bgBase,
      bottomNavigationBar: VhBottomNav(
        currentIndex: 0,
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 14, 5),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/vocalhive-logo-official.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox(width: 40),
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
                            'Vocalhive',
                            style: mvText(const Color(0xFF2456DD), 20.5, mvBold),
                          ),
                          Text(
                            '...unmute the future',
                            style: mvText(vh.textSecondary, 8.2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _Bell(unread),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: 'Profile',
                    child: GestureDetector(
                      onTap: () => context.push(Routes.profile),
                      child: Container(
                        width: 38,
                        height: 38,
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFF7B022),
                        ),
                        child: Image.asset(
                          HomeSeed.userAvatar,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const SizedBox(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: mvDark(context)
                        ? [vh.bgSurface, vh.bgBase]
                        : const [Color(0xFFEBF0FB), Colors.white],
                  ),
                ),
                child: Column(
                  children: [
                    _titleRow(context, vh),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
                        children: children,
                      ),
                    ),
                    if (bottom case final buttons?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
                        child: buttons,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleRow(BuildContext context, VhColors vh) => Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => context.canPop()
                ? context.pop()
                // From the first page, Back leaves the generator.
                : context.go(
                    GoRouterState.of(context).uri.path == Routes.musicVideo
                        ? Routes.home
                        : Routes.musicVideo,
                  ),
            padding: const EdgeInsets.only(left: 10),
            constraints: const BoxConstraints.tightFor(width: 38, height: 32),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              CupertinoIcons.chevron_left,
              size: 15,
              color: vh.textPrimary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textPrimary, 12.8, mvBold),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textSecondary, 7.6),
                ),
              ],
            ),
          ),
          if (action case final label?)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 30),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(label, style: mvText(vh.brandBlue, 8.4, mvBold)),
            ),
        ],
      );
}

class _Bell extends StatelessWidget {
  const _Bell(this.unread);
  final int unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Notifications, $unread unread',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(Routes.notifications),
        child: SizedBox(
          width: 38,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: vh.textPrimary,
              ),
              if (unread > 0)
                Positioned(
                  top: 2,
                  right: 3,
                  child: Container(
                    width: 13,
                    height: 13,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: vh.liveRed,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      textScaler: TextScaler.noScaling,
                      style: mvText(Colors.white, 7.4, mvBold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White card with a thin edge.
class MvCard extends StatelessWidget {
  const MvCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.minHeight = 0,
    this.onTap,
    this.selected = false,
    this.color,
    this.borderColor,
    this.radius = 14,
  });
  final Widget child;
  final EdgeInsets padding;
  final double minHeight;
  final VoidCallback? onTap;

  /// Blue edge and a pale blue background.
  final bool selected;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: color ??
          (selected && !mvDark(context) ? const Color(0xFFF7FAFF) : vh.bgBase),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: borderColor ??
              (selected
                  ? vh.brandBlue
                  : mvDark(context)
                      ? vh.border
                      : const Color(0xFFDCE4F5)),
          width: selected ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),
          padding: padding,
          alignment: minHeight > 0 ? Alignment.centerLeft : null,
          child: child,
        ),
      ),
    );
  }
}

/// Orange mark, a heading and an optional blue text on the right.
class MvHeading extends StatelessWidget {
  const MvHeading(
    this.title, {
    super.key,
    this.note,
    this.onNote,
    this.top = 11,
  });
  final String title;
  final String? note;
  final VoidCallback? onNote;

  /// Space above.
  final double top;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 11,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: mvText(vh.textPrimary, 10.2, mvBold),
            ),
          ),
          if (note case final text?)
            InkWell(
              onTap: onNote,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Text(
                  text,
                  style: mvText(vh.brandBlue, 8.2, mvBold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pale blue box with an icon, a blue title and an explanation.
class MvNote extends StatelessWidget {
  const MvNote({
    super.key,
    required this.title,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.warning = false,
    this.minHeight = 54,
  });
  final String title;
  final String text;
  final IconData icon;

  /// Yellow instead of blue.
  final bool warning;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = mvDark(context);
    final main = warning
        ? (dark ? const Color(0xFFFFC46B) : const Color(0xFF92400E))
        : vh.brandBlue;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: warning
            ? (dark
                ? mvOrange.withValues(alpha: 0.16)
                : const Color(0xFFFFF8EC))
            : (dark ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warning
              ? const Color(0xFFF5D9A6)
              : vh.brandBlue.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 13, color: warning ? mvOrange : main),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: mvText(main, 8.6, mvBold)),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: mvText(warning ? main : vh.textSecondary, 7.5)
                      .copyWith(height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum MvLook { gold, blue, pale, red }

class MvButton extends StatelessWidget {
  const MvButton({
    super.key,
    required this.label,
    required this.onTap,
    this.look = MvLook.gold,
    this.icon,
    this.height = 40,
    this.size,
  });
  final String label;
  final VoidCallback? onTap;
  final MvLook look;
  final IconData? icon;
  final double height;

  /// Size of the text.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = mvDark(context);
    final color = switch (look) {
      MvLook.gold => mvInk,
      MvLook.blue => vh.brandBlue,
      MvLook.pale => vh.textSecondary,
      MvLook.red => mvRed,
    };
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: look == MvLook.gold ? mvGold : null,
            color: switch (look) {
              MvLook.gold => null,
              MvLook.blue => vh.bgSurfaceBlue,
              MvLook.pale => dark ? vh.bgBase : const Color(0xFFF5F7FC),
              MvLook.red => mvRed.withValues(alpha: 0.09),
            },
            border: look == MvLook.pale
                ? Border.all(
                    color: dark ? vh.border : const Color(0xFFDCE4F5),
                  )
                : null,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon case final symbol?) ...[
                    Icon(symbol, size: 12, color: color),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(
                        color,
                        size ?? (look == MvLook.gold ? 9.8 : 9),
                        mvBold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two buttons next to each other, as at the foot of most pages.
class MvButtonPair extends StatelessWidget {
  const MvButtonPair({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 110,
    this.rightFlex = 240,
    this.gap = 8,
  });
  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(flex: leftFlex, child: left),
          SizedBox(width: gap),
          Expanded(flex: rightFlex, child: right),
        ],
      );
}

/// Rounded choice, gold when it is selected.
class MvChip extends StatelessWidget {
  const MvChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 22,
    this.enabled = true,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  /// A choice that does not work looks dim; a tap can still say why.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              gradient: selected ? mvGold : null,
              color: selected ? null : vh.bgBase,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: selected
                    ? const Color(0xFFF9AC24)
                    : mvDark(context)
                        ? vh.border
                        : const Color(0xFFD3DEF4),
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: mvText(
                  selected ? mvInk : vh.textSecondary,
                  7.6,
                  selected ? mvBold : mvSemi,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "✓ Selected" in a coloured outline.
class MvPill extends StatelessWidget {
  const MvPill(this.label, {super.key, this.color = mvGreen, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? Icons.check_rounded, size: 9.5, color: color),
            const SizedBox(width: 3),
            Text(label, style: mvText(color, 7.4, mvSemi)),
          ],
        ),
      );
}

/// Icon in a pale circle.
class MvIconDot extends StatelessWidget {
  const MvIconDot(
    this.icon, {
    super.key,
    this.size = 26,
    this.color,
    this.background,
    this.iconSize,
  });
  final IconData icon;
  final double size;
  final Color? color;
  final Color? background;
  final double? iconSize;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background ??
              color?.withValues(alpha: 0.12) ??
              context.vh.bgSurfaceBlue,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: iconSize ?? size * 0.48,
          color: color ?? context.vh.brandBlue,
        ),
      );
}

/// Square cover with a pale circle and an icon in it.
class MvArt extends StatelessWidget {
  const MvArt(
    this.colors, {
    super.key,
    this.size = 36,
    this.icon = CupertinoIcons.music_note_2,
  });
  final VideoColors colors;
  final double size;

  /// No icon when null.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: mvGradient(colors),
          borderRadius: BorderRadius.circular(size * 0.2),
        ),
        child: Container(
          width: size * 0.72,
          height: size * 0.72,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: icon == null
              ? null
              : Icon(icon, size: size * 0.42, color: Colors.white),
        ),
      );
}

/// Poster of a video with the play sign and its length.
class MvPoster extends StatelessWidget {
  const MvPoster(
    this.job, {
    super.key,
    required this.width,
    required this.height,
    this.glow = 42,
    this.play = 25,
  });
  final VideoJob job;
  final double width;
  final double height;
  final double glow;
  final double play;

  @override
  Widget build(BuildContext context) {
    final done = job.status == VideoStatus.completed;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: mvGradient(job.setup.track.poster),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: glow,
            height: glow,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: done
                ? Container(
                    width: play,
                    height: play,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: play * 0.62,
                      color: mvInk,
                    ),
                  )
                : Icon(
                    job.status == VideoStatus.processing
                        ? Icons.schedule
                        : Icons.warning_rounded,
                    size: glow * 0.52,
                    color: Colors.white,
                  ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: MvLength(job.seconds),
          ),
        ],
      ),
    );
  }
}

/// "0:10" on a dark background.
class MvLength extends StatelessWidget {
  const MvLength(this.seconds, {super.key});
  final int seconds;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 16, minWidth: 29),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xCC0F172A),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          videoClock(seconds),
          textAlign: TextAlign.center,
          style: mvText(Colors.white, 7.6, mvBold),
        ),
      );
}

/// Gold coin.
class MvCoin extends StatelessWidget {
  const MvCoin(this.size, {super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFF8A71B),
          shape: BoxShape.circle,
        ),
        child: Container(
          width: size * 0.38,
          height: size * 0.38,
          decoration: const BoxDecoration(
            color: Color(0xFF653B00),
            shape: BoxShape.circle,
          ),
        ),
      );
}

/// Lines with a name on the left and a value on the right.
class MvRows extends StatelessWidget {
  const MvRows(this.rows, {super.key, this.lines = true, this.gap = 3.6});

  /// Name, value and the colour of the value (null for normal).
  final List<(String, String, Color?)> rows;
  final bool lines;

  /// Space above and below each text.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (final (index, (name, value, color)) in rows.indexed) ...[
          if (index > 0 && lines)
            Divider(
              height: 1,
              thickness: 1,
              color: vh.border.withValues(alpha: 0.75),
            ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: gap),
            child: Row(
              children: [
                Text(name, style: mvText(vh.textSecondary, 8)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: mvText(color ?? vh.textPrimary, 8, mvBold),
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

/// Small blue switch.
class MvSwitch extends StatelessWidget {
  const MvSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: value,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 26,
              height: 14,
              padding: const EdgeInsets.all(2),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value
                    ? context.vh.brandBlue
                    : context.vh.textMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      );
}

/// Icon, name, details and a switch.
class MvSwitchRow extends StatelessWidget {
  const MvSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.details,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String details;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        Icon(icon, size: 13, color: vh.textSecondary),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: mvText(vh.textPrimary, 8.4, mvSemi)),
              const SizedBox(height: 1),
              Text(details, style: mvText(vh.textSecondary, 7.3)),
            ],
          ),
        ),
        MvSwitch(value: value, onChanged: onChanged, label: title),
      ],
    );
  }
}

/// Round selection mark.
class MvRadio extends StatelessWidget {
  const MvRadio(this.selected, {super.key, this.size = 14});
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final blue = context.vh.brandBlue;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? blue : blue.withValues(alpha: 0.3),
          width: 1.4,
        ),
      ),
      child: selected
          ? Container(
              width: size / 2,
              height: size / 2,
              decoration: BoxDecoration(color: blue, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

/// Text box in the style of these pages.
class MvField extends StatelessWidget {
  const MvField({
    super.key,
    required this.controller,
    this.hint = '',
    this.onChanged,
    this.onSubmitted,
    this.icon,
    this.trailing,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.keyboard,
    this.background,
    this.autofocus = false,
    this.focusNode,
  });
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? icon;
  final Widget? trailing;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboard;
  final Color? background;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    OutlineInputBorder edge(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: color),
        );
    final line = mvDark(context) ? vh.border : const Color(0xFFDCE4F5);
    const box = BoxConstraints(minWidth: 32, minHeight: 30);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboard,
      style: mvText(vh.textPrimary, 8.6),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: background ?? vh.bgBase,
        counterText: '',
        hintText: hint,
        hintMaxLines: maxLines,
        hintStyle: mvText(vh.textMuted, 8.6),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        prefixIcon: icon == null
            ? null
            : Icon(icon, size: 14, color: vh.textSecondary),
        prefixIconConstraints: box,
        suffixIcon: trailing,
        suffixIconConstraints: box,
        border: edge(line),
        enabledBorder: edge(line),
        focusedBorder: edge(vh.brandBlue),
      ),
    );
  }
}

/// Asks for one line of text. Null when the person cancels.
Future<String?> askMvText(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
  String action = 'Save',
  String? Function(String text)? check,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: title,
        initial: initial,
        hint: hint,
        action: action,
        check: check,
      ),
    );

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.hint,
    required this.action,
    required this.check,
  });
  final String title;
  final String initial;
  final String hint;
  final String action;
  final String? Function(String text)? check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final text = _text.text.trim();
    final error = widget.check?.call(text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AlertDialog(
      backgroundColor: vh.bgBase,
      title: Text(widget.title, style: mvText(vh.textPrimary, 15, mvBold)),
      content: TextField(
        controller: _text,
        autofocus: true,
        style: mvText(vh.textPrimary, 13),
        decoration: InputDecoration(hintText: widget.hint, errorText: _error),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _done, child: Text(widget.action)),
      ],
    );
  }
}

/// Yes or no. True for yes.
Future<bool> askMvSure(
  BuildContext context, {
  required String title,
  required String text,
  required String yes,
}) async {
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      backgroundColor: dialog.vh.bgBase,
      title: Text(title, style: mvText(dialog.vh.textPrimary, 15, mvBold)),
      content: Text(text, style: mvText(dialog.vh.textSecondary, 12.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Keep it'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(yes, style: const TextStyle(color: mvRed)),
        ),
      ],
    ),
  );
  return sure ?? false;
}

/// Yellow box behind the coins of a request.
BoxDecoration mvCostBox(BuildContext context) => BoxDecoration(
      color: mvDark(context)
          ? mvOrange.withValues(alpha: 0.16)
          : const Color(0xFFFFF8EC),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFF5D9A6)),
    );

/// Brown text on that box.
Color mvCostText(BuildContext context) =>
    mvDark(context) ? const Color(0xFFFFC46B) : const Color(0xFF854D0E);
