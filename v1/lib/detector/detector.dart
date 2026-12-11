import 'dart:collection';

import '../signal/signal_sample.dart';

enum PresenceState { warmingUp, absent, present }

class DetectorConfig {
  const DetectorConfig({
    this.windowSize = 10,
    this.threshold = 1.0,
    this.hysteresisRatio = 0.6,
    this.presenceHold = const Duration(seconds: 5),
  }) : assert(windowSize >= 2),
       assert(threshold > 0),
       assert(hysteresisRatio > 0 && hysteresisRatio < 1);

  final int windowSize;
  final double threshold;
  final double hysteresisRatio;
  final Duration presenceHold;

  double get offThreshold => threshold * hysteresisRatio;

  DetectorConfig copyWith({
    int? windowSize,
    double? threshold,
    double? hysteresisRatio,
    Duration? presenceHold,
  }) {
    return DetectorConfig(
      windowSize: windowSize ?? this.windowSize,
      threshold: threshold ?? this.threshold,
      hysteresisRatio: hysteresisRatio ?? this.hysteresisRatio,
      presenceHold: presenceHold ?? this.presenceHold,
    );
  }
}

class DetectorResult {
  const DetectorResult({
    required this.sample,
    required this.state,
    required this.variance,
    required this.threshold,
    required this.offThreshold,
    required this.windowSize,
    required this.filledSamples,
    required this.stateChanged,
  });

  final SignalSample sample;
  final PresenceState state;
  final double? variance;
  final double threshold;
  final double offThreshold;
  final int windowSize;
  final int filledSamples;
  final bool stateChanged;

  double get windowFill => filledSamples / windowSize;
  bool get isPresent => state == PresenceState.present;
}

class Detector {
  Detector(this.config);

  DetectorConfig config;
  final Queue<int> _window = Queue<int>();
  PresenceState _state = PresenceState.warmingUp;
  DateTime? _lastMotionAt;

  PresenceState get state => _state;

  DetectorResult addSample(SignalSample sample) {
    _window.addLast(sample.rssi);
    while (_window.length > config.windowSize) {
      _window.removeFirst();
    }

    final previousState = _state;
    double? variance;
    if (_window.length == config.windowSize) {
      variance = _populationVariance(_window);
      if (_state == PresenceState.warmingUp) {
        _state = PresenceState.absent;
      }

      if (variance >= config.threshold) {
        _lastMotionAt = sample.timestamp;
        _state = PresenceState.present;
      } else if (_state == PresenceState.present &&
          variance < config.offThreshold &&
          _holdHasElapsed(sample.timestamp)) {
        _state = PresenceState.absent;
      }
    }

    return DetectorResult(
      sample: sample,
      state: _state,
      variance: variance,
      threshold: config.threshold,
      offThreshold: config.offThreshold,
      windowSize: config.windowSize,
      filledSamples: _window.length,
      stateChanged: previousState != _state,
    );
  }

  void updateConfig(DetectorConfig nextConfig) {
    final windowChanged = nextConfig.windowSize != config.windowSize;
    config = nextConfig;
    if (windowChanged) {
      reset();
    }
  }

  void reset() {
    _window.clear();
    _state = PresenceState.warmingUp;
    _lastMotionAt = null;
  }

  bool _holdHasElapsed(DateTime now) {
    final lastMotionAt = _lastMotionAt;
    return lastMotionAt == null ||
        now.difference(lastMotionAt) >= config.presenceHold;
  }

  static double _populationVariance(Iterable<int> values) {
    var count = 0;
    var mean = 0.0;
    var sumSquaredDelta = 0.0;
    for (final value in values) {
      count += 1;
      final delta = value - mean;
      mean += delta / count;
      final nextDelta = value - mean;
      sumSquaredDelta += delta * nextDelta;
    }
    return count == 0 ? 0 : sumSquaredDelta / count;
  }
}
