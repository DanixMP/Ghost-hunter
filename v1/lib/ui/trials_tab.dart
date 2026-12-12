import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../models/field_trial.dart';
import 'widgets/app_panel.dart';
import 'widgets/capture_progress.dart';
import 'widgets/expansion_chevron.dart';
import 'widgets/formatters.dart';
import 'widgets/themed_action_button.dart';

class TrialsTab extends StatelessWidget {
  const TrialsTab({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return TabPageFrame(
      storageKey: 'trials-tab',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'Trials',
            description:
                'Record repeatable tests and check how often signal readings change.',
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final ledger = _FieldProtocolSection(controller: controller);
              final audit = _SignalAuditSection(controller: controller);
              if (constraints.maxWidth >= 824) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: ledger),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          audit,
                          const SizedBox(height: 20),
                          const _Limitations(),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ledger,
                  const SizedBox(height: 16),
                  audit,
                  const SizedBox(height: 16),
                  const _Limitations(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SignalAuditSection extends StatelessWidget {
  const _SignalAuditSection({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final audit = controller.latestAudit;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Two-minute signal audit', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text(
            kIsWeb
                ? 'Compare the delivery rate and the rate of RSSI changes in the simulated feed.'
                : 'Keep the phone still. Compare app polling speed with how often Android reports a different RSSI value.',
          ),
          const SizedBox(height: 16),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            curve: Curves.easeOutCubic,
            child: controller.isAuditing
                ? CaptureProgress(
                    label: 'Auditing signal',
                    remaining: controller.auditRemaining,
                    progress: controller.auditProgress,
                    onCancel: controller.cancelAudit,
                  )
                : Align(
                    alignment: Alignment.centerLeft,
                    child: ThemedActionButton(
                      onPressed:
                          controller.isMonitoring && !controller.isSignalStale
                          ? controller.startAudit
                          : null,
                      icon: CupertinoIcons.timer,
                      label: 'Run two-minute audit',
                      variant: ThemedActionVariant.secondary,
                    ),
                  ),
          ),
          if (audit != null) ...[
            const Divider(height: 28),
            Semantics(
              liveRegion: true,
              child: Text(
                'Last audit · ${formatDateTime(audit.startedAt)}',
                style: muted,
              ),
            ),
            const SizedBox(height: 10),
            _AuditValue(
              value: audit.samplesPerSecond.toStringAsFixed(2),
              label: 'Delivered samples / s',
            ),
            _AuditValue(
              value: audit.changedReadingsPerSecond.toStringAsFixed(2),
              label: 'Changed readings / s',
            ),
            _AuditValue(value: '${audit.sampleCount}', label: 'Total samples'),
            if (!kIsWeb) ...[
              const SizedBox(height: 8),
              Text(
                'Repeated values may reflect stable signal or repeated Android readings.',
                style: muted,
              ),
            ],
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 10,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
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
    final theme = Theme.of(context);
    final results = controller.fieldTrials;
    final totalRuns = results.values.values.fold<int>(
      0,
      (total, runs) => total + runs.length,
    );
    final completed = results.values.values
        .expand((runs) => runs)
        .where((outcome) => outcome != TrialOutcome.pending)
        .length;
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  runSpacing: 3,
                  children: [
                    Text('Field protocol', style: theme.textTheme.titleLarge),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        '$completed of $totalRuns recorded',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Run each scenario three times and record the detector’s result.',
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: completed / totalRuns,
                  semanticsLabel: 'Field protocol completion',
                ),
              ],
            ),
          ),
          for (final scenario in fieldScenarios) ...[
            const Divider(height: 1),
            _ScenarioTile(controller: controller, scenario: scenario),
          ],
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
    final theme = Theme.of(context);
    final outcomes = controller.fieldTrials.values[scenario.id]!;
    final completed = outcomes
        .where((outcome) => outcome != TrialOutcome.pending)
        .length;
    return ExpansionTile(
      key: PageStorageKey(scenario.id),
      shape: const Border(),
      collapsedShape: const Border(),
      expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      title: Text(scenario.title),
      trailing: const ExpansionChevron(),
      subtitle: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        runSpacing: 2,
        children: [
          Text(
            'Expected: ${scenario.expected}',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            '$completed / ${outcomes.length} runs',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
      childrenPadding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(scenario.instructions),
        ),
        const SizedBox(height: 16),
        for (var run = 0; run < outcomes.length; run += 1) ...[
          DropdownButtonFormField<TrialOutcome>(
            key: ValueKey('$run-${outcomes[run].name}'),
            initialValue: outcomes[run],
            isExpanded: true,
            icon: const Icon(CupertinoIcons.chevron_down, size: 16),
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
          if (run < outcomes.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Limitations extends StatelessWidget {
  const _Limitations();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Known limits', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'A still person may go undetected. Motion away from the phone–router path can produce a weak signal. Wi-Fi changes can trigger false positives, and reading rates vary by device.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

String _outcomeLabel(TrialOutcome outcome) => switch (outcome) {
  TrialOutcome.pending => 'Not run yet',
  TrialOutcome.detected => 'PRESENT detected',
  TrialOutcome.notDetected => 'Stayed ABSENT',
  TrialOutcome.inconclusive => 'Inconclusive',
};
