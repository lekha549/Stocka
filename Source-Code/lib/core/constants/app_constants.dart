/// App-wide configuration constants for Stocka.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Stocka';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.stocka.stocka';

  // Local persistence keys (SharedPreferences)
  static const String productsStorageKey = 'stocka_products_v1';
  static const String movementsStorageKey = 'stocka_movements_v1';
  static const String stockAlertsStorageKey = 'stocka_stock_alerts_v1';
  static const String lowStockAlertsEnabledKey =
      'stocka_low_stock_alerts_enabled_v1';
  static const String expiryAlertsStorageKey = 'stocka_expiry_alerts_v1';
  static const String expiryAlertsEnabledKey =
      'stocka_expiry_alerts_enabled_v1';
  static const String expiryWarningDaysKey = 'stocka_expiry_warning_days_v1';
  static const String stockaNotificationsStorageKey =
      'stocka_notifications_v1';
  static const String stockaUpdateNotificationsEnabledKey =
      'stocka_notifications_updates_enabled_v1';
  static const String expiryRemindersEnabledKey =
      'stocka_expiry_reminders_enabled_v1';
  static const String expiryReminderLeadDaysKey =
      'stocka_expiry_reminder_lead_days_v1';
  static const String seenReminderKeysStorageKey =
      'stocka_seen_reminder_keys_v1';
  static const String themeModeStorageKey = 'stocka_theme_mode_v1';
  static const String seededStorageKey = 'stocka_seeded_v1';
  static const String rememberedEmailKey = 'stocka_remembered_email_v1';
  static const String rememberMeKey = 'stocka_remember_me_v1';
  static const String activeUserEmailKey = 'stocka_active_user_email_v1';
  static const String activeUserPhoneKey = 'stocka_active_user_phone_v1';
  static const String activeUserNameKey = 'stocka_active_user_name_v1';

  // Bundled offline-first visual assets
  static const String splashBgAsset = 'assets/images/splash_bg.jpg';
  static const String dashboardHeroAsset = 'assets/images/dashboard_hero.jpg';
  static const String inventoryBannerAsset = 'assets/images/inventory_banner.jpg';
  static const String activityBannerAsset = 'assets/images/activity_banner.jpg';
  static const String settingsBrandAsset = 'assets/images/settings_brand.jpg';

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

  // Radius tokens (generous modern rounded geometry)
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 26;

  // Default inventory categories (image-based)
  static const List<String> categories = [
    'Food',
    'Water',
    'Medicine',
    'First Aid',
    'Clothing',
    'Equipment',
    'Others',
  ];

  // Default lead-time window (in days) for soon-to-expire warnings
  static const int expiryWarningDays = 30;
  static const List<int> expiryWarningDayOptions = [7, 14, 30];

  // Lead-time window (in days) for expiry reminder notifications
  static const int expiryReminderLeadDays = 14;
  static const List<int> expiryReminderLeadDayOptions = [3, 7, 14, 30];
  static const int maxStoredNotifications = 200;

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
