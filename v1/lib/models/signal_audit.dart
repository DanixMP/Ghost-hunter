class SignalAuditSummary {
  const SignalAuditSummary({
    required this.startedAt,
    required this.duration,
    required this.sampleCount,
    required this.changedReadingCount,
  });

  final DateTime startedAt;
  final Duration duration;
  final int sampleCount;
  final int changedReadingCount;

  double get samplesPerSecond => duration.inMilliseconds == 0
      ? 0
      : sampleCount / (duration.inMilliseconds / 1000);

  double get changedReadingsPerSecond => duration.inMilliseconds == 0
      ? 0
      : changedReadingCount / (duration.inMilliseconds / 1000);

  Map<String, Object> toJson() => {
    'startedAt': startedAt.toIso8601String(),
    'durationMs': duration.inMilliseconds,
    'sampleCount': sampleCount,
    'changedReadingCount': changedReadingCount,
  };

  factory SignalAuditSummary.fromJson(Map<String, Object?> json) {
    return SignalAuditSummary(
      startedAt: DateTime.parse(json['startedAt']! as String),
      duration: Duration(milliseconds: (json['durationMs']! as num).toInt()),
      sampleCount: (json['sampleCount']! as num).toInt(),
      changedReadingCount: (json['changedReadingCount']! as num).toInt(),
    );
  }
}
