import 'package:material_ui/material_ui.dart';

/// Semantic brand and status color tokens for Stocka.
class AppColors {
  const AppColors._();

  // Brand seed & accents
  static const Color seed = Color(0xFF0F766E); // Deep Teal
  static const Color secondary = Color(0xFF0284C7); // Crisp Sky

  // Light surfaces
  static const Color lightBackground = Color(0xFFF4F7F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDCE4E7);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0E1518);
  static const Color darkSurface = Color(0xFF162024);
  static const Color darkBorder = Color(0xFF26353B);

  // Status tokens (light)
  static const Color inStock = Color(0xFF15803D);
  static const Color inStockBg = Color(0xFFDCFCE7);
  static const Color lowStock = Color(0xFFB45309);
  static const Color lowStockBg = Color(0xFFFEF3C7);
  static const Color outOfStock = Color(0xFFB91C1C);
  static const Color outOfStockBg = Color(0xFFFEE2E2);

  // Status tokens (dark)
  static const Color inStockDark = Color(0xFF4ADE80);
  static const Color inStockBgDark = Color(0xFF143524);
  static const Color lowStockDark = Color(0xFFFBBF24);
  static const Color lowStockBgDark = Color(0xFF3A2A10);
  static const Color outOfStockDark = Color(0xFFF87171);
  static const Color outOfStockBgDark = Color(0xFF3B1A1A);

  // Movement tokens
  static const Color stockIn = Color(0xFF047857);
  static const Color stockInDark = Color(0xFF34D399);
  static const Color stockOut = Color(0xFFC2410C);
  static const Color stockOutDark = Color(0xFFFB923C);
}
