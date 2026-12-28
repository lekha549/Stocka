import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';

/// Preferences, theme switcher, local data management, and app metadata.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  Future<void> _confirmAction({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() action,
    required String doneMessage,
    bool destructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await action();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(doneMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveContentFrame(
        maxWidth: 760,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            pad,
            AppConstants.spaceSm,
            pad,
            96,
          ),
          children: [
            const SectionHeader(title: 'Appearance'),
            const SizedBox(height: AppConstants.spaceSm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Mode',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                        ),
                      ],
                      selected: {controller.themeMode},
                      onSelectionChanged: (selection) =>
                          controller.setThemeMode(selection.first),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Offline Data'),
            const SizedBox(height: AppConstants.spaceSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.restore_rounded),
                    title: const Text('Restore Sample Inventory'),
                    subtitle: const Text(
                      'Replace current records with demo SKUs and activity',
                    ),
                    onTap: () => _confirmAction(
                      context: context,
                      title: 'Restore sample data?',
                      message:
                          'Current local items and movements will be replaced with the starter Stocka dataset.',
                      confirmLabel: 'Restore',
                      action: controller.resetDemoData,
                      doneMessage: 'Sample inventory restored',
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.delete_sweep_rounded,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      'Clear All Inventory Data',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    subtitle: const Text(
                      'Delete every SKU and stock movement stored on this device',
                    ),
                    onTap: () => _confirmAction(
                      context: context,
                      title: 'Clear all data?',
                      message:
                          'This removes all products and stock history stored locally on this device.',
                      confirmLabel: 'Clear All',
                      destructive: true,
                      action: controller.clearAllData,
                      doneMessage: 'All inventory data cleared',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'About Stocka'),
            const SizedBox(height: AppConstants.spaceSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.inventory_2_rounded),
                    title: Text(AppStrings.appName),
                    subtitle: Text(AppStrings.appTagline),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.architecture_rounded),
                    title: const Text('Architecture'),
                    subtitle: const Text(
                      'Clean Architecture · Domain / Data / Presentation',
                    ),
                    trailing: Text(
                      'v${AppConstants.appVersion}',
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
