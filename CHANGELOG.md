# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [708debf] - 2026-12-29 10:49:37 IST

- **Progression**: `6fb9ea6` --> `1b6d395` --> `708debf`
- **Old Commit Hash**: `6fb9ea6` (changelog commit: `1b6d395`)
- **New Commit Hash**: `708debf`
- **Timestamp (IST)**: 2026-12-29 10:49:37 IST
- **Commit Message**: `ci(android): add release APK build and publishing workflow`

### Progression Summary
Attempted local `flutter build apk --release` (analyze passed), which was blocked by enforced Windows Smart App Control / Code Integrity policy ({0283ac0f-fff1-49ae-ada1-8a933130cad6}) rejecting unsigned Flutter engine binaries (`gen_snapshot.exe`, `font-subset.exe`); left host security policy unchanged.
Added `.github/workflows/build-release-apk.yml` (JDK 21 + Flutter 3.50.3 stable, analyze, release APK build, artifact upload, GitHub Release publishing) and pushed to main.
Triggered GitHub Actions run 52454360849, which completed with conclusion success and published `Stocka-release.apk` (57,800,082 bytes, package `com.stocka.stocka`, version 1.0.0+1, minSdk 24 / targetSdk 36, APK Signature Scheme v2 verified) to release `release-apk`.
Downloaded the APK locally to `Releases/Stocka-release.apk` and `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (also mirrored as `Stocka-release.apk`); note release is signed with Flutter's default debug certificate since no release keystore (`key.properties`) is configured.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__10-01-44.log (2020 bytes) is the newest log file, updated through 2026-12-29 10:43:12 IST.
The newest log tail shows screenshot File Explorer/VS Code activity and an unsubmitted draft in the opencode window at 10:34:46 (`Build_app_run_the_complete_stocka_flutter_appplication...`); it does not show PROMPT 25.
The committed work matches the user-submitted PROMPT 25 request (build final Android release APK, provide its file location, push and commit). Workflow configuration and verification steps were authored by the AI assistant; manual typing consisted of prompt/draft text.

---

## [6fb9ea6] - 2026-12-29 10:22:50 IST

- **Progression**: `73a8b86` --> `a6f3e82` --> `6fb9ea6`
- **Old Commit Hash**: `73a8b86` (changelog commit: `a6f3e82`)
- **New Commit Hash**: `6fb9ea6`
- **Timestamp (IST)**: 2026-12-29 10:22:50 IST
- **Commit Message**: `fix(ui): correct corrupted text and SKU/price input handling`

### Progression Summary
Scanned the Flutter project for errors (flutter analyze reported 0 issues; full test suite passed) and fixed corrupted/misencoded UI strings in Profile version footer and Notifications expiry-reminder message.
Fixed Add/Edit Product price parsing to accept comma decimals while preserving non-negative validation, and corrected the SKU field formatter to keep valid alphanumeric/SKU characters (preventing SKU corruption on save).
Updated the widget test expectation to match the corrected notifications message; re-ran flutter analyze (0 issues) and flutter test (49/49 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__10-01-44.log (1234 bytes) is the newest log file, updated through 2026-12-29 10:16:31 IST.
The newest log tail shows File Explorer/VS Code screenshot/icon copy-paste activity and contains no readable PROMPT_24 text; the committed work matches the user-submitted PROMPT 24 request (find and fix project errors without removing existing features).
All Dart/code fixes and test updates were authored by the AI assistant; manual actions recorded in the newest log were file/screenshot handling outside the Dart source.

---

## [73a8b86] - 2026-12-29 09:45:01 IST

- **Progression**: `9e7bb7d` --> `792c2da` --> `73a8b86`
- **Old Commit Hash**: `9e7bb7d` (changelog commit: `792c2da`)
- **New Commit Hash**: `73a8b86`
- **Timestamp (IST)**: `2026-12-29 09:45:01 IST`
- **Commit Message**: `fix(validation): add input validation and prevent invalid or negative values`

### Progression Summary
Strengthened shared `Validators` with length/range bounds, SKU format checks, person-name validation, and max limits for numeric fields to block malformed or out-of-range values.
Hardened the Add/Edit Product form with input formatters and validators (name/SKU/location/supplier/notes lengths, digits-only quantity/reorder, decimal-safe non-negative price) plus a pre-save guard against invalid negative values.
Hardened Stock In/Out adjustment input (digits-only amount, max length, reason length limit, and explicit over-removal guard) and added repository-side defensive checks rejecting negative quantity/reorder/price or missing name/SKU.
Verified `flutter analyze` (0 issues) and full `flutter test` (49/49 passed); also tightened Sign Up name/phone field constraints.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__09-00-01.log (352 bytes) is the newest log file, updated through 2026-12-29 09:39:34 IST.
The log tail contains a Prompt 21 fragment (`_data_storage.then_commit`), Prompt 22 as `[CAPSLOCK]PROMPT_22-V[CAPSLOCK]alidation[RSHIFT];add_input_validation_and_pe[BACKSPACE]revent_invalid_or_negative_values.then_commit`, and an unsubmitted Prompt 23 draft; Prompt 20 text is not present in this newest log tail.
The committed Prompt 22 work matches the submitted prompt (input validation and prevention of invalid/negative values). All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [9e7bb7d] - 2026-12-28 21:13:17 IST

- **Progression**: `81bba1b` --> `8b4ce16` --> `9e7bb7d`
- **Old Commit Hash**: `81bba1b` (changelog commit: `8b4ce16`)
- **New Commit Hash**: `9e7bb7d`
- **Timestamp (IST)**: `2026-12-28 21:13:17 IST`
- **Commit Message**: `feat(safety): add illustrated safety guides for floods, fire, earthquake and first aid`

### Progression Summary
Added a pure-Dart `SafetyGuide` domain model and curated offline catalog for Floods, Fire, Earthquake and First Aid, each with a hero scene, summary, warning banner, emergency helpline, 6 illustrated step-by-step actions, Do/Avoid lists and an emergency kit checklist.
Built 28 custom `CustomPainter` vector safety illustrations (hero + unique scene per step) rendered offline at any size, plus reusable `SafetyGuideCard` tiles and a `SafetyGuideDetailPage` with illustrated hero, warning/helpline callouts, step cards, Do's and Don'ts cards and an interactive kit checklist with progress.
Enhanced `SafetyGuidePage` with an "Illustrated Safety Guides" 2x2 responsive grid that opens topic detail pages while preserving the existing Daily Safety Checklist and Safe Handling sections; verified `flutter analyze` (0 issues) and `flutter test` (49/49 passed).
Added `test/safety_guide_test.dart` covering catalog content, topic card rendering, detail-page steps/illustrations/Do-Avoid/kit interactions, shell/Profile navigation, and wide-layout rendering.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__21-07-01.log (2 bytes) is the newest log file, updated through 2026-12-28 21:07:01 IST.
Prompt 18 is recorded in setup/keylogger/Windows/logs/2026-12-28__19-00-54.log (731 bytes) on line 3 as "[CAPSLOCK]PROMPT_18-S[CAPSLOCK]afty_guide[RSHIFT];add_illustrated_saft[BACKSPACE][BACKSPACE][BACKSPACE]afety_guides_for_floods,fire,earthquake_and_first_aid.then_commit" (submitted prompt matched the committed illustrated safety guides feature; trailing backslash/backspace noise followed in the raw log).
The newest 2-byte log contains no readable prompt text; later submitted prompts (19/20/21) were typed after the logged window captured here.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [81bba1b] - 2026-12-28 19:49:08 IST

- **Progression**: `4059502` --> `d41d725` --> `81bba1b`
- **Old Commit Hash**: `4059502` (changelog commit: `d41d725`)
- **New Commit Hash**: `81bba1b`
- **Timestamp (IST)**: `2026-12-28 19:49:08 IST`
- **Commit Message**: `feat(notifications): add Stocka update notifications and expiry reminders`

### Progression Summary
Added StockaNotification domain entity (Stocka Update and Expiry Reminder categories, nine notification types, JSON persistence, read state and dedupe keys) and persistent Notification Center state on InventoryController with a 200-item history cap and deduplication.
Implemented Stocka update notifications for product add/update/delete (with change summaries), Stock In/Stock Out balances and reasons, and low-stock crossings (toggleable via Stocka Updates switch), plus passive expiry reminders for items entering the reminder lead window (3/7/14/30 days, default 14), expiring today or expired, with persistent seen-stage keys so reminders never respawn after dismiss or clear.
Built NotificationsPage (hero summary, Stocka Updates and Expiry Reminders switches, lead-time chips, Check reminders now, All/Updates/Reminders segmented filter, Unread only chip, Mark all read, Clear read/Clear all, unread badges and tap-to-Review Expiry or View Item navigation) and wired Open notifications bell buttons on Dashboard, Alerts, Inventory and Stock Management AppBars plus links on Alerts banner, Profile Workspace and Settings.
Verified flutter analyze (0 issues) and flutter test (44/44 passed), adding 4 domain tests and 3 widget tests and making the Stock Summary badge row overflow-safe on narrow screens.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__19-00-54.log (731 bytes) is the newest log file, updated through 19:46:53 IST.
Prompt 17 is recorded on its line 2 as "[CAPSLOCK]PROMPT_17-N[CAPSLOCK]otification[RSHIFT];create_notifications_for_stocka_updates_and_expiry_reminders.0.then_commit" (literal ".0" typo before then commit).
The submitted Prompt 17 ("PROMPT 17-Notification:create notifications for stocka updates and expiry reminders.0.then commit") matches the committed Stocka update notification and expiry reminder Notification Center; later lines in the same log record subsequent prompt typing/drafts.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [4059502] - 2026-12-28 19:25:12 IST

- **Progression**: `efbe117` --> `7e1f49e` --> `4059502`
- **Old Commit Hash**: `efbe117` (changelog commit: `7e1f49e`)
- **New Commit Hash**: `4059502`
- **Timestamp (IST)**: `2026-12-28 19:25:12 IST`
- **Commit Message**: `feat(inventory): add expiry alerts for expired and soon-to-expire items`

### Progression Summary
Added ExpiryAlert entity (expired / expiringSoon types with persistence) and automatic expiry sync on InventoryController that detects items expired or within the configurable warning window (7/14/30 days, default 30), raises popup notices on save crossings and escalation to expired, auto-resolves alerts when dates are extended or outside the window, and supports read, dismiss, delete pruning and demo reset without re-creating dismissed alerts.
Added expiry warning SnackBars with View Alerts navigation (global shell banner and Add/Edit Product save) and inline expiry warnings on the Add/Edit expiry field plus expiry status banners and rows on ProductDetailPage.
Enhanced Dashboard with an Expiry Alerts banner and Expiring Soon shortcuts (and expiring-soon count on the Expired Items KPI), added Expiring Soon filters to Inventory page and filter sheet, and extended AlertsPage with an Expiry Alerts section (On/Off segmented control, 7/14/30-day window chips, All/Expired/Expiring Soon/History filters, Mark expiry read, Edit Expiry, Mark read and Dismiss) plus a static Expiring Soon section.
Verified flutter analyze (0 issues) and flutter test (37/37 passed), adding 4 domain tests and 3 widget tests and updating existing Dashboard/Alerts tests for the expanded layout.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__19-00-54.log (127 bytes) is the newest log file, updated through 19:02:24 IST; it records only an unsubmitted draft of Prompt 17 (notifications for Stocka updates and expiry reminders).
Prompt 16 itself was recorded in setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (1118 bytes) on line 7 as "PROMPT_16-Expiry_alert;show_alerts_for_expiry[BACKSPACE]ed_ad[BACKSPACE]nd_soon-to-expire_items.then_commit" with inline backspace corrections.
The submitted Prompt 16 ("PROMPT 16-Expiry alert:show alerts for expired and soon-to-expire items.then commit") matches the committed expired and soon-to-expire alert engine, banners, filters and Alerts controls.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [efbe117] - 2026-12-28 18:59:51 IST

- **Progression**: `d4f7133` --> `62b3b02` --> `efbe117`
- **Old Commit Hash**: `d4f7133` (changelog commit: `62b3b02`)
- **New Commit Hash**: `efbe117`
- **Timestamp (IST)**: `2026-12-28 18:59:51 IST`
- **Commit Message**: `feat(inventory): add automatic low stock alerts`

### Progression Summary
Added StockAlert entity and persistent automatic low-stock alert engine on InventoryController that tracks reorder-level crossings (creating/escalating alerts on drop to low or out of stock), deduplicates repeat alerts while low, auto-resolves on restock, re-arms on subsequent drops, and prunes on item delete/reset.
Added low-stock warning SnackBar with View Alerts action (plus inline reorder-level warning in StockAdjustmentSheet) wired into Stock Out adjustments, Add/Edit Product saves, HomeShell background detection and a Dashboard notification badge button (Open alerts).
Rebuilt AlertsPage with an Automatic Low Stock Alerts toggle switch, Active / All Alerts segmented history, Mark all read, and per-alert Restock, Mark read and Dismiss actions alongside the existing expired/low/out-of-stock sections.
Verified flutter analyze (0 issues) and flutter test (30/30 passed), adding 2 domain tests and 2 widget tests covering threshold crossings, escalation, persistence, recovery, toggle/read/dismiss controls and UI alert-to-restock flows.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (1118 bytes) is the newest log file, updated through 18:56:46 IST.
It records Prompt 15 typed in the VS Code opencode window as "PROMPT 15-Low stock alert;show automatic alerts when stock become low.then commit" (with inline backspace corrections), followed by an unsubmitted draft of Prompt 16 (expiry alerts).
The submitted Prompt 15 matches the committed automatic low stock alert engine, warning banner and Alerts page controls.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [d4f7133] - 2026-12-28 18:41:49 IST

- **Progression**: `091278b` --> `3da8a80` --> `d4f7133`
- **Old Commit Hash**: `091278b` (changelog commit: `3da8a80`)
- **New Commit Hash**: `d4f7133`
- **Timestamp (IST)**: `2026-12-28 18:41:49 IST`
- **Commit Message**: `feat(inventory): add stock in, stock out and transaction history`

### Progression Summary
Added StockManagementPage with a two-tab workspace: Stock In / Out (stock-in/stock-out/net summary stats, item picker actions, per-item quick adjust buttons and item search) and Transactions (counted tab, search, All/Stock In/Stock Out segmented filter, live counts, Reset/Clear filters and tap-through to ProductDetailPage).
Enhanced StockAdjustmentSheet with product image header, signed quick-amount presets, a live new-balance preview that warns on insufficient stock, reason suggestion chips and a showAndNotify helper that confirms via SnackBar; added StockItemPickerSheet (out-of-stock items disabled for Stock Out) with showQuickStockAdjustment.
Wired Stock Management into the Dashboard Stock Management card, Inventory AppBar button, ProductDetailPage SKU Activity View all (pre-filtered by SKU), HomeShell history navigation and Profile Transaction History link, replacing and removing the old MovementsPage; StockMovementTiles on Dashboard and Detail remain linked to item detail.
Verified flutter analyze (0 issues) and flutter test (26/26 passed), adding domain coverage for stock adjustments, movement stats, persistence and transaction filtering/search/reset plus widget tests for Stock In/Out flows, history filtering and Dashboard/Inventory entry points.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (967 bytes) is the newest log file, updated through 18:29:02 IST.
It records Prompt 14 typed in the VS Code opencode window as "PROMPT 14-Stock management: add stock in, stock out and transaction history. then commit" (with inline backspace corrections), followed by an unsubmitted draft of Prompt 15 (low stock alerts).
The submitted Prompt 14 matches the committed Stock In / Stock Out adjustments and transaction history features.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [091278b] - 2026-12-28 18:27:19 IST

- **Progression**: `07e98a9` --> `611b3cd` --> `091278b`
- **Old Commit Hash**: `07e98a9` (changelog commit: `611b3cd`)
- **New Commit Hash**: `091278b`
- **Timestamp (IST)**: `2026-12-28 18:27:19 IST`
- **Commit Message**: `feat(inventory): add delete option with confirmation popup`

### Progression Summary
Added DeleteProductDialog with a confirmation AlertDialog (product image, name, SKU, warning copy, Cancel and red Delete actions) plus a shared confirmAndDelete helper that deletes through InventoryController and shows a SnackBar result.
Added a Delete item quick action on ProductListTile and a Delete Item button plus AppBar delete action on ProductDetailPage, popping the detail route when deletion succeeds.
Refined ProductListTile trailing icon buttons to compact 32px tap targets with shrinkWrap and single-line price ellipsis to prevent horizontal overflow with three actions.
Verified flutter analyze (0 issues) and flutter test (22/22 passed), adding repository delete-persistence coverage and a widget test for Cancel/Delete from list and detail pages.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (776 bytes) is the newest log file, updated through 18:23:42 IST.
It records Prompt 13 typed in the VS Code opencode window as "PROMPT 13-Delete: add delete option with conformation popup. then commit" (with inline backspace corrections after "PROMPT"), followed by an unsubmitted draft of Prompt 14 (stock management).
The submitted Prompt 13 matches the committed delete confirmation dialog and delete entry points on list and detail screens.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [07e98a9] - 2026-12-28 18:19:09 IST

- **Progression**: `edee5ac` --> `13d7fed` --> `07e98a9`
- **Old Commit Hash**: `edee5ac` (changelog commit: `13d7fed`)
- **New Commit Hash**: `07e98a9`
- **Timestamp (IST)**: `2026-12-28 18:19:09 IST`
- **Commit Message**: `feat(inventory): allow editing item details and saving changes`

### Progression Summary
Expanded inventory editing entry points with an Edit item quick action on ProductListTile in the Inventory list and an Edit Item Details button on ProductDetailPage alongside its AppBar edit icon.
Added a sticky bottom save bar to AddEditProductPage with Cancel and Save Changes/Create Product actions, returning the saved Product via Navigator.pop and persisting edits with quantity-change movement logging.
Added duplicate-SKU protection in InventoryRepositoryImpl.saveProduct so editing cannot assign another item's SKU.
Verified flutter analyze (0 issues) and flutter test (20/20 passed), including repository edit/duplicate-SKU tests and a widget test covering list/detail edit, save and cancel flows.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (533 bytes) is the newest log file, updated through 18:12:40 IST.
It records Prompt 12 typed in the VS Code opencode window as "PROMPT 12-Update: allow user to edit inventory [items with] details and save changes. then commit" (with backspace edits replacing "items with" by "details"), followed by a draft of Prompt 13 (delete option with confirmation popup, not yet submitted).
The submitted Prompt 12 matches the committed edit actions, prefilled details form, Save Changes bar and duplicate-SKU guard.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [edee5ac] - 2026-12-28 18:09:11 IST

- **Progression**: `85dc006` --> `4b4d19a` --> `edee5ac`
- **Old Commit Hash**: `85dc006` (changelog commit: `4b4d19a`)
- **New Commit Hash**: `edee5ac`
- **Timestamp (IST)**: `2026-12-28 18:09:11 IST`
- **Commit Message**: `feat(inventory): add multi-field item search and category filter sheet`

### Progression Summary
Upgraded InventoryController search to multi-token matching across name, SKU, category (raw and normalized), supplier and location, with hasActiveFilters and activeFilterCount getters.
Extended AppSearchBar with a badged filter icon button and reactive clear-search icon, and added InventoryFilterSheet with category and stock-status FilterChips plus Reset/Cancel/Apply actions.
Added removable active-filter InputChips (search term, category, status/expired, Clear all) to InventoryPage, made InventoryPage listen directly to its controller, and added a Clear filters CTA to the filtered empty state (with optional actionIcon in EmptyStateView).
Verified flutter analyze (0 issues) and flutter test (18/18 passed), including a widget test covering search, category filter sheet, empty results and reset.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__18-03-35.log (167 bytes) is the newest log file, updated through 18:04:28 IST.
It records a new session typing "PROMPT 11-SEARCH: add item search and category filters. then commit" (with minor inline backspace corrections to the capitalization of "Search").
The typed Prompt 11 matches the committed item search improvements, category filter chips/sheet, active filter chips and explicit commit authorization.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [85dc006] - 2026-12-28 18:01:02 IST

- **Progression**: `1115674` --> `292bcdb` --> `85dc006`
- **Old Commit Hash**: `1115674` (changelog commit: `292bcdb`)
- **New Commit Hash**: `85dc006`
- **Timestamp (IST)**: `2026-12-28 18:01:02 IST`
- **Commit Message**: `feat(inventory): display product photos, names, quantities and stock status`

### Progression Summary
Enhanced the View Inventory screen to showcase item photos, names, quantities with units and stock status badges in both list and grid layouts.
Added InventoryProductCard (photo banner with overlaid StockStatusBadge, name, quantity/unit and price) and a List/Grid SegmentedButton toggle with item count summary on InventoryPage.
Enlarged ProductListTile thumbnails to 60px with location in the subtitle and quantity/unit column, and extended ProductImage to support custom width and height for wide card banners.
Verified flutter analyze (0 issues) and flutter test (17/17 passed), adding a widget test covering list and grid inventory display.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__17-10-11.log (1,053 bytes) is the newest log file, updated through 17:55:57 IST.
It records Prompt 10 typed as "View inventory: display inventory items with photos, names, quantities and stock status. then commit" (drafted right after Prompt 9, with the trailing commit instruction edited via backspaces).
The user submitted that exact Prompt 10 request, matching the committed inventory photo/name/quantity/status display and explicit commit authorization.
All Dart code and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [1115674] - 2026-12-28 17:54:05 IST

- **Progression**: `7b890a8` --> `cc53815` --> `1115674`
- **Old Commit Hash**: `7b890a8` (changelog commit: `cc53815`)
- **New Commit Hash**: `1115674`
- **Timestamp (IST)**: `2026-12-28 17:54:05 IST`
- **Commit Message**: `feat(categories): add image-based categories for food, water, medicine, first aid, clothing, equipment and others`

### Progression Summary
Added seven image-based categories (Food, Water, Medicine, First Aid, Clothing, Equipment and Others) with seven bundled category illustrations in assets/images/categories/ and a CategoryCatalog metadata/legacy-normalization helper.
Created CategoryImageCard and CategoryImageRail widgets, integrated a Browse Categories rail on Home and Browse by Category filtering on Inventory, and replaced the Add Item dropdown with a tappable image category grid.
Updated product thumbnails/icons to use category imagery and icons, refreshed demo seed items across the new categories while preserving KPI counts, and registered the category asset directory in pubspec.yaml.
Verified flutter analyze (0 issues) and flutter test (16/16 passed), including new domain and category-filter widget tests.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__17-10-11.log (1,051 bytes) is the newest log file, updated through 17:46:12 IST.
It records typing Prompt 9 requesting image-based categories for food, water, medicine, first aid, clothing, equipment and others, followed by a draft of Prompt 10 (view inventory with photos, names, quantities and stock status).
The typed Prompt 9 request matches the committed seven image-based categories, category image cards/rails and image-based category picker.
All Dart code, the GDI+ generated category image assets and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [7b890a8] - 2026-12-28 17:39:30 IST

- **Progression**: `ed8b648` --> `2513467` --> `7b890a8`
- **Old Commit Hash**: `ed8b648` (changelog commit: `2513467`)
- **New Commit Hash**: `7b890a8`
- **Timestamp (IST)**: `2026-12-28 17:39:30 IST`
- **Commit Message**: `feat(inventory): add item form with image upload, category, quantity, location and expiry`

### Progression Summary
Enhanced AddEditProductPage into an Add Item form with Product Image upload (gallery picker with preview, change and remove actions), Product Name, Category, Quantity, required Location and Expiry Date fields.
Added optional imagePath to Product and ProductModel with copyWith and JSON persistence, plus image_picker dependency for cross-platform gallery selection.
Created ProductImage widget with local file preview and category-icon fallback, and displayed uploaded photos in ProductListTile and ProductDetailPage alongside location and expiry details.
Fixed narrow-width dropdown overflow with isExpanded, and verified flutter analyze (0 issues) and flutter test (14/14 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__17-10-11.log (1,009 bytes) is the newest log file, updated through 17:36:42 IST; it records typing Prompt 9 and a draft of Prompt 10.
Prompt 8 is recorded in the earlier log setup/keylogger/Windows/logs/2026-12-28__15-00-00.log (1,263 bytes, updated 15:59:35 IST), requesting an add item form with name, category, quantity, location, expiry date and image upload followed by `then commit`.
The typed Prompt 8 request matches the committed form fields, gallery image upload, persisted imagePath and new domain/widget tests.
All Dart implementation and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [ed8b648] - 2026-12-28 15:54:25 IST

- **Progression**: `4995e94` --> `830956a` --> `ed8b648`
- **Old Commit Hash**: `4995e94` (changelog commit: `830956a`)
- **New Commit Hash**: `ed8b648`
- **Timestamp (IST)**: `2026-12-28 15:54:25 IST`
- **Commit Message**: `feat(navigation): add Home, Inventory, Alerts, Safety Guide and Profile tabs`

### Progression Summary
Replaced the four-tab navigation shell with five Home, Inventory, Alerts, Safety Guide and Profile destinations in both NavigationBar and NavigationRail, showing a live alert count badge on Alerts.
Added AlertsPage with expired, low-stock and out-of-stock count cards and section lists, quick ProductDetailPage and StockAdjustmentSheet actions, and routed Movement History from Dashboard and Profile instead of a tab.
Added SafetyGuidePage with an interactive daily checklist, safe-handling guidance and emergency response notes, plus ProfilePage with account details, sign out, workspace links and app version.
Updated AppStrings navigation labels and widget tests for the new destinations; verified flutter analyze (0 issues) and flutter test (12/12 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__15-00-00.log (1,181 bytes) is the newest log file, updated through 15:53:55 IST.
It records typing Prompt 7 requesting button navigation for Home, Inventory, Alerts, Safety Guide and Profile followed by `then push and commit`, plus a draft of the next prompt.
The typed Prompt 7 request matches the committed five-destination navigation bar/rail and new Alerts, Safety Guide and Profile screens.
All Dart implementation and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [4995e94] - 2026-12-28 15:46:47 IST

- **Progression**: `bf36bf9` --> `8cbf289` --> `4995e94`
- **Old Commit Hash**: `bf36bf9` (changelog commit: `8cbf289`)
- **New Commit Hash**: `4995e94`
- **Timestamp (IST)**: `2026-12-28 15:46:47 IST`
- **Commit Message**: `feat(dashboard): show total stock, available items, low stock, expired items and recent activities`

### Progression Summary
Redesigned DashboardPage KPI grid to show Total Stock, Available Items, Low Stock and Expired Items, alongside Category Breakdown, Attention Required (including expired SKUs) and Recent Activity.
Added optional expiryDate to Product/ProductModel with isExpired and isAvailable getters, extended GetInventorySummary with availableItems and expiredCount, and seeded demo products with past and future expiry dates.
Added an expiry date picker in AddEditProductPage, Expired badges across tiles, detail and attention cards, and an Expired filter chip wired from dashboard KPI taps through HomeShellPage and InventoryController.
Verified flutter analyze (0 issues) and flutter test (12/12 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__15-00-00.log (759 bytes) is the newest log file, updated through 15:46:14 IST.
It records typing Prompt 6 requesting a dashboard showing total stock, available items, low stock, expired items and recent activities, followed by a draft of the next prompt.
The typed Prompt 6 request matches the committed dashboard KPI cards, expiry-aware summary and new domain/widget tests.
All Dart implementation and tests were authored by the AI assistant; manual typing consisted of the prompt text.

---

## [bf36bf9] - 2026-12-28 15:04:13 IST

- **Progression**: `14af706` --> `a798910` --> `bf36bf9`
- **Old Commit Hash**: `14af706` (changelog commit: `a798910`)
- **New Commit Hash**: `bf36bf9`
- **Timestamp (IST)**: `2026-12-28 15:04:13 IST`
- **Commit Message**: `feat(auth): add sign-up screen with email, phone, password, confirm password and register button`

### Progression Summary
Redesigned SignUpPage with Royal Blue & White styling, splash background, staggered entrance animations, and full name, email, phone number, password and confirm password fields with show/hide toggles and a Register button.
Added Validators.phone (10-15 digits), persisted name and phone in AuthLocalRepository via new AppConstants keys, and extended AuthUser, AuthController.signUp and the Settings signed-in subtitle.
Removed the post-registration SnackBar that caused a duplicate Hero tag on route transition; verified flutter analyze (0 issues) and flutter test (10/10 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__15-00-00.log (212 bytes) is the newest log file and captures Prompt 5 requesting a simple sign-up screen with email, phone number, password, confirm password and a register button, then commit and push into the Stocka GitHub URL.
The typed request aligns with the committed SignUpPage fields, phone validator, registration session persistence and new widget test.
All Dart code and tests were written by the AI assistant; manual typing consisted of the prompt text and pasted repository URL.

---

## [14af706] - 2026-12-28 14:50:59 IST

- **Progression**: `9fae949` --> `c7f2459` --> `14af706`
- **Old Commit Hash**: `9fae949`
- **New Commit Hash**: `14af706`
- **Timestamp (IST)**: `2026-12-28 14:50:59 IST`
- **Commit Message**: `feat(auth): add animated splash screen, login & sign-up UI with validation and session persistence`

### Progression Summary
Added the custom vector `StockaLogoMark` (`CustomPainter` isometric inventory box emblem), bundled `assets/images/splash_bg.jpg`, and updated the tagline to `Smart Inventory, Safer Communities`.
Built the animated `SplashPage` with pulsing halo, staggered wordmark/tagline entrance, frosted loading progress bar, and a replay preview option inside Settings.
Implemented Clean Architecture auth (`AuthUser`, `AuthLocalRepository`, `AuthController`), `LoginPage` (email/password validation, show/hide password toggle, Remember Me persistence, Forgot Password sheet, Sign Up link), `SignUpPage`, and Sign Out in Settings.
Wired `SplashPage -> LoginPage -> HomeShellPage` in `StockaApp`, resolved compact-width `Wrap` overflow in `LoginPage`, and verified `flutter analyze` (0 issues) and `flutter test` (9/9 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__14-22-45.log (1,570 bytes) is the newest log file, actively updated through 14:50:40 IST.
It records typing Prompt 3 requesting the splash screen (custom inventory box logo, "smart inventory, safer communities" tagline, blue-white background illustration, and loading animation).
It also captures typing Prompt 4 for the login UI (logo, email, password, show/hide password, remember me, forgot password, login button, sign-up link, and form validation), followed by `commit and push`.
All Dart code, custom logo painter, background artwork, and tests were generated by the AI assistant matching those two prompts.

---

## [9fae949] - 2026-12-28 14:35:29 IST

- **Progression**: `b51920f` --> `3aec233` --> `9fae949`
- **Old Commit Hash**: `b51920f`
- **New Commit Hash**: `9fae949`
- **Timestamp (IST)**: `2026-12-28 14:35:29 IST`
- **Commit Message**: `feat(theme): redesign Stocka with royal blue & white UI, Plus Jakarta Sans, 3D banners, and smooth animations`

### Progression Summary
Redesigned Stocka with a Royal Blue & White Material 3 theme (`#1565D8` / `#0B3B8C` / `#FFFFFF` on `#F3F7FD`), soft blue-tinted card elevation, rounded corners, and a harmonized navy dark mode.
Added `google_fonts` with `Plus Jakarta Sans` typography and bundled four offline 3D banner illustrations in `Source-Code/assets/images/` used across every screen.
Added `AnimatedEntrance` staggered reveals, `ScreenHeroBanner` artwork headers, `AnimatedSwitcher` tab transitions, `Hero` SKU icon transitions, and animated category progress bars.
Fixed a compact-width `ScreenHeroBanner` overflow caught during testing; `flutter analyze` returned zero issues and all 8/8 unit and widget tests passed.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__14-22-45.log (693 bytes) is the newest log file, actively updated through 14:35:03 IST.
It captures the full Prompt 2 request typed in Visual Studio Code asking for a blue-and-white theme, rounded cards, modern UI, attractive fonts, smooth animations, professional icons, and images on every screen.
It also records the follow-up instruction to commit and push into the pasted Stocka GitHub repository URL.
All Dart theme code, generated banner images, and tests were authored by the AI assistant matching this prompt, while manual typing consisted solely of prompts and URL pasting.

---

## [b51920f] - 2026-12-28 14:26:04 IST

- **Progression**: `050b375` --> `b51920f`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `b51920f`
- **Timestamp (IST)**: `2026-12-28 14:26:04 IST`
- **Commit Message**: `feat(stocka): scaffold clean-architecture Flutter inventory app with Material 3 UI`

### Progression Summary
Scaffolded the Flutter Android and Web project `stocka` (`com.stocka.stocka`) inside `Source-Code/` with 78 tracked files.
Implemented Clean Architecture across `core/`, `app/`, and `features/` (`domain/`, `data/`, and `presentation/`) with `shared_preferences` offline-first persistence.
Added responsive Material 3 light/dark screens (Dashboard, Inventory, Product Detail, Add/Edit, Activity log, Settings) and reusable widgets switching between `NavigationBar` and `NavigationRail`.
Verified zero analyzer issues (`flutter analyze`) and 8/8 passing unit and widget tests (`flutter test`).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-28__14-22-45.log (319 bytes) is the newest log file, written between 14:22:45 and 14:24:20 IST.
It records returning from the lock screen to Visual Studio Code and typing `git remote add origin` followed by pasting the target repository URL.
It also captures the prompt asking to commit and push into the new repository, plus drafting a follow-up Prompt 2 request for a blue-and-white theme update.
The earlier 12:55 and 13:00 logs cover launching the session, while the Stocka app code itself was generated by the AI assistant rather than typed manually.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
