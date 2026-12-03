import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const destinations =
      <({String label, IconData icon, IconData selected, String route})>[
        (
          label: 'nav_home',
          icon: Icons.home_outlined,
          selected: Icons.home,
          route: '/dashboard',
        ),
        (
          label: 'nav_history',
          icon: Icons.history_outlined,
          selected: Icons.history,
          route: '/fast/history',
        ),
        (
          label: 'nav_tracking',
          icon: Icons.insights_outlined,
          selected: Icons.insights,
          route: '/tracking',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        if (index == currentIndex) return;
        context.go(destinations[index].route);
      },
      destinations: [
        for (final item in destinations)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selected),
            label: item.label.tr(),
          ),
      ],
    );
  }
}
