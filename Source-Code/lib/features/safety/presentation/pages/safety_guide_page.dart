import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/data/safety_guide_catalog.dart';
import '../../domain/entities/safety_guide.dart';
import '../widgets/safety_guide_card.dart';
import 'safety_guide_detail_page.dart';

class SafetyGuidePage extends StatefulWidget {
  const SafetyGuidePage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  State<SafetyGuidePage> createState() => _SafetyGuidePageState();
}

class _SafetyGuidePageState extends State<SafetyGuidePage> {
  final List<bool> _checks = List<bool>.filled(4, false);

  static const List<_GuidanceItem> _items = [
    _GuidanceItem(
      icon: Icons.low_priority_rounded,
      title: 'Store Heavy Items Low',
      body:
          'Keep heavy cartons on lower shelves and lift with bent knees to avoid back strain.',
    ),
    _GuidanceItem(
      icon: Icons.event_busy_rounded,
      title: 'Isolate Expired Products',
      body:
          'Move expired SKUs to a labeled quarantine area and log disposal; never dispatch expired goods.',
    ),
    _GuidanceItem(
      icon: Icons.label_important_outlined,
      title: 'Label & Separate Stock',
      body:
          'Keep food, chemicals, and electronics apart with clear SKU, batch, and expiry labels.',
    ),
    _GuidanceItem(
      icon: Icons.exit_to_app_rounded,
      title: 'Keep Exit Routes Clear',
      body:
          'Maintain dry floors, clear aisles, and unobstructed access to fire extinguishers and exits.',
    ),
  ];

  static const List<String> _checkLabels = [
    'Aisles and emergency exits are clear',
    'Expired items are segregated and logged',
    'Required PPE is worn when handling stock',
    'Fire extinguisher and first-aid kit are stocked',
  ];

  void _openGuide(BuildContext context, SafetyGuide guide) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SafetyGuideDetailPage(
          guide: guide,
          controller: widget.controller,
        ),
      ),
    );
  }

  Widget _buildIllustratedGuides(BuildContext context) {
    final theme = Theme.of(context);
    const guides = SafetyGuideCatalog.all;

    return AnimatedEntrance(
      delayMs: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'Illustrated Safety Guides'),
          const SizedBox(height: AppConstants.spaceXs),
          Text(
            'Tap a topic for illustrated step-by-step scenes, do\'s and don\'ts and emergency kit lists.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 640 ? 4 : 2;
              final illustrationHeight = columns == 4 ? 116.0 : 104.0;
              final rows = <Widget>[];

              for (var start = 0; start < guides.length; start += columns) {
                final limit = start + columns;
                final end = limit < guides.length ? limit : guides.length;
                final cards = <Widget>[];
                for (var i = start; i < end; i++) {
                  if (i > start) {
                    cards.add(const SizedBox(width: AppConstants.spaceMd));
                  }
                  final guide = guides[i];
                  cards.add(
                    Expanded(
                      child: SafetyGuideCard(
                        guide: guide,
                        illustrationHeight: illustrationHeight,
                        onTap: () => _openGuide(context, guide),
                      ),
                    ),
                  );
                }
                rows.add(
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: end < guides.length
                          ? AppConstants.spaceMd
                          : 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: cards,
                    ),
                  ),
                );
              }

              return Column(children: rows);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = ResponsiveLayout.horizontalPadding(context);
    final completed = _checks.where((checked) => checked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guide'),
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
          padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceSm, pad, 104),
          children: [
            AnimatedEntrance(
              child: ScreenHeroBanner(
                assetPath: AppConstants.dashboardHeroAsset,
                eyebrow: 'SAFETY FIRST',
                icon: Icons.shield_rounded,
                title: 'Safety Guide',
                subtitle:
                    'Illustrated emergency guides plus everyday warehouse habits that protect your team',
                height: 152,
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            _buildIllustratedGuides(context),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: 'Daily Safety Checklist',
                    actionLabel: '$completed / ${_checks.length} done',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppConstants.spaceLg,
                            AppConstants.spaceMd,
                            AppConstants.spaceLg,
                            AppConstants.spaceSm,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: completed / _checks.length,
                              minHeight: 7,
                              color: theme.colorScheme.primary,
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                            ),
                          ),
                        ),
                        for (var i = 0; i < _checkLabels.length; i++) ...[
                          CheckboxListTile(
                            value: _checks[i],
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            activeColor: theme.colorScheme.primary,
                            title: Text(
                              _checkLabels[i],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onChanged: (value) => setState(
                              () => _checks[i] = value ?? false,
                            ),
                          ),
                          if (i < _checkLabels.length - 1) const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Safe Handling'),
                  const SizedBox(height: AppConstants.spaceSm),
                  ..._items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spaceSm,
                      ),
                      child: AppCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppConstants.radiusMd),
                              ),
                              child: Icon(
                                item.icon,
                                color: theme.colorScheme.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spaceMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.body,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            AnimatedEntrance(
              delayMs: 200,
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.outOfStockBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emergency_rounded,
                        color: AppColors.outOfStock,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Response',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Stop work, alert your supervisor, and call local emergency services (112) for fire, injury, or chemical spills. Follow the product safety sheet before cleaning up.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidanceItem {
  const _GuidanceItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
