import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/app_state.dart';
import 'screens/appointments_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/routines_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

class SpecialProApp extends StatefulWidget {
  const SpecialProApp({super.key});

  @override
  State<SpecialProApp> createState() => _SpecialProAppState();
}

class _SpecialProAppState extends State<SpecialProApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final isDark = _state.themeMode == ThemeMode.dark ||
            (_state.themeMode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);

        final pages = <Widget>[
          HomeScreen(state: _state),
          RoutinesScreen(state: _state),
          AppointmentsScreen(state: _state),
          ResourcesScreen(state: _state),
          ProfileScreen(state: _state),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          home: ResponsiveShell(
            selectedIndex: _state.selectedIndex,
            onDestinationSelected: _state.selectTab,
            isDarkMode: isDark,
            onToggleTheme: _state.toggleThemeMode,
            body: IndexedStack(
              index: _state.selectedIndex,
              children: pages,
            ),
          ),
        );
      },
    );
  }
}
