/// Consistent spacing scale used across the app. Keep all paddings/gaps
/// referencing these constants rather than hardcoding numbers, so density
/// can be tuned in one place.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // Deliberately modest corner radii — official/government tone, not the
  // heavily-rounded "friendly SaaS" look.
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;

  static const double screenPadding = md;
  static const double cardPadding = md;
  static const double sectionGap = lg;
}