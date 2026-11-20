import 'dart:math' as math;

class CalibrationProfile {
  const CalibrationProfile({
    required this.baselineVariance,
    required this.calibratedAt,
    required this.sampleCount,
  });

  final double baselineVariance;
  final DateTime calibratedAt;
  final int sampleCount;

  double thresholdFor(double multiplier, {double minimum = 0.25}) {
    if (multiplier <= 0) {
      throw ArgumentError.value(multiplier, 'multiplier', 'must be positive');
    }
    return math.max(baselineVariance * multiplier, minimum);
  }
}

class Calibration {
  const Calibration._();

  static CalibrationProfile fromSamples(
    Iterable<int> samples, {
    DateTime? calibratedAt,
  }) {
    final values = samples.toList(growable: false);
    if (values.length < 2) {
      throw ArgumentError.value(
        values.length,
        'samples',
        'at least two samples are required',
      );
    }

    var mean = 0.0;
    var sumSquaredDelta = 0.0;
    for (var index = 0; index < values.length; index += 1) {
      final count = index + 1;
      final delta = values[index] - mean;
      mean += delta / count;
      final nextDelta = values[index] - mean;
      sumSquaredDelta += delta * nextDelta;
    }

    return CalibrationProfile(
      baselineVariance: sumSquaredDelta / values.length,
      calibratedAt: calibratedAt ?? DateTime.now(),
      sampleCount: values.length,
    );
  }

  static CalibrationProfile fromRollingWindows(
    Iterable<int> samples, {
    required int windowSize,
    DateTime? calibratedAt,
  }) {
    final values = samples.toList(growable: false);
    if (windowSize < 2) {
      throw ArgumentError.value(windowSize, 'windowSize', 'must be at least 2');
    }
    if (values.length < windowSize) {
      throw ArgumentError.value(
        values.length,
        'samples',
        'must fill at least one rolling window',
      );
    }

    var varianceTotal = 0.0;
    var windowCount = 0;
    for (var end = windowSize; end <= values.length; end += 1) {
      varianceTotal += _populationVariance(
        values.getRange(end - windowSize, end),
      );
      windowCount += 1;
    }
    return CalibrationProfile(
      baselineVariance: varianceTotal / windowCount,
      calibratedAt: calibratedAt ?? DateTime.now(),
      sampleCount: values.length,
    );
  }

  static double _populationVariance(Iterable<int> values) {
    var count = 0;
    var mean = 0.0;
    var sumSquaredDelta = 0.0;
    for (final value in values) {
      count += 1;
      final delta = value - mean;
      mean += delta / count;
      sumSquaredDelta += delta * (value - mean);
    }
    return sumSquaredDelta / count;
  }
}
