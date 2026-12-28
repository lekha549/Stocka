import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/safety_guide.dart';
import 'safety_illustration.dart';

Color safetyAccentColor(SafetyGuideTopic topic) => switch (topic) {
      SafetyGuideTopic.floods => const Color(0xFF0284C7),
      SafetyGuideTopic.fire => const Color(0xFFDC2626),
      SafetyGuideTopic.earthquake => const Color(0xFFD97706),
      SafetyGuideTopic.firstAid => const Color(0xFF0D9488),
    };

IconData safetyTopicIcon(SafetyGuideTopic topic) => switch (topic) {
      SafetyGuideTopic.floods => Icons.water_rounded,
      SafetyGuideTopic.fire => Icons.local_fire_department_rounded,
      SafetyGuideTopic.earthquake => Icons.landscape_rounded,
      SafetyGuideTopic.firstAid => Icons.medical_services_rounded,
    };

/// Illustrated card for one emergency guide topic.
class SafetyGuideCard extends StatelessWidget {
  const SafetyGuideCard({
    super.key,
    required this.guide,
    required this.onTap,
    this.illustrationHeight = 104,
  });

  final SafetyGuide guide;
  final VoidCallback onTap;
  final double illustrationHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = safetyAccentColor(guide.topic);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spaceSm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SafetyIllustration(
            scene: guide.heroScene,
            height: illustrationHeight,
            borderRadius: AppConstants.radiusMd,
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Row(
            children: [
              Expanded(
                child: Text(
                  guide.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: accent),
            ],
          ),
          const SizedBox(height: AppConstants.spaceXs),
          Text(
            '${guide.steps.length} illustrated steps',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
