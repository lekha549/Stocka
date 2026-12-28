import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/widgets/section_header.dart';

class CategoryImageCard extends StatelessWidget {
  const CategoryImageCard({
    super.key,
    required this.category,
    this.selected = false,
    this.count,
    this.onTap,
    this.width = 128,
    this.height = 124,
  });

  final InventoryCategory category;
  final bool selected;
  final int? count;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      child: Material(
        color: selected
            ? category.color.withValues(alpha: 0.12)
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: width,
            height: height,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(
                color: selected
                    ? category.color
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMd - 2,
                        ),
                        child: Image.asset(
                          category.imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: category.color,
                            child: Icon(
                              category.icon,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: category.color,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? category.color
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 3),
                      Text(
                        '$count',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: category.color,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryImageRail extends StatelessWidget {
  const CategoryImageRail({
    super.key,
    required this.selected,
    required this.onSelected,
    this.counts = const {},
    this.title = 'Browse by Category',
    this.showHeader = true,
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final Map<String, int> counts;
  final String title;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader) ...[
          SectionHeader(
            title: title,
            actionLabel: selected == 'All' ? null : 'Show all',
            onAction: selected == 'All' ? null : () => onSelected('All'),
          ),
          const SizedBox(height: AppConstants.spaceSm),
        ],
        SizedBox(
          height: 124,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: CategoryCatalog.items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppConstants.spaceSm),
            itemBuilder: (context, index) {
              final category = CategoryCatalog.items[index];
              return CategoryImageCard(
                category: category,
                selected: selected == category.name,
                count: counts[category.name],
                onTap: () => onSelected(
                  selected == category.name ? 'All' : category.name,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
