import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Rounded hero image banner with blue gradient scrim for visual identity on every screen.
class ScreenHeroBanner extends StatelessWidget {
  const ScreenHeroBanner({
    super.key,
    required this.assetPath,
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.icon,
    this.height = 156,
    this.trailing,
    this.lightOverlay = false,
  });

  final String assetPath;
  final String title;
  final String subtitle;
  final String? eyebrow;
  final IconData? icon;
  final double height;
  final Widget? trailing;
  final bool lightOverlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final useLight = lightOverlay && !isDark;

    final primaryText = useLight ? AppColors.primaryDeep : Colors.white;
    final secondaryText = useLight
        ? const Color(0xFF334E7A)
        : Colors.white.withValues(alpha: 0.88);

    final scrimGradient = useLight
        ? LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.94),
              Colors.white.withValues(alpha: 0.72),
              Colors.white.withValues(alpha: 0.12),
            ],
            stops: const [0.0, 0.48, 1.0],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          )
        : LinearGradient(
            colors: [
              AppColors.primaryDeep.withValues(alpha: 0.90),
              AppColors.seed.withValues(alpha: 0.56),
              Colors.transparent,
            ],
            stops: const [0.0, 0.58, 1.0],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          );

    return Container(
      constraints: BoxConstraints(minHeight: height),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        border: Border.all(
          color: useLight
              ? AppColors.lightBorder
              : Colors.white.withValues(alpha: isDark ? 0.10 : 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkShadow : AppColors.lightShadow,
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: scrimGradient),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spaceXl - 2,
              vertical: AppConstants.spaceLg + 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (eyebrow != null || icon != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: useLight
                                ? AppColors.softBlueWash
                                : Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: useLight
                                  ? AppColors.seed.withValues(alpha: 0.15)
                                  : Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icon != null) ...[
                                Icon(
                                  icon,
                                  size: 13,
                                  color: useLight
                                      ? AppColors.seed
                                      : Colors.white,
                                ),
                                const SizedBox(width: 5),
                              ],
                              if (eyebrow != null)
                                Text(
                                  eyebrow!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: useLight
                                        ? AppColors.seed
                                        : Colors.white,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm + 2),
                      ],
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Text(
                          subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppConstants.spaceMd),
                  trailing!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
