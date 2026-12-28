/// App-wide configuration constants for Stocka.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Stocka';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.stocka.stocka';

  // Local persistence keys (SharedPreferences)
  static const String productsStorageKey = 'stocka_products_v1';
  static const String movementsStorageKey = 'stocka_movements_v1';
  static const String themeModeStorageKey = 'stocka_theme_mode_v1';
  static const String seededStorageKey = 'stocka_seeded_v1';

  // Responsive layout breakpoints (Material 3 window size classes)
  static const double compactBreakpoint = 600;
  static const double mediumBreakpoint = 840;
  static const double expandedBreakpoint = 1100;
  static const double maxContentWidth = 1200;

  // Spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  // Radius tokens
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  // Default inventory categories
  static const List<String> categories = [
    'Electronics',
    'Accessories',
    'Packaging',
    'Stationery',
    'Hardware',
    'Apparel',
    'Other',
  ];

  // Common unit labels
  static const List<String> units = [
    'pcs',
    'box',
    'pack',
    'kg',
    'm',
    'set',
  ];
}
