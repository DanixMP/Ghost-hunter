enum GhostHunterVisualTheme { educational, fieldTool, cinematic }

extension GhostHunterVisualThemeLabel on GhostHunterVisualTheme {
  String get label => switch (this) {
    GhostHunterVisualTheme.educational => 'Educational',
    GhostHunterVisualTheme.fieldTool => 'Paranormal Field Tool',
    GhostHunterVisualTheme.cinematic => 'Cinematic Ghost Hunt',
  };

  String get description => switch (this) {
    GhostHunterVisualTheme.educational =>
      'Clear explanations and visible detector reasoning.',
    GhostHunterVisualTheme.fieldTool =>
      'A rugged, dark-first instrument for active field work.',
    GhostHunterVisualTheme.cinematic =>
      'A dramatic, atmospheric hunt without hiding evidence.',
  };
}

class AppSettings {
  const AppSettings({
    this.windowSize = 10,
    this.thresholdMultiplier = 4,
    this.holdSeconds = 5,
    this.alertsEnabled = true,
    this.visualTheme = GhostHunterVisualTheme.educational,
  });

  final int windowSize;
  final double thresholdMultiplier;
  final int holdSeconds;
  final bool alertsEnabled;
  final GhostHunterVisualTheme visualTheme;

  AppSettings copyWith({
    int? windowSize,
    double? thresholdMultiplier,
    int? holdSeconds,
    bool? alertsEnabled,
    GhostHunterVisualTheme? visualTheme,
  }) {
    return AppSettings(
      windowSize: windowSize ?? this.windowSize,
      thresholdMultiplier: thresholdMultiplier ?? this.thresholdMultiplier,
      holdSeconds: holdSeconds ?? this.holdSeconds,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      visualTheme: visualTheme ?? this.visualTheme,
    );
  }

  Map<String, Object> toJson() => {
    'windowSize': windowSize,
    'thresholdMultiplier': thresholdMultiplier,
    'holdSeconds': holdSeconds,
    'alertsEnabled': alertsEnabled,
    'visualTheme': visualTheme.name,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final windowSize = (json['windowSize'] as num?)?.toInt() ?? 10;
    final multiplier = (json['thresholdMultiplier'] as num?)?.toDouble() ?? 4;
    final holdSeconds = (json['holdSeconds'] as num?)?.toInt() ?? 5;
    final storedTheme = json['visualTheme'];
    final visualTheme = GhostHunterVisualTheme.values.firstWhere(
      (theme) => theme.name == storedTheme,
      orElse: () => GhostHunterVisualTheme.educational,
    );
    return AppSettings(
      windowSize: windowSize.clamp(5, 60),
      thresholdMultiplier: multiplier.clamp(2, 8),
      holdSeconds: holdSeconds.clamp(0, 20),
      alertsEnabled: json['alertsEnabled'] as bool? ?? true,
      visualTheme: visualTheme,
    );
  }
}
