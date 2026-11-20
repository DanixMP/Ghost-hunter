enum TrialOutcome { pending, detected, notDetected, inconclusive }

class FieldScenario {
  const FieldScenario({
    required this.id,
    required this.title,
    required this.instructions,
    required this.expected,
  });

  final String id;
  final String title;
  final String instructions;
  final String expected;
}

const fieldScenarios = <FieldScenario>[
  FieldScenario(
    id: 'empty_room',
    title: 'Empty room',
    instructions: 'Leave the connected phone still on a table.',
    expected: 'ABSENT',
  ),
  FieldScenario(
    id: 'cross_path',
    title: 'Cross the signal path',
    instructions: 'Walk between the phone and router or hotspot.',
    expected: 'PRESENT',
  ),
  FieldScenario(
    id: 'far_corner',
    title: 'Walk in a far corner',
    instructions: 'Move away from the phone-router line.',
    expected: 'Weak or no detection',
  ),
  FieldScenario(
    id: 'sit_still',
    title: 'Sit still',
    instructions: 'Remain motionless near the monitored area.',
    expected: 'Likely missed',
  ),
  FieldScenario(
    id: 'two_phones',
    title: 'Two-phone hotspot',
    instructions: 'Use phone A as hotspot and cross the path to phone B.',
    expected: 'PRESENT',
  ),
];

class FieldTrialResults {
  FieldTrialResults([Map<String, List<TrialOutcome>>? values])
    : values = {
        for (final scenario in fieldScenarios)
          scenario.id: List<TrialOutcome>.of(
            values?[scenario.id] ??
                const [
                  TrialOutcome.pending,
                  TrialOutcome.pending,
                  TrialOutcome.pending,
                ],
          ),
      };

  final Map<String, List<TrialOutcome>> values;

  TrialOutcome outcome(String scenarioId, int runIndex) {
    return values[scenarioId]![runIndex];
  }

  void setOutcome(String scenarioId, int runIndex, TrialOutcome outcome) {
    values[scenarioId]![runIndex] = outcome;
  }

  Map<String, Object> toJson() => {
    for (final entry in values.entries)
      entry.key: entry.value.map((outcome) => outcome.name).toList(),
  };

  factory FieldTrialResults.fromJson(Map<String, Object?> json) {
    final values = <String, List<TrialOutcome>>{};
    for (final scenario in fieldScenarios) {
      final rawValues = json[scenario.id];
      if (rawValues is! List) {
        continue;
      }
      final outcomes = rawValues
          .take(3)
          .map(
            (value) => TrialOutcome.values.firstWhere(
              (outcome) => outcome.name == value,
              orElse: () => TrialOutcome.pending,
            ),
          )
          .toList();
      while (outcomes.length < 3) {
        outcomes.add(TrialOutcome.pending);
      }
      values[scenario.id] = outcomes;
    }
    return FieldTrialResults(values);
  }
}
