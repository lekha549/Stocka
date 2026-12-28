import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import 'stocka_logo_mark.dart';

/// Soft rounded search field with subtle blue shadow, clear button and filter action.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search by name, SKU, or category...',
    this.onFilterTap,
    this.activeFilterCount = 0,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onFilterTap;
  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.darkShadow : AppColors.lightShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: hintText,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            controller.clear();
                            onChanged('');
                          },
                        ),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusMd),
                    borderSide: BorderSide(
                      color: theme.dividerTheme.color ??
                          theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onFilterTap != null) ...[
          const SizedBox(width: AppConstants.spaceSm),
          Badge.count(
            count: activeFilterCount,
            isLabelVisible: activeFilterCount > 0,
            child: IconButton.filledTonal(
              tooltip: 'Filters',
              style: IconButton.styleFrom(
                minimumSize: const Size(50, 50),
                maximumSize: const Size(50, 50),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusMd),
                ),
              ),
              onPressed: onFilterTap,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact brand badge reusing Stocka's custom isometric inventory box logo.
class AppBrandBadge extends StatelessWidget {
  const AppBrandBadge({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) {
    return StockaLogoMark(size: size);
  }
}
