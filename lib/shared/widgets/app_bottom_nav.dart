import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Bottom navigation for the community frames.
///
/// Five slots: Home, Discover, a blue centre plus button, Contests and More.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.activeIndex,
    this.onHome,
    this.onDiscover,
    this.onCreate,
    this.onContests,
    this.onMore,
  });

  /// 0 Home, 1 Discover, 2 create, 3 Contests, 4 More.
  final int activeIndex;
  final VoidCallback? onHome;
  final VoidCallback? onDiscover;
  final VoidCallback? onCreate;
  final VoidCallback? onContests;
  final VoidCallback? onMore;

  Widget _item({
    required int index,
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    final selected = activeIndex == index;
    final color = selected ? AppColors.blue : AppColors.hint;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 23, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 20,
                height: 2.5,
                decoration: BoxDecoration(
                  color: selected ? AppColors.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              _item(
                index: 0,
                icon: Icons.home_rounded,
                label: 'Home',
                onTap: onHome,
              ),
              _item(
                index: 1,
                icon: Icons.search_rounded,
                label: 'Discover',
                onTap: onDiscover,
              ),
              Expanded(
                child: Center(
                  child: Semantics(
                    button: true,
                    label: 'Create',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onCreate,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.blue,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.primaryShadow,
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _item(
                index: 3,
                icon: Icons.emoji_events_rounded,
                label: 'Contests',
                onTap: onContests,
              ),
              _item(
                index: 4,
                icon: Icons.menu_rounded,
                label: 'More',
                onTap: onMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
