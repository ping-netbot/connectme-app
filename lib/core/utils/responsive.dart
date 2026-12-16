import 'package:material_ui/material_ui.dart';

/// The app's responsive rules, in one place.
///
/// Phones use the full width; anything wider than [wideBreakpoint] keeps the
/// content in a readable column instead of stretching a form across a tablet.
/// The maths lives in pure functions so it can be unit tested without a device.
class Responsive {
  const Responsive._();

  /// Above this width the layout counts as wide.
  static const double wideBreakpoint = 720;

  /// The widest a single column of content is allowed to get.
  static const double maxContentWidth = 640;

  static double contentWidthFor(double screenWidth) {
    return screenWidth > maxContentWidth ? maxContentWidth : screenWidth;
  }

  static bool isWideFor(double screenWidth) => screenWidth >= wideBreakpoint;

  /// Horizontal padding: tighter on a phone, roomier on a wide screen.
  static double horizontalPaddingFor(double screenWidth) {
    return isWideFor(screenWidth) ? 32 : 22;
  }

  static double contentWidth(BuildContext context) =>
      contentWidthFor(MediaQuery.sizeOf(context).width);

  static bool isWide(BuildContext context) =>
      isWideFor(MediaQuery.sizeOf(context).width);

  static double horizontalPadding(BuildContext context) =>
      horizontalPaddingFor(MediaQuery.sizeOf(context).width);
}
