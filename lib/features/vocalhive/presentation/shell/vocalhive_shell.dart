// Vocalhive shell: bottom navigation with five slots and the Create sheet.
// Figma: 05 · Community Home (2:243) Bottom Navigation 2:446, Nav · Create 2:465.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/vh_navigation.dart';
import 'create_sheet.dart';

class VocalhiveShell extends StatelessWidget {
  const VocalhiveShell({
    super.key,
    required this.navigationShell,
    this.isMixhive = false,
  });

  final StatefulNavigationShell navigationShell;
  final bool isMixhive;

  void _goBranch(int index) {
    if (index == 2) {
      // Tab slot 3 = Contests branch (index 2).
      navigationShell.goBranch(2, initialLocation: navigationShell.currentIndex == 2);
      return;
    }
    navigationShell.goBranch(index);
  }

  int get _navIndex {
    // Branch index 0 Home, 1 Discover, 2 Contests, 3 More.
    // VhBottomNav: 0 Home, 1 Discover, 2 Contests, 3 More.
    return navigationShell.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: VhBottomNav(
        currentIndex: _navIndex,
        onTap: _goBranch,
        onCreate: () => showCreateSheet(context, mixhive: isMixhive),
      ),
    );
  }
}
