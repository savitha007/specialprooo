import 'package:material_ui/material_ui.dart';

import '../core/breakpoints.dart';

/// Constrains page content width and applies responsive padding across
/// mobile, tablet, and web viewports.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Breakpoints.isMobile(context) ? 16.0 : 28.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
          child: child,
        ),
      ),
    );
  }
}
