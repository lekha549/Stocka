import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/safety_guide.dart';
import '../widgets/safety_guide_card.dart';
import '../widgets/safety_illustration.dart';

/// Full illustrated step-by-step emergency safety guide page.
class SafetyGuideDetailPage extends StatefulWidget {
  const SafetyGuideDetailPage({
    super.key,
    required this.guide,
    required this.controller,
  });

  final SafetyGuide guide;
  final InventoryController controller;

  @override
  State<SafetyGuideDetailPage> createState() => _SafetyGuideDetailPageState();
}

class _SafetyGuideDetailPageState extends State<SafetyGuideDetailPage> {
  late final List<bool> _kitChecks =
      List<bool>.filled(widget.guide.kitItems.length, false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final guide = widget.guide;
    final accent = safetyAccentColor(guide.topic);
    final kitDone = _kitChecks.where((c) => c).length;

    final dangerFg = isDark ? AppColors.outOfStockDark : AppColors.outOfStock;
    final dangerBg = isDark ? AppColors.outOfStockBgDark : AppColors.outOfStockBg;
    final safeFg = isDark ? AppColors.inStockDark : AppColors.inStock;
    final safeBg = isDark ? AppColors.inStockBgDark : AppColors.inStockBg;

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.pageTitle),
        actions: [
          ThemeModeButton(
            themeMode: widget.controller.themeMode,
            onToggle: widget.controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            pad,
            AppConstants.spaceSm,
            pad,
            AppConstants.space2xl,
          ),
          children: [
            AnimatedEntrance(
              child: AppCard(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SafetyIllustration(
                      scene: guide.heroScene,
                      height: 196,
                      borderRadius: AppConstants.radiusMd,
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Wrap(
                      spacing: AppConstants.spaceSm,
                      runSpacing: AppConstants.spaceXs,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                safetyTopicIcon(guide.topic),
                                size: 14,
                                color: accent,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                guide.title,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${guide.steps.length} illustrated steps',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Text(
                      guide.summary,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              decoration: BoxDecoration(
                color: dangerBg,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                border: Border.all(color: dangerFg.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: dangerFg, size: 22),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: Text(
                      guide.warningBanner,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: dangerFg,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Container(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.phone_in_talk_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: Text(
                      guide.helpline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Step-by-Step Guide'),
            const SizedBox(height: AppConstants.spaceSm),
            for (var i = 0; i < guide.steps.length; i++) ...[
              AnimatedEntrance(
                delayMs: i * 40,
                child: AppCard(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SafetyIllustration(
                        scene: guide.steps[i].scene,
                        height: 132,
                        borderRadius: AppConstants.radiusMd,
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  guide.steps[i].phase.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  guide.steps[i].title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceSm),
                      Text(
                        guide.steps[i].detail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
            ],
            const SizedBox(height: AppConstants.spaceSm),
            const SectionHeader(title: "Do's and Don'ts"),
            const SizedBox(height: AppConstants.spaceSm),
            _RuleListCard(
              title: 'Do',
              icon: Icons.check_circle_rounded,
              color: safeFg,
              backgroundColor: safeBg,
              iconData: Icons.check_rounded,
              items: guide.doList,
            ),
            const SizedBox(height: AppConstants.spaceMd),
            _RuleListCard(
              title: 'Avoid',
              icon: Icons.cancel_rounded,
              color: dangerFg,
              backgroundColor: dangerBg,
              iconData: Icons.close_rounded,
              items: guide.avoidList,
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Emergency Kit'),
            const SizedBox(height: AppConstants.spaceSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '$kitDone of ${guide.kitItems.length} items packed',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.backpack_rounded,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: kitDone / guide.kitItems.length,
                            minHeight: 7,
                            color: theme.colorScheme.primary,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (var i = 0; i < guide.kitItems.length; i++) ...[
                    const Divider(height: 1),
                    CheckboxListTile(
                      value: _kitChecks[i],
                      dense: true,
                      activeColor: theme.colorScheme.primary,
                      title: Text(
                        guide.kitItems[i],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (value) => setState(
                        () => _kitChecks[i] = value ?? false,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleListCard extends StatelessWidget {
  const _RuleListCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.iconData,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final IconData iconData;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      color: backgroundColor,
      padding: const EdgeInsets.all(AppConstants.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: AppConstants.spaceSm),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(iconData, color: color, size: 18),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: Text(
                    item,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceSm),
          ],
        ],
      ),
    );
  }
}
