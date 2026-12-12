import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/app/app_controller.dart';
import 'package:ghost_hunter/app/app_theme.dart';
import 'package:ghost_hunter/app/ghost_hunter_app.dart';
import 'package:ghost_hunter/logging/csv_logger.dart';
import 'package:ghost_hunter/models/app_settings.dart';
import 'package:ghost_hunter/persistence/app_preferences.dart';
import 'package:ghost_hunter/signal/fake_signal_source.dart';
import 'package:ghost_hunter/ui/live_radar.dart';

void main() {
  testWidgets('shows live evidence from an injected signal source', (
    tester,
  ) async {
    final controller = AppController(
      signalSource: FakeSignalSource(
        const [-60, -60, -60, -60, -60, -60, -60, -60, -60, -60],
        interval: const Duration(milliseconds: 20),
        loop: true,
      ),
      preferences: AppPreferences.memory(),
      logger: _TestCsvLogger(),
      requestPermission: false,
    );
    await tester.pumpWidget(GhostHunterApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ghost Hunter'), findsOneWidget);
    expect(find.text('Live evidence'), findsOneWidget);
    expect(find.text('Area clear'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(LiveRadar), matching: find.text('-60')),
      findsOneWidget,
    );
    expect(find.text('Start logging'), findsOneWidget);

    expect(find.text('Hunt'), findsWidgets);
    expect(find.text('Tune'), findsOneWidget);
    expect(find.text('Trials'), findsOneWidget);

    await tester.tap(find.text('Tune'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Interface theme'), findsOneWidget);
    expect(find.text('Glacier'), findsOneWidget);
    final chooser = find.text('Interface theme');
    ThemeData activeTheme() => Theme.of(tester.element(chooser));
    final glacier = activeTheme();
    expect(glacier.brightness, Brightness.light);
    expect(glacier.textTheme.bodyMedium?.fontFamily, 'Google Sans Flex');

    await tester.ensureVisible(find.text('Ember'));
    await tester.pump();
    await tester.tap(find.text('Ember'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(controller.settings.visualTheme, GhostHunterVisualTheme.fieldTool);
    final ember = activeTheme();
    expect(ember.brightness, Brightness.dark);
    expect(ember.colorScheme.primary, isNot(glacier.colorScheme.primary));

    await tester.ensureVisible(find.text('Afterdark'));
    await tester.pump();
    await tester.tap(find.text('Afterdark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(controller.settings.visualTheme, GhostHunterVisualTheme.cinematic);
    final afterdark = activeTheme();
    expect(afterdark.colorScheme.primary, isNot(ember.colorScheme.primary));
    expect(
      afterdark.extension<GhostThemeTokens>()?.scopeGradient,
      isA<RadialGradient>(),
    );

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Two-minute signal audit'), findsOneWidget);
    expect(find.text('Field protocol'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Live evidence'), findsOneWidget);

    controller.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'wide navigation skips the shared-axis transition with reduced motion',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      final controller = AppController(
        signalSource: FakeSignalSource(const [-60]),
        preferences: AppPreferences.memory(),
        logger: _TestCsvLogger(),
        requestPermission: false,
      );
      await tester.pumpWidget(GhostHunterApp(controller: controller));
      await tester.pump();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(PageTransitionSwitcher), findsNothing);

      await tester.tap(find.text('Trials'));
      await tester.pump();
      expect(find.text('Field protocol'), findsOneWidget);
      expect(find.text('Live evidence'), findsNothing);
      expect(find.byType(PageTransitionSwitcher), findsNothing);

      controller.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

class _TestCsvLogger extends CsvLogger {
  @override
  Future<void> initialize() async {}
}
