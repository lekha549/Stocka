import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Window size classification matching Material 3 responsive guidelines.
enum ScreenSizeClass { compact, medium, expanded }

/// Utility helpers for adapting spacing, grids, and navigation across widths.
class ResponsiveLayout {
  const ResponsiveLayout._();

  static ScreenSizeClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.expandedBreakpoint) {
      return ScreenSizeClass.expanded;
    }
    if (width >= AppConstants.compactBreakpoint) {
      return ScreenSizeClass.medium;
    }
    return ScreenSizeClass.compact;
  }

  static bool isCompact(BuildContext context) =>
      of(context) == ScreenSizeClass.compact;

  static double horizontalPadding(BuildContext context) {
    return switch (of(context)) {
      ScreenSizeClass.compact => AppConstants.spaceLg,
      ScreenSizeClass.medium => AppConstants.spaceXl,
      ScreenSizeClass.expanded => AppConstants.space2xl,
    };
  }

  static int kpiColumns(double width) {
    if (width >= 900) return 4;
    return 2;
  }
}

/// Centers content horizontally with a comfortable reading width on tablets/web.
class ResponsiveContentFrame extends StatelessWidget {
  const ResponsiveContentFrame({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
