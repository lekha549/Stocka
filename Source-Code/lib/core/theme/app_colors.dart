import 'package:material_ui/material_ui.dart';

/// Premium blue-and-white brand tokens and harmonized semantic status colors.
class AppColors {
  const AppColors._();

  // Signature Royal Blue & Navy palette
  static const Color seed = Color(0xFF1565D8); // Premium Cobalt Blue
  static const Color primaryDeep = Color(0xFF0B3B8C); // Executive Navy
  static const Color primaryBright = Color(0xFF2F80ED); // Vibrant Azure
  static const Color secondary = Color(0xFF0EA5E9); // Crisp Sky Blue
  static const Color softBlueWash = Color(0xFFEAF2FE); // Tinted Icon Surface

  // Light surfaces (pure white cards on airy ice-blue canvas)
  static const Color lightBackground = Color(0xFFF3F7FD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDDE7F5);
  static const Color lightShadow = Color(0x141565D8);

  // Dark surfaces (midnight slate-navy)
  static const Color darkBackground = Color(0xFF0A1120);
  static const Color darkSurface = Color(0xFF121C30);
  static const Color darkBorder = Color(0xFF223352);
  static const Color darkShadow = Color(0x33000000);

  // Hero gradients
  static const LinearGradient heroGradientLight = LinearGradient(
    colors: [Color(0xFF0B3B8C), Color(0xFF1565D8), Color(0xFF2B88F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    colors: [Color(0xFF0B2559), Color(0xFF13489C), Color(0xFF1D6CE0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status tokens (light)
  static const Color inStock = Color(0xFF047857);
  static const Color inStockBg = Color(0xFFD1FAE5);
  static const Color lowStock = Color(0xFFB45309);
  static const Color lowStockBg = Color(0xFFFEF3C7);
  static const Color outOfStock = Color(0xFFDC2626);
  static const Color outOfStockBg = Color(0xFFFEE2E2);
  static const Color expired = Color(0xFF9F1239);
  static const Color expiredBg = Color(0xFFFFE4E6);

  // Status tokens (dark)
  static const Color inStockDark = Color(0xFF34D399);
  static const Color inStockBgDark = Color(0xFF10352A);
  static const Color lowStockDark = Color(0xFFFBBF24);
  static const Color lowStockBgDark = Color(0xFF3A290D);
  static const Color outOfStockDark = Color(0xFFF87171);
  static const Color outOfStockBgDark = Color(0xFF3D171A);
  static const Color expiredDark = Color(0xFFFDA4AF);
  static const Color expiredBgDark = Color(0xFF4C1121);

  // Movement tokens
  static const Color stockIn = Color(0xFF1565D8);
  static const Color stockInDark = Color(0xFF60A5FA);
  static const Color stockOut = Color(0xFFDC2626);
  static const Color stockOutDark = Color(0xFFF87171);
}
