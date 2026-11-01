import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Root scaffold hosting the 5 bottom-navigation branches.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <({IconData icon, String label})>[
    (icon: LucideIcons.house, label: AppStrings.navHome),
    (icon: LucideIcons.squareCheckBig, label: AppStrings.navTasks),
    (icon: LucideIcons.users, label: AppStrings.navTeams),
    (icon: LucideIcons.megaphone, label: AppStrings.navAnnouncements),
    (icon: LucideIcons.user, label: AppStrings.navProfile),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active tab pops it back to its root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onTap,
          destinations: [
            for (final d in _destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label, tooltip: d.label),
          ],
        ),
      ),
    );
  }
}

