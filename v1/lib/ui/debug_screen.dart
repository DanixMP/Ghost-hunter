import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../detector/detector.dart';
import '../models/field_trial.dart';
import 'live_radar.dart';
import 'signal_trace.dart';

class DebugScreen extends StatelessWidget {
  const DebugScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Ghost Hunter'),
            actions: [
              IconButton(
                tooltip: controller.settings.alertsEnabled
                    ? 'Disable presence alerts'
                    : 'Enable presence alerts',
                onPressed: () => controller.setAlertsEnabled(
                  !controller.settings.alertsEnabled,
                ),
                icon: Icon(
                  controller.settings.alertsEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            top: false,
            child: controller.isBusy && !controller.isInitialized
                ? const _LoadingView()
                : _Dashboard(controller: controller),
          ),
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(),
            SizedBox(height: 20),
            Text('Opening the WiFi signal recorder...'),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded = constraints.maxWidth >= 840;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                expanded ? 32 : 16,
                12,
                expanded ? 32 : 16,
                40,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (controller.errorMessage != null) ...[
                          _SignalError(
                            message: controller.errorMessage!,
                            onRetry: controller.retrySignal,
                            onSettings: controller.openPermissions,
                            onDismiss: controller.clearError,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (expanded)
                          _ExpandedOverview(controller: controller)
                        else
                          _CompactOverview(controller: controller),
                        const SizedBox(height: 20),
                        _TuningSection(controller: controller),
                        const SizedBox(height: 20),
                        _SignalAuditSection(controller: controller),
                        const SizedBox(height: 20),
                        _FieldProtocolSection(controller: controller),
                        const SizedBox(height: 20),
                        const _Limitations(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExpandedOverview extends StatelessWidget {
  const _ExpandedOverview({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: _LivePanel(controller: controller, height: 480),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              _Measurements(controller: controller),
              const SizedBox(height: 20),
              _Actions(controller: controller),
              const SizedBox(height: 20),
              _History(controller: controller),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactOverview extends StatelessWidget {
  const _CompactOverview({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LivePanel(controller: controller, height: 390),
        const SizedBox(height: 16),
        _Measurements(controller: controller),
        const SizedBox(height: 16),
        _Actions(controller: controller),
        const SizedBox(height: 16),
        _History(controller: controller),
      ],
    );
  }
}

class _LivePanel extends StatelessWidget {
  const _LivePanel({required this.controller, required this.height});

  final AppController controller;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final result = controller.latestResult;
    final state = result?.state ?? PresenceState.warmingUp;
    final accent = switch (state) {
      PresenceState.warmingUp => scheme.primary,
      PresenceState.absent => scheme.secondary,
      PresenceState.present => scheme.tertiary,
    };
    final status = switch (state) {
      PresenceState.warmingUp => 'LISTENING',
      PresenceState.absent => 'AREA CLEAR',
      PresenceState.present => 'PRESENCE DETECTED',
    };
    final detail = switch (state) {
      PresenceState.warmingUp =>
        'Collecting ${controller.settings.windowSize} readings for the first window',
      PresenceState.absent => 'Variance is below the calibrated trigger',
      PresenceState.present => 'RSSI motion exceeded the trigger threshold',
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.58)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: LiveRadar(
              state: state,
              isMonitoring: controller.isMonitoring,
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: _StatusTag(
              icon: controller.isMonitoring
                  ? Icons.wifi_tethering
                  : Icons.portable_wifi_off,
              label: controller.isMonitoring ? 'Live WiFi' : 'Signal paused',
              color: accent,
            ),
          ),
          Positioned(
            top: 18,
            right: 18,
            child: Text(
              result == null ? '-- dBm' : '${result.sample.rssi} dBm',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    status,
                    key: ValueKey(status),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Measurements extends StatelessWidget {
  const _Measurements({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final result = controller.latestResult;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Live evidence', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 16,
            children: [
              _Metric(
                label: 'RSSI',
                value: result == null ? '--' : '${result.sample.rssi}',
                unit: 'dBm',
              ),
              _Metric(
                label: 'Variance',
                value: result?.variance?.toStringAsFixed(2) ?? '--',
                unit: 'dBm²',
              ),
              _Metric(
                label: 'Trigger',
                value: controller.threshold.toStringAsFixed(2),
                unit: 'variance',
              ),
              _Metric(
                label: 'Sample rate',
                value: controller.samplesPerSecond.toStringAsFixed(1),
                unit: '/ sec',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            result == null
                ? 'Waiting for the first connected-network reading.'
                : 'Updated ${_clock(result.sample.timestamp)} · ${controller.permissionLabel}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.unit});

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 128,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 3),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Capture controls',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          if (controller.isCalibrating) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Keep the room empty · ${controller.calibrationRemaining.inSeconds}s',
                  ),
                ),
                TextButton(
                  onPressed: controller.cancelCalibration,
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: controller.calibrationProgress),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: controller.isCalibrating
                    ? null
                    : controller.startCalibration,
                icon: const Icon(Icons.tune),
                label: const Text('Calibrate empty room'),
              ),
              FilledButton.tonalIcon(
                onPressed: controller.isLogOperationBusy
                    ? null
                    : controller.toggleLogging,
                icon: Icon(
                  controller.isLogging
                      ? Icons.stop_circle_outlined
                      : Icons.fiber_manual_record,
                ),
                label: Text(
                  controller.isLogging ? 'Stop logging' : 'Start logging',
                ),
              ),
              OutlinedButton.icon(
                onPressed: controller.isLogOperationBusy
                    ? null
                    : () async {
                        final message = await controller.exportLatestLog();
                        if (message != null && context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(message)));
                        }
                      },
                icon: const Icon(Icons.ios_share),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          if (controller.calibration != null) ...[
            const SizedBox(height: 14),
            Text(
              'Baseline ${controller.calibration!.baselineVariance.toStringAsFixed(3)} from '
              '${controller.calibration!.sampleCount} samples · calibrated '
              '${_dateTime(controller.calibration!.calibratedAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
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
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent RSSI trace',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                'coral marks presence',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SignalTrace(results: controller.history),
        ],
      ),
    );
  }
}

class _TuningSection extends StatelessWidget {
  const _TuningSection({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Detector tuning',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Changes apply immediately and are saved on this phone.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          _LabeledSlider(
            label: 'Spirit sensitivity',
            valueLabel:
                '${controller.sensitivity.round()}% · ${controller.settings.thresholdMultiplier.toStringAsFixed(1)}× baseline',
            help: 'Higher sensitivity lowers the variance required to trigger.',
            value: controller.sensitivity,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: controller.setSensitivity,
          ),
          const SizedBox(height: 18),
          _LabeledSlider(
            label: 'Rolling window',
            valueLabel: '${controller.settings.windowSize} samples',
            help: 'Longer windows are steadier but react more slowly.',
            value: controller.settings.windowSize.toDouble(),
            min: 5,
            max: 60,
            divisions: 55,
            onChanged: controller.setWindowSize,
          ),
          const SizedBox(height: 18),
          _LabeledSlider(
            label: 'Presence hold',
            valueLabel: '${controller.settings.holdSeconds} seconds',
            help: 'Keeps PRESENT active after the last strong motion window.',
            value: controller.settings.holdSeconds.toDouble(),
            min: 0,
            max: 20,
            divisions: 20,
            onChanged: controller.setHoldSeconds,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sound and vibration alerts'),
            subtitle: const Text(
              'Alert once when the detector changes to PRESENT.',
            ),
            value: controller.settings.alertsEnabled,
            onChanged: controller.setAlertsEnabled,
          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleSmall),
            ),
            Text(valueLabel, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
        Text(help, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SignalAuditSection extends StatelessWidget {
  const _SignalAuditSection({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final audit = controller.latestAudit;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Two-minute signal audit',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Keep the phone still. This records delivered samples and how often the reported RSSI value changes.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (controller.isAuditing) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${controller.auditRemaining.inSeconds}s remaining',
                  ),
                ),
                TextButton(
                  onPressed: controller.cancelAudit,
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: controller.auditProgress),
          ] else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: controller.isMonitoring
                    ? controller.startAudit
                    : null,
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Run two-minute audit'),
              ),
            ),
          if (audit != null) ...[
            const SizedBox(height: 18),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                _AuditValue(
                  value: audit.samplesPerSecond.toStringAsFixed(2),
                  label: 'delivered samples / sec',
                ),
                _AuditValue(
                  value: audit.changedReadingsPerSecond.toStringAsFixed(2),
                  label: 'changed readings / sec',
                ),
                _AuditValue(
                  value: '${audit.sampleCount}',
                  label: 'total samples',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Measured ${_dateTime(audit.startedAt)}. An unchanged value can be either a repeated Android reading or a genuinely stable signal, so both rates are reported.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _AuditValue extends StatelessWidget {
  const _AuditValue({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FieldProtocolSection extends StatelessWidget {
  const _FieldProtocolSection({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Field protocol',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Run each scenario three times. Record what the app actually did, not what was expected.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          for (final scenario in fieldScenarios)
            _ScenarioTile(controller: controller, scenario: scenario),
        ],
      ),
    );
  }
}

class _ScenarioTile extends StatelessWidget {
  const _ScenarioTile({required this.controller, required this.scenario});

  final AppController controller;
  final FieldScenario scenario;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: const Icon(Icons.fact_check_outlined),
      title: Text(scenario.title),
      subtitle: Text('Expected: ${scenario.expected}'),
      childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(scenario.instructions),
        ),
        const SizedBox(height: 16),
        for (var run = 0; run < 3; run += 1) ...[
          DropdownButtonFormField<TrialOutcome>(
            key: ValueKey(
              '${scenario.id}-$run-${controller.fieldTrials.outcome(scenario.id, run).name}',
            ),
            initialValue: controller.fieldTrials.outcome(scenario.id, run),
            decoration: InputDecoration(labelText: 'Run ${run + 1} result'),
            items: TrialOutcome.values
                .map(
                  (outcome) => DropdownMenuItem(
                    value: outcome,
                    child: Text(_outcomeLabel(outcome)),
                  ),
                )
                .toList(),
            onChanged: (outcome) {
              if (outcome != null) {
                controller.setTrialOutcome(scenario.id, run, outcome);
              }
            },
          ),
          if (run < 2) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Limitations extends StatelessWidget {
  const _Limitations();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Panel(
      color: scheme.tertiaryContainer.withValues(alpha: 0.34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: scheme.onSurface),
              const SizedBox(width: 10),
              Text(
                'Known limits',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'A still person may not be detected. Motion away from the phone-router path can be weak. Android devices expose RSSI at different rates, and environmental WiFi changes can cause false positives.',
          ),
        ],
      ),
    );
  }
}

class _SignalError extends StatelessWidget {
  const _SignalError({
    required this.message,
    required this.onRetry,
    required this.onSettings,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSettings;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.wifi_off, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WiFi signal unavailable',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: onRetry,
                        child: const Text('Retry'),
                      ),
                      TextButton(
                        onPressed: onSettings,
                        child: const Text('Android settings'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dismiss error',
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: color ?? scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

String _outcomeLabel(TrialOutcome outcome) => switch (outcome) {
  TrialOutcome.pending => 'Not run yet',
  TrialOutcome.detected => 'PRESENT detected',
  TrialOutcome.notDetected => 'Stayed ABSENT',
  TrialOutcome.inconclusive => 'Inconclusive',
};

String _clock(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.hour)}:${_two(local.minute)}:${_two(local.second)}';
}

String _dateTime(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)} ${_clock(local)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
