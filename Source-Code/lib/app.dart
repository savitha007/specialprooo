import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/app_state.dart';
import 'screens/appointments_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/routines_screen.dart';
import 'screens/splash_screen.dart';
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
  void initState() {
    super.initState();
    _state.startAuthListener();
  }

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
        final isDark =
            _state.themeMode == ThemeMode.dark ||
            (_state.themeMode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);

        Widget home;
        switch (_state.flowStep) {
          case AppFlowStep.splash:
            home = SplashScreen(onContinue: _state.goToOnboarding);
          case AppFlowStep.onboarding:
            home = OnboardingScreen(onFinished: _state.completeOnboarding);
          case AppFlowStep.auth:
            home = AuthScreen(onAuthenticated: _state.setAuthenticatedUser);
          case AppFlowStep.home:
            // Protect authenticated routes: redirect to Auth if not signed in.
            if (!_state.isAuthenticated) {
              home = AuthScreen(onAuthenticated: _state.setAuthenticatedUser);
              break;
            }
            final pages = <Widget>[
              HomeScreen(state: _state),
              RoutinesScreen(state: _state),
              AppointmentsScreen(state: _state),
              const ExploreScreen(),
              ProfileScreen(state: _state),
            ];
            home = ResponsiveShell(
              selectedIndex: _state.selectedIndex,
              onDestinationSelected: _state.selectTab,
              isDarkMode: isDark,
              onToggleTheme: _state.toggleThemeMode,
              body: IndexedStack(index: _state.selectedIndex, children: pages),
            );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          home: home,
        );
      },
    );
  }
}
