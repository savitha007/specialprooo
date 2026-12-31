import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:special_pro/app.dart';
import 'package:special_pro/widgets/responsive_shell.dart';

void main() {
  testWidgets('SpecialPro starts with SplashScreen and tagline',
      (tester) async {
    await tester.pumpWidget(const SpecialProApp());
    await tester.pumpAndSettle();

    expect(find.text('SpecialPro'), findsOneWidget);
    expect(
      find.text('Every child deserves the right support'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('ResponsiveShell uses NavigationBar on mobile', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ResponsiveShell(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          isDarkMode: false,
          onToggleTheme: () {},
          body: const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('ResponsiveShell uses NavigationRail on tablet/web width',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ResponsiveShell(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          isDarkMode: false,
          onToggleTheme: () {},
          body: const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
