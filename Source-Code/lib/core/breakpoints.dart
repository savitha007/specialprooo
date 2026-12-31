import 'package:material_ui/material_ui.dart';

/// Responsive layout breakpoints for mobile, tablet, and web/desktop.
abstract final class Breakpoints {
  static const double mobileMax = 599;
  static const double tabletMax = 1023;
  static const double maxContentWidth = 1120;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= mobileMax;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width > mobileMax && width <= tabletMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width > tabletMax;

  /// Recommended grid column count based on available width.
  static int gridColumns(double width) {
    if (width >= 960) return 4;
    if (width >= 600) return 2;
    return 1;
  }
}
