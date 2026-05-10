import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/router/app_router.dart';

/// ---------------------------------------------------------------------------
/// Navigation Item Model
/// ---------------------------------------------------------------------------
class NavigationItem {
  final IconData icon;
  final String label;
  final String path;

  const NavigationItem({
    required this.icon,
    required this.label,
    required this.path,
  });
}

/// ---------------------------------------------------------------------------
/// Main Shell
/// ---------------------------------------------------------------------------
class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({
    super.key,
    required this.child,
  });

  /// -------------------------------------------------------------------------
  /// Navigation Destinations
  /// -------------------------------------------------------------------------
  static const List<NavigationItem> _destinations = [
    NavigationItem(
      icon: Icons.dashboard_outlined,
      label: 'Dashboard',
      path: AppRoutes.dashboard,
    ),
    NavigationItem(
      icon: Icons.people_outline,
      label: 'Étudiants',
      path: AppRoutes.students,
    ),
    NavigationItem(
      icon: Icons.person_outline,
      label: 'Enseignants',
      path: AppRoutes.teachers,
    ),
    NavigationItem(
      icon: Icons.payments_outlined,
      label: 'Paiements',
      path: AppRoutes.payments,
    ),
    NavigationItem(
      icon: Icons.book_outlined,
      label: 'Cours',
      path: AppRoutes.courses,
    ),
  ];

  /// -------------------------------------------------------------------------
  /// Current Selected Index
  /// -------------------------------------------------------------------------
  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    final index = _destinations.indexWhere(
      (item) => location.startsWith(item.path),
    );

    return index < 0 ? 0 : index;
  }

  /// -------------------------------------------------------------------------
  /// Logout
  /// -------------------------------------------------------------------------
  Future<void> _logout(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await ref.read(authProvider.notifier).logout();

    if (context.mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _selectedIndex(context);

    final isWideScreen =
        MediaQuery.sizeOf(context).width > 600;

    /// -----------------------------------------------------------------------
    /// Web / Tablet Layout
    /// -----------------------------------------------------------------------
    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              labelType: NavigationRailLabelType.all,

              /// Logo
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Icon(
                  Icons.school_rounded,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              /// Logout Button
              trailing: IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => _logout(context, ref),
              ),

              /// Destinations
              destinations: _destinations.map((item) {
                return NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                );
              }).toList(),

              onDestinationSelected: (index) {
                context.go(_destinations[index].path);
              },
            ),

            const VerticalDivider(
              thickness: 0.5,
              width: 1,
            ),

            Expanded(child: child),
          ],
        ),
      );
    }

    /// -----------------------------------------------------------------------
    /// Mobile Layout
    /// -----------------------------------------------------------------------
    return Scaffold(
      body: child,

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          context.go(_destinations[index].path);
        },

        destinations: _destinations.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}