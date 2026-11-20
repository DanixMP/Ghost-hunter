class AppSettings {
  const AppSettings({
    this.windowSize = 10,
    this.thresholdMultiplier = 4,
    this.holdSeconds = 5,
    this.alertsEnabled = true,
  });

  final int windowSize;
  final double thresholdMultiplier;
  final int holdSeconds;
  final bool alertsEnabled;

  AppSettings copyWith({
    int? windowSize,
    double? thresholdMultiplier,
    int? holdSeconds,
    bool? alertsEnabled,
  }) {
    return AppSettings(
      windowSize: windowSize ?? this.windowSize,
      thresholdMultiplier: thresholdMultiplier ?? this.thresholdMultiplier,
      holdSeconds: holdSeconds ?? this.holdSeconds,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
    );
  }

  Map<String, Object> toJson() => {
    'windowSize': windowSize,
    'thresholdMultiplier': thresholdMultiplier,
    'holdSeconds': holdSeconds,
    'alertsEnabled': alertsEnabled,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final windowSize = (json['windowSize'] as num?)?.toInt() ?? 10;
    final multiplier = (json['thresholdMultiplier'] as num?)?.toDouble() ?? 4;
    final holdSeconds = (json['holdSeconds'] as num?)?.toInt() ?? 5;
    return AppSettings(
      windowSize: windowSize.clamp(5, 60),
      thresholdMultiplier: multiplier.clamp(2, 8),
      holdSeconds: holdSeconds.clamp(0, 20),
      alertsEnabled: json['alertsEnabled'] as bool? ?? true,
    );
  }
}
