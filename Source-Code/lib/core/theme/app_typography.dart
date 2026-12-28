import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Plus Jakarta Sans typographic hierarchy tuned for modern inventory dashboards.
class AppTypography {
  const AppTypography._();

  static TextTheme buildTextTheme(TextTheme base, Color onSurface) {
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base);
    return jakarta.copyWith(
      headlineLarge: jakarta.headlineLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
      ),
      headlineMedium: jakarta.headlineMedium?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: jakarta.headlineSmall?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: jakarta.titleLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: jakarta.titleMedium?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
      ),
      titleSmall: jakarta.titleSmall?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: jakarta.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: jakarta.bodyMedium?.copyWith(height: 1.4),
      labelLarge: jakarta.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      labelMedium: jakarta.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: jakarta.labelSmall?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
