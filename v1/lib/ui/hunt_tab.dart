import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_theme.dart';
import '../detector/detector.dart';
import '../models/app_settings.dart';
import 'live_radar.dart';
import 'signal_trace.dart';
import 'widgets/app_panel.dart';
import 'widgets/expansion_chevron.dart';
import 'widgets/formatters.dart';
import 'widgets/themed_action_button.dart';

class HuntTab extends StatelessWidget {
  const HuntTab({
    super.key,
    required this.controller,
    required this.onOpenTune,
  });

  final AppController controller;
  final VoidCallback onOpenTune;

  @override
  Widget build(BuildContext context) {
    final result = controller.latestResult;
    final fresh = controller.isMonitoring && !controller.isSignalStale;
    final history = controller.history;
    final readings = history.sublist(
      math.max(0, history.length - (result?.filledSamples ?? 0)),
    );
    final windowSpan =
        readings.isNotEmpty && readings.length == result?.windowSize
        ? readings.last.sample.timestamp.difference(
            readings.first.sample.timestamp,
          )
        : null;
    return TabPageFrame(
      storageKey: 'hunt-tab',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'Hunt',
            description:
                'Watch Wi-Fi signal changes and record detector decisions.',
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final scope = _SignalPlate(
                result: result,
                readings: readings,
                windowSize:
                    result?.windowSize ?? controller.settings.windowSize,
                fresh: fresh,
              );
              final evidence = _EvidencePanel(
                controller: controller,
                onOpenTune: onOpenTune,
                result: fresh ? result : null,
                windowSpan: fresh ? windowSpan : null,
              );
              if (constraints.maxWidth >= 824) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: scope),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: evidence),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [scope, const SizedBox(height: 16), evidence],
              );
            },
          ),
          const SizedBox(height: 20),
          _History(controller: controller),
          if (controller.settings.visualTheme ==
              GhostHunterVisualTheme.educational) ...[
            const SizedBox(height: 16),
            _DecisionGuide(controller: controller),
          ],
        ],
      ),
    );
  }
}

class _SignalPlate extends StatelessWidget {
  const _SignalPlate({
    required this.result,
    required this.readings,
    required this.windowSize,
    required this.fresh,
  });

  final DetectorResult? result;
  final List<DetectorResult> readings;
  final int windowSize;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GhostThemeTokens>()!;
    final count = readings.length;
    final scope = LiveRadar(
      readings: readings,
      windowSize: windowSize,
      fresh: fresh,
    );
    final state = _DetectorState(result: result, fresh: fresh);
    final border = palette.scopeMuted.withValues(alpha: 0.26);

    return AppPanel.scope(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Signal scope',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: palette.scopeInk,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.scopeInk.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        fresh
                            ? CupertinoIcons.circle_fill
                            : CupertinoIcons.pause_circle,
                        color: fresh ? palette.scopeSignal : palette.scopeMuted,
                        size: fresh ? 7 : 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        fresh
                            ? 'Receiving'
                            : result == null
                            ? 'Waiting'
                            : 'Stale',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.scopeInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: border, height: 1),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context);
              if (constraints.maxWidth >= 460 && textScale.scale(40) <= 54) {
                return Row(
                  children: [
                    Expanded(flex: 5, child: state),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: SizedBox(height: 268, child: scope),
                    ),
                  ],
                );
              }
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    state,
                    SizedBox(height: 206, child: scope),
                  ],
                ),
              );
            },
          ),
          Divider(color: border, height: 1),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Rolling window · oldest to newest',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.scopeMuted,
                ),
              ),
              Text(
                '$count / $windowSize samples',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.scopeInk,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetectorState extends StatelessWidget {
  const _DetectorState({required this.result, required this.fresh});

  final DetectorResult? result;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GhostThemeTokens>()!;
    final state = result?.state ?? PresenceState.warmingUp;
    final (String title, String detail) = switch ((fresh, state)) {
      (false, _) when result == null => (
        'Awaiting signal',
        kIsWeb
            ? 'Waiting for the first simulated reading.'
            : 'Waiting for connected Wi-Fi readings.',
      ),
      (false, _) => (
        'Signal stale',
        'The scope pauses until a fresh reading arrives.',
      ),
      (_, PresenceState.warmingUp) => (
        'Listening',
        'Collecting the first window of signal readings.',
      ),
      (_, PresenceState.absent) => (
        switch (palette.visualTheme) {
          GhostHunterVisualTheme.educational => 'Area clear',
          GhostHunterVisualTheme.fieldTool => 'Sector clear',
          GhostHunterVisualTheme.cinematic => 'The room is quiet',
        },
        'No presence detected. Variance is below the trigger.',
      ),
      (_, PresenceState.present) => (
        'Presence detected',
        _presenceDetail(result!),
      ),
    };
    final titleColor = fresh && state == PresenceState.present
        ? palette.scopePresence
        : palette.scopeInk;
    final headline = Text(
      title,
      key: ValueKey(title),
      style: theme.textTheme.headlineLarge?.copyWith(color: titleColor),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          label: 'Detector state: $title',
          excludeSemantics: true,
          child: MediaQuery.disableAnimationsOf(context)
              ? headline
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder: (current, _) =>
                      current ?? const SizedBox.shrink(),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: Tween(begin: 0.70, end: 1.0).animate(animation),
                    child: child,
                  ),
                  child: headline,
                ),
        ),
        const SizedBox(height: 7),
        Text(
          detail,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: palette.scopeMuted,
          ),
        ),
      ],
    );
  }

  String _presenceDetail(DetectorResult result) {
    final variance = result.variance ?? 0;
    if (variance >= result.threshold) {
      return 'Signal variance reached the detection trigger.';
    }
    if (variance >= result.offThreshold) {
      return 'Variance remains above the release threshold.';
    }
    return 'The presence hold keeps the last detection active.';
  }
}

class _EvidencePanel extends StatelessWidget {
  const _EvidencePanel({
    required this.controller,
    required this.onOpenTune,
    required this.result,
    required this.windowSpan,
  });

  final AppController controller;
  final VoidCallback onOpenTune;
  final DetectorResult? result;
  final Duration? windowSpan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final result = this.result;
    final busy = controller.isLogOperationBusy;
    final logging = controller.isLogging;
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text('Live evidence', style: theme.textTheme.titleMedium),
              Text(
                result == null
                    ? 'No current reading'
                    : 'Read at ${formatClock(result.sample.timestamp)}',
                style: muted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Table(
            border: TableBorder(
              top: BorderSide(color: scheme.outlineVariant),
              horizontalInside: BorderSide(color: scheme.outlineVariant),
              verticalInside: BorderSide(color: scheme.outlineVariant),
              bottom: BorderSide(color: scheme.outlineVariant),
            ),
            children: [
              TableRow(
                children: [
                  _Metric(
                    label: 'Variance',
                    value: result?.variance?.toStringAsFixed(2) ?? '—',
                    unit: 'dBm²',
                  ),
                  _Metric(
                    label: 'Trigger',
                    value: (result?.threshold ?? controller.threshold)
                        .toStringAsFixed(2),
                    unit: 'dBm²',
                  ),
                ],
              ),
              TableRow(
                children: [
                  _Metric(
                    label: 'Sample rate',
                    value: result == null
                        ? '—'
                        : controller.samplesPerSecond.toStringAsFixed(1),
                    unit: '/s',
                  ),
                  _Metric(
                    label: 'Window span',
                    value: formatDurationCompact(windowSpan),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: logging
                      ? Padding(
                          key: const ValueKey('recording'),
                          padding: const EdgeInsets.only(right: 7),
                          child: Icon(
                            CupertinoIcons.circle_fill,
                            color: scheme.tertiary,
                            size: 14,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: Text(
                    logging ? 'Recording CSV' : 'Capture',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            logging
                ? 'Stop logging before exporting this capture.'
                : 'Export readings and field-trial outcomes as CSV files.',
            style: muted,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ThemedActionButton(
                onPressed: busy ? null : controller.toggleLogging,
                icon: logging
                    ? CupertinoIcons.stop_circle
                    : CupertinoIcons.circle_fill,
                label: logging ? 'Stop logging' : 'Start logging',
              ),
              ThemedActionButton(
                onPressed: busy || logging
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final message = await controller.exportLatestLog();
                        if (message != null && messenger.mounted) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        }
                      },
                icon: CupertinoIcons.arrow_down_to_line,
                label: 'Export CSV',
                variant: ThemedActionVariant.secondary,
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: ThemedActionButton(
              onPressed: onOpenTune,
              icon: CupertinoIcons.slider_horizontal_3,
              label: controller.calibration == null
                  ? 'Calibrate'
                  : 'Tune detector',
              variant: ThemedActionVariant.quiet,
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.unit = ''});

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 3),
          Text.rich(
            TextSpan(
              text: value,
              children: [
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
              ],
            ),
            style: theme.textTheme.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 18,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('RSSI over time', style: theme.textTheme.titleMedium),
              Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        CupertinoIcons.circle_fill,
                        size: 8,
                        color: scheme.tertiary,
                      ),
                    ),
                    const TextSpan(text: '  Presence detected'),
                  ],
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Signal strength in dBm · up to the last 60 seconds',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          SignalTrace(
            results: controller.history,
            sampleInterval: controller.sampleInterval,
          ),
        ],
      ),
    );
  }
}

class _DecisionGuide extends StatelessWidget {
  const _DecisionGuide({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        key: const PageStorageKey('decision-guide'),
        shape: const Border(),
        collapsedShape: const Border(),
        expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        leading: const Icon(CupertinoIcons.info_circle),
        title: const Text('How this decision was made'),
        trailing: const ExpansionChevron(),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        children: [
          Text(
            'Read the scope clockwise. Each segment is one reading; stronger signals plot farther from the center. The dot at the lower right marks the latest reading.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'When variance in the last ${controller.settings.windowSize} readings reaches the trigger, the detector marks presence. It clears after variance falls below the release threshold and the hold has elapsed.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Reading interval: ${formatDurationCompact(controller.sampleInterval)}. ${controller.permissionLabel}.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
