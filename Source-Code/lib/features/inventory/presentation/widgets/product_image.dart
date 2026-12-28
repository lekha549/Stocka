import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';
import 'product_list_tile.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.size = 50,
    this.width,
    this.height,
    this.hero = true,
  });

  final Product product;
  final double size;
  final double? width;
  final double? height;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = AppConstants.radiusMd + 2;
    final path = product.imagePath;
    final w = width ?? size;
    final h = height ?? size;

    Widget iconFallback = Container(
      width: w,
      height: h,
      color: isDark
          ? theme.colorScheme.primaryContainer
          : AppColors.softBlueWash,
      child: Icon(
        ProductListTile.iconForCategory(product.category),
        color: theme.colorScheme.primary,
        size: size * 0.48,
      ),
    );

    Widget fallback = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        CategoryCatalog.imageFor(product.category),
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => iconFallback,
      ),
    );

    if (path == null || path.isEmpty) {
      return hero
          ? Hero(tag: 'sku-visual-${product.id}', child: fallback)
          : fallback;
    }

    Widget image = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.file(
        File(path),
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );

    return hero
        ? Hero(tag: 'sku-visual-${product.id}', child: image)
        : image;
  }
}
