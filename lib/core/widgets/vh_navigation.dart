// Shared widgets: VhBottomNav, VhTopBar, VhSheet, VhPillTabs.
// Figma: 05 · Community Home (2:243) Bottom Navigation 2:446, Nav · Create 2:465.
import 'package:flutter/material.dart';

import 'vh_inputs.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class VhBottomNav extends StatelessWidget {
  const VhBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onCreate,
    this.onContests,
    this.dark = false,
  });

  /// Navy bar for full-screen video pages such as Reels.
  final bool dark;

  /// 0 Home, 1 Discover, 2 Contests (slot 3), 3 More (slot 4).
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onCreate;
  final VoidCallback? onContests;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF081129) : vh.bgBase,
        boxShadow: [
          if (!dark)
            BoxShadow(
              color: darkMode
                  ? Colors.black.withValues(alpha: 0.55)
                  : const Color(0xFF0B1F4B).withValues(alpha: 0.16),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  active: currentIndex == 0,
                  onTap: () => onTap(0),
                  dark: dark,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.search,
                  activeIcon: Icons.search,
                  label: 'Discover',
                  active: currentIndex == 1,
                  onTap: () => onTap(1),
                  dark: dark,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: const Alignment(0, -0.55),
                  child: Semantics(
                    button: true,
                    label: 'Create',
                    child: InkWell(
                      onTap: onCreate ?? () => _showCreateFallback(context),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: dark ? 62 : 54,
                        height: dark ? 62 : 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: vh.brandBlue,
                          border: dark
                              ? Border.all(color: vh.white, width: 4)
                              : null,
                        ),
                        child: Icon(Icons.add_rounded, color: vh.white, size: 28),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.emoji_events,
                  activeIcon: Icons.emoji_events,
                  label: 'Contests',
                  active: currentIndex == 2,
                  onTap: () => onTap(2),
                  dark: dark,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.menu,
                  activeIcon: Icons.menu,
                  label: 'More',
                  active: currentIndex == 3,
                  onTap: () => onTap(3),
                  dark: dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateFallback(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Create menu is not connected on this screen.')),
    );
  }
}




class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.dark,
  });

  final bool dark;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = dark
        ? (active ? const Color(0xFF4E8DFF) : const Color(0xFFB5B8BF))
        : (active ? vh.brandBlue : vh.textSecondary);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VhTypography.badge(color).copyWith(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: active ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VhTopBar extends StatelessWidget implements PreferredSizeWidget {
  const VhTopBar({
    super.key,
    this.title,
    this.onBack,
    this.actions = const [],
    this.showBack = true,
    this.centerTitle = false,
    this.subtitle,
    this.backgroundColor,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool showBack;
  final bool centerTitle;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: backgroundColor ?? vh.scaffold,
      centerTitle: centerTitle,
      leadingWidth: 64,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Back',
                  child: InkWell(
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: vh.bgBase,
                        shape: BoxShape.circle,
                        border: Border.all(color: vh.border),
                      ),
                      child: Icon(Icons.chevron_left, color: vh.textPrimary),
                    ),
                  ),
                ),
              ),
            )
          : null,
      title: title == null
          ? null
          : Column(
              crossAxisAlignment:
                  centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VhTypography.title(vh.textPrimary),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VhTypography.caption(vh.textSecondary),
                  ),
              ],
            ),
      actions: [
        ...actions,
        const SizedBox(width: 12),
      ],
    );
  }
}

class VhSheet extends StatelessWidget {
  const VhSheet({
    super.key,
    required this.child,
    this.title,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 20),
    this.scrollable = true,
  });

  final Widget child;
  final String? title;
  final EdgeInsets padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 44,
            height: 5,
            margin: const EdgeInsets.only(top: 10, bottom: 12),
            decoration: BoxDecoration(
              color: vh.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(title!, style: VhTypography.title(vh.textPrimary)),
          ),
        Flexible(child: child),
      ],
    );
    return SafeArea(
      top: false,
      child: scrollable
          ? SingleChildScrollView(padding: padding, child: content)
          : Padding(padding: padding, child: content),
    );
  }
}

Future<T?> showVhSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: context.vh.bgBase,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(VhRadii.sheet)),
    ),
    builder: builder,
  );
}

class VhPillTabs extends StatelessWidget {
  const VhPillTabs({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onChanged,
    this.scrollable = true,
  });

  final List<String> tabs;
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
      children: [
        for (var i = 0; i < tabs.length; i++)
          Padding(
            padding: EdgeInsets.only(right: i == tabs.length - 1 ? 0 : 8),
            child: VhChip(
              label: tabs[i],
              selected: i == currentIndex,
              onTap: () => onChanged(i),
            ),
          ),
      ],
    );
    if (!scrollable) {
      return Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == tabs.length - 1 ? 0 : 8),
                child: VhChip(
                  label: tabs[i],
                  selected: i == currentIndex,
                  onTap: () => onChanged(i),
                ),
              ),
            ),
        ],
      );
    }
    return SizedBox(
      height: 36,
      child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: row),
    );
  }
}