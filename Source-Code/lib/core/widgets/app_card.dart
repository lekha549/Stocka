import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Outlined Material 3 surface card with consistent padding and tap feedback.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spaceLg),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      side: BorderSide(
        color: Theme.of(context).dividerTheme.color ??
            Theme.of(context).colorScheme.outlineVariant,
      ),
    );

    return Material(
      color: color ?? Theme.of(context).cardTheme.color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
