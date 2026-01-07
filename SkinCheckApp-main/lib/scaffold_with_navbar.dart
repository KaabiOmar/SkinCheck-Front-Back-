import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;
  const ScaffoldWithNavBar({super.key, required this.child});

  static const tabs = [
    _TabItem(label: 'Scanner', icon: Icons.camera_alt, location: '/capture'),
    _TabItem(label: 'Communauté', icon: Icons.forum, location: '/community'),
    _TabItem(label: 'Réglages', icon: Icons.settings, location: '/settings'),
  ];

  int _locationToIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    final idx = tabs.indexWhere((t) => loc.startsWith(t.location));
    return idx == -1 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _locationToIndex(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                height: 64,
                backgroundColor: Colors.transparent, // géré par le Container
                indicatorColor:
                theme.colorScheme.primary.withOpacity(0.10),
                labelTextStyle: MaterialStateProperty.resolveWith(
                      (states) => TextStyle(
                    fontSize: 11,
                    fontWeight: states.contains(MaterialState.selected)
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                iconTheme: MaterialStateProperty.resolveWith(
                      (states) => IconThemeData(
                    size: 22,
                    color: states.contains(MaterialState.selected)
                        ? theme.colorScheme.primary
                        : Colors.grey.shade500,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: currentIndex,
                labelBehavior:
                NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected: (index) {
                  if (index == currentIndex) return;
                  context.go(tabs[index].location);
                },
                destinations: [
                  for (final t in tabs)
                    NavigationDestination(
                      icon: Icon(t.icon),
                      label: t.label,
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

class _TabItem {
  final String label;
  final IconData icon;
  final String location;
  const _TabItem({
    required this.label,
    required this.icon,
    required this.location,
  });
}
