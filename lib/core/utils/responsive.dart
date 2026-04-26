import 'package:flutter/widgets.dart';

/// Tiny breakpoints helper used to adjust paddings/sizes across phone, tablet,
/// and desktop without pulling in a third-party responsive package.
class Responsive {
  Responsive._();

  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;

  static bool isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tabletBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= tabletBreakpoint && w < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  /// Horizontal page padding that grows on wider screens.
  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) return 48;
    if (w >= tabletBreakpoint) return 24;
    return 16;
  }

  /// Caps content width on tablet/desktop so the watchlist remains readable.
  static double maxContentWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) return 720;
    if (w >= tabletBreakpoint) return 600;
    return w;
  }
}
