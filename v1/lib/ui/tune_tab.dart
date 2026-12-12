import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_theme.dart';
import '../models/app_settings.dart';
import 'widgets/app_panel.dart';
import 'widgets/capture_progress.dart';
import 'widgets/formatters.dart';
import 'widgets/themed_action_button.dart';

class TuneTab extends StatelessWidget {
  const TuneTab({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return TabPageFrame(
      storageKey: 'tune-tab',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'Tune',
            description:
                'Set an empty-room baseline and adjust how the detector responds.',
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final calibration = _CalibrationPanel(controller: controller);
              final response = _ResponseSummary(controller: controller);
              final tuning = _DetectorTuning(controller: controller);
              final appearance = _ThemeChooser(controller: controller);
              if (constraints.maxWidth >= 824) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        children: [
                          calibration,
                          const SizedBox(height: 20),
                          tuning,
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          appearance,
                          const SizedBox(height: 20),
                          response,
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  calibration,
                  const SizedBox(height: 16),
                  appearance,
                  const SizedBox(height: 16),
                  response,
                  const SizedBox(height: 16),
                  tuning,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeChooser extends StatelessWidget {
  const _ThemeChooser({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Interface theme', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Choose a palette for all three tabs.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (final option in GhostHunterVisualTheme.values) ...[
            _ThemeChoice(
              theme: option,
              selected: controller.settings.visualTheme == option,
              onTap: () => controller.setVisualTheme(option),
            ),
            if (option != GhostHunterVisualTheme.values.last)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final GhostHunterVisualTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeTheme = Theme.of(context);
    final scheme = activeTheme.colorScheme;
    final preview = themeTokensFor(theme);
    final radius = BorderRadius.circular(16);
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLow,
              borderRadius: radius,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: preview.scopeSurface,
                    gradient: preview.scopeGradient,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 42,
                    child: Icon(
                      switch (theme) {
                        GhostHunterVisualTheme.educational =>
                          CupertinoIcons.drop_fill,
                        GhostHunterVisualTheme.fieldTool =>
                          CupertinoIcons.flame_fill,
                        GhostHunterVisualTheme.cinematic =>
                          CupertinoIcons.moon_stars_fill,
                      },
                      size: 18,
                      color: preview.scopeSignal,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        theme.label,
                        style: activeTheme.textTheme.titleSmall,
                      ),
                      Text(
                        theme.description,
                        style: activeTheme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? CupertinoIcons.checkmark_circle_fill
                      : CupertinoIcons.circle,
                  size: 18,
                  color: selected ? scheme.primary : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalibrationPanel extends StatelessWidget {
  const _CalibrationPanel({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final calibration = controller.calibration;
    final theme = Theme.of(context);
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Empty-room calibration', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text(
            'Keep the phone still and leave the room empty to measure its normal signal variance.',
          ),
          if (calibration != null) ...[
            const SizedBox(height: 14),
            Semantics(
              liveRegion: true,
              child: Text(
                'Saved baseline: ${calibration.baselineVariance.toStringAsFixed(3)} dBm² from ${calibration.sampleCount} readings',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              formatDateTime(calibration.calibratedAt),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 14),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            curve: Curves.easeOutCubic,
            child: controller.isCalibrating
                ? CaptureProgress(
                    label: 'Measuring baseline',
                    remaining: controller.calibrationRemaining,
                    progress: controller.calibrationProgress,
                    onCancel: controller.cancelCalibration,
                  )
                : Align(
                    alignment: Alignment.centerLeft,
                    child: ThemedActionButton(
                      onPressed:
                          controller.isMonitoring && !controller.isSignalStale
                          ? controller.startCalibration
                          : null,
                      icon: CupertinoIcons.play_fill,
                      label: calibration == null
                          ? 'Calibrate empty room'
                          : 'Calibrate again',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResponseSummary extends StatelessWidget {
  const _ResponseSummary({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = theme.extension<GhostThemeTokens>()!;
    final live = controller.isMonitoring && !controller.isSignalStale;
    final span = live ? controller.estimatedWindowSpan : null;
    final interval = live ? controller.sampleInterval : null;
    return AppPanel.scope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Decision window',
            style: theme.textTheme.titleMedium?.copyWith(color: scope.scopeInk),
          ),
          const SizedBox(height: 8),
          Text(
            formatDurationCompact(span),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: scope.scopeSignal,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            span == null
                ? 'Waiting for enough live readings to estimate response time.'
                : 'Estimated time to collect ${controller.settings.windowSize} readings at ${controller.samplesPerSecond.toStringAsFixed(1)}/s.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scope.scopeMuted,
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scope.scopeMuted.withValues(alpha: 0.30)),
          const SizedBox(height: 10),
          Text(
            'Reading interval: ${formatDurationCompact(interval)}',
            style: theme.textTheme.labelMedium?.copyWith(color: scope.scopeInk),
          ),
        ],
      ),
    );
  }
}

class _DetectorTuning extends StatelessWidget {
  const _DetectorTuning({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Detector tuning',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Changes apply immediately. Shorter windows react faster but can increase false detections.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _LabeledSlider(
            label: 'Sensitivity',
            valueLabel:
                '${controller.sensitivity.round()}% · ${controller.settings.thresholdMultiplier.toStringAsFixed(1)}× baseline',
            help: 'Higher sensitivity lowers the variance needed to trigger.',
            value: controller.sensitivity,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: controller.setSensitivity,
          ),
          const Divider(height: 28),
          _LabeledSlider(
            label: 'Rolling window',
            valueLabel: '${controller.settings.windowSize} samples',
            help:
                'This is the main tradeoff between response speed and stability.',
            value: controller.settings.windowSize.toDouble(),
            min: 5,
            max: 60,
            divisions: 55,
            onChanged: controller.setWindowSize,
          ),
          const Divider(height: 28),
          _LabeledSlider(
            label: 'Presence hold',
            valueLabel: '${controller.settings.holdSeconds} seconds',
            help: 'Keeps PRESENT visible after the last strong motion window.',
            value: controller.settings.holdSeconds.toDouble(),
            min: 0,
            max: 20,
            divisions: 20,
            onChanged: controller.setHoldSeconds,
          ),
          if (!kIsWeb) ...[
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sound and vibration alerts'),
              subtitle: const Text('Alert once when presence is detected.'),
              value: controller.settings.alertsEnabled,
              onChanged: controller.setAlertsEnabled,
            ),
          ],
        ],
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.valueLabel,
    required this.help,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final String help;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          runSpacing: 2,
          children: [
            Text(label, style: theme.textTheme.titleSmall),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        Semantics(
          label: label,
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: valueLabel,
            semanticFormatterCallback: (_) => valueLabel,
            onChanged: onChanged,
          ),
        ),
        Text(
          help,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
