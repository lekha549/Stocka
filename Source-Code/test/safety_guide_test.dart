import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/app.dart';
import 'package:stocka/app/di/service_locator.dart';
import 'package:stocka/core/constants/app_constants.dart';
import 'package:stocka/core/theme/app_theme.dart';
import 'package:stocka/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:stocka/features/profile/presentation/pages/profile_page.dart';
import 'package:stocka/features/safety/domain/data/safety_guide_catalog.dart';
import 'package:stocka/features/safety/domain/entities/safety_guide.dart';
import 'package:stocka/features/safety/presentation/pages/safety_guide_detail_page.dart';
import 'package:stocka/features/safety/presentation/pages/safety_guide_page.dart';
import 'package:stocka/features/safety/presentation/widgets/safety_guide_card.dart';
import 'package:stocka/features/safety/presentation/widgets/safety_illustration.dart';

Future<void> scrollToSafetyItem(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final states = find
        .byType(Scrollable)
        .evaluate()
        .where((e) {
          final s = e.widget as Scrollable;
          return s.axisDirection == AxisDirection.down ||
              s.axisDirection == AxisDirection.up;
        })
        .map((e) => (e as StatefulElement).state as ScrollableState)
        .where((s) => s.position.hasContentDimensions)
        .toList()
      ..sort(
        (a, b) => (b.position.maxScrollExtent - b.position.minScrollExtent)
            .compareTo(a.position.maxScrollExtent - a.position.minScrollExtent),
      );
    if (states.isNotEmpty) {
      final position = states.first.position;
      for (final direction in <double>[1, -1]) {
        var guard = 0;
        while (finder.evaluate().isEmpty && guard < 120) {
          final next = (position.pixels + direction * 250).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          );
          if ((next - position.pixels).abs() < 0.5) break;
          position.jumpTo(next);
          await tester.pump();
          guard++;
        }
        if (finder.evaluate().isNotEmpty) break;
      }
    }
  }
  if (finder.evaluate().isNotEmpty) {
    await Scrollable.ensureVisible(
      finder.evaluate().first,
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<InventoryController> buildController() async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    return controller;
  }

  group('Safety guide catalog', () {
    test('contains Floods, Fire, Earthquake and First Aid illustrated guides', () {
      final guides = SafetyGuideCatalog.all;
      expect(guides, hasLength(4));
      expect(
        guides.map((g) => g.topic).toList(),
        [
          SafetyGuideTopic.floods,
          SafetyGuideTopic.fire,
          SafetyGuideTopic.earthquake,
          SafetyGuideTopic.firstAid,
        ],
      );
      expect(guides.map((g) => g.title).toList(), [
        'Floods',
        'Fire',
        'Earthquake',
        'First Aid',
      ]);
      expect(guides.map((g) => g.pageTitle).toList(), [
        'Flood Safety Guide',
        'Fire Safety Guide',
        'Earthquake Safety Guide',
        'First Aid Guide',
      ]);
      expect(guides.map((g) => g.heroScene).toSet(), hasLength(4));

      for (final guide in guides) {
        expect(SafetyGuideCatalog.byTopic(guide.topic), same(guide));
        expect(guide.summary.trim(), isNotEmpty);
        expect(guide.warningBanner.trim(), isNotEmpty);
        expect(guide.helpline.trim(), isNotEmpty);
        expect(guide.helpline, anyOf(contains('112'), contains('101'), contains('108')));

        expect(guide.steps, hasLength(6));
        expect(guide.steps.map((s) => s.scene).toSet(), hasLength(6));
        for (final step in guide.steps) {
          expect(step.phase.trim(), isNotEmpty);
          expect(step.title.trim(), isNotEmpty);
          expect(step.detail.trim(), isNotEmpty);
        }

        expect(guide.doList.length, greaterThanOrEqualTo(4));
        expect(guide.avoidList.length, greaterThanOrEqualTo(4));
        expect(guide.kitItems.length, greaterThanOrEqualTo(4));
        expect(guide.doList.toSet(), hasLength(guide.doList.length));
        expect(guide.avoidList.toSet(), hasLength(guide.avoidList.length));
        for (final item in [...guide.doList, ...guide.avoidList, ...guide.kitItems]) {
          expect(item.trim(), isNotEmpty);
        }
      }
    });
  });

  group('Safety guide pages', () {
    testWidgets(
        'Safety Guide tab renders illustrated topic cards and keeps checklist sections',
        (tester) async {
      final controller = await buildController();
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: SafetyGuidePage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Illustrated Safety Guides'), findsOneWidget);
      expect(find.byType(SafetyGuideCard), findsNWidgets(4));
      expect(find.byType(SafetyIllustration), findsNWidgets(4));
      for (final title in ['Floods', 'Fire', 'Earthquake', 'First Aid']) {
        expect(find.text(title), findsOneWidget);
      }

      await scrollToSafetyItem(tester, find.text('Daily Safety Checklist'));
      expect(find.text('Daily Safety Checklist'), findsOneWidget);
      await scrollToSafetyItem(tester, find.text('Safe Handling'));
      expect(find.text('Safe Handling'), findsOneWidget);

      await scrollToSafetyItem(
        tester,
        find.text('Aisles and emergency exits are clear'),
      );
      final firstCheck = find.widgetWithText(
        CheckboxListTile,
        'Aisles and emergency exits are clear',
      );
      await tester.tap(firstCheck);
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(firstCheck).value, isTrue);
    });

    testWidgets(
        'Detail pages render hero art, all 6 illustrated steps, Do/Avoid and kit checklist',
        (tester) async {
      final controller = await buildController();
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final guide in SafetyGuideCatalog.all) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: SafetyGuideDetailPage(
              key: ValueKey<SafetyGuideTopic>(guide.topic),
              guide: guide,
              controller: controller,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.widgetWithText(AppBar, guide.pageTitle), findsOneWidget);
        expect(find.text(guide.warningBanner), findsOneWidget);
        expect(find.text(guide.helpline), findsOneWidget);
        expect(find.byType(SafetyIllustration), findsWidgets);
        expect(find.text('Step-by-Step Guide'), findsOneWidget);

        for (final step in guide.steps) {
          await scrollToSafetyItem(tester, find.text(step.title));
          expect(find.text(step.title), findsOneWidget);
          expect(find.text(step.detail), findsOneWidget);
        }

        await scrollToSafetyItem(tester, find.text(guide.doList.first));
        expect(find.text('Do'), findsOneWidget);
        expect(find.text(guide.doList.last), findsOneWidget);
        await scrollToSafetyItem(tester, find.text(guide.avoidList.last));
        expect(find.text('Avoid'), findsOneWidget);
        expect(find.text(guide.avoidList.first), findsOneWidget);

        final firstKit = guide.kitItems.first;
        await scrollToSafetyItem(tester, find.text(firstKit));
        expect(find.text('0 of ${guide.kitItems.length} items packed'), findsOneWidget);
        final kitTile = find.widgetWithText(CheckboxListTile, firstKit);
        await tester.tap(kitTile);
        await tester.pumpAndSettle();
        expect(tester.widget<CheckboxListTile>(kitTile).value, isTrue);
        expect(find.text('1 of ${guide.kitItems.length} items packed'), findsOneWidget);
      }
    });

    testWidgets(
        'Shell bottom nav and Profile link open each illustrated guide and navigate back',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.rememberMeKey: true,
        AppConstants.activeUserEmailKey: 'alex@stocka.app',
        AppConstants.rememberedEmailKey: 'alex@stocka.app',
      });
      final controller = await ServiceLocator.createInventoryController();
      final authController = await ServiceLocator.createAuthController();
      await controller.loadAll();

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        StockaApp(
          controller: controller,
          authController: authController,
          showSplash: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Safety Guide'));
      await tester.pumpAndSettle();
      expect(find.byType(SafetyGuidePage), findsOneWidget);

      for (final guide in SafetyGuideCatalog.all) {
        final cardTitle = find.text(guide.title);
        await scrollToSafetyItem(tester, cardTitle);
        await tester.tap(cardTitle);
        await tester.pumpAndSettle();

        expect(find.byType(SafetyGuideDetailPage), findsOneWidget);
        expect(find.widgetWithText(AppBar, guide.pageTitle), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(SafetyGuidePage), findsOneWidget);
      }

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      final profileSafetyLink = find.descendant(
        of: find.byType(ProfilePage),
        matching: find.text('Safety Guide'),
      );
      await scrollToSafetyItem(tester, profileSafetyLink);
      await tester.tap(profileSafetyLink);
      await tester.pumpAndSettle();
      expect(find.byType(SafetyGuidePage), findsOneWidget);
      expect(find.text('Illustrated Safety Guides'), findsOneWidget);
    });

    testWidgets('Wide layout renders all 4 illustrated cards in a single row',
        (tester) async {
      final controller = await buildController();
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: SafetyGuidePage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SafetyGuideCard), findsNWidgets(4));
      final yPositions = {
        for (final title in ['Floods', 'Fire', 'Earthquake', 'First Aid'])
          tester.getTopLeft(find.text(title)).dy,
      };
      expect(yPositions, hasLength(1));
      expect(find.text('Illustrated Safety Guides'), findsOneWidget);
    });
  });
}
