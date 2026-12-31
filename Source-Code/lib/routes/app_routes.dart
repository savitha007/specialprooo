import 'package:material_ui/material_ui.dart';

/// Metadata for each top-level navigation destination.
class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.routeName,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String routeName;
}

abstract final class AppRoutes {
  static const home = '/';
  static const routines = '/routines';
  static const appointments = '/appointments';
  static const resources = '/resources';
  static const profile = '/profile';

  static const List<AppDestination> destinations = [
    AppDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      routeName: home,
    ),
    AppDestination(
      label: 'Routines',
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist,
      routeName: routines,
    ),
    AppDestination(
      label: 'Schedule',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      routeName: appointments,
    ),
    AppDestination(
      label: 'Resources',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      routeName: resources,
    ),
    AppDestination(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      routeName: profile,
    ),
  ];
}
