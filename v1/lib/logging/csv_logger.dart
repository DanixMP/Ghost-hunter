import '../detector/detector.dart';
import '../models/field_trial.dart';
import 'log_store.dart';

class LogSessionMetadata {
  const LogSessionMetadata({
    required this.windowSize,
    required this.holdSeconds,
    required this.thresholdMultiplier,
    required this.baselineVariance,
    required this.calibratedAt,
  });

  final int windowSize;
  final int holdSeconds;
  final double thresholdMultiplier;
  final double? baselineVariance;
  final DateTime? calibratedAt;
}

class CsvLogger {
  LogDocument? _activeFile;
  LogDocument? _latestFile;
  LogSessionMetadata? _metadata;

  bool get isLogging => _activeFile != null;

  LogDocument? get latestFile => _latestFile;

  Future<void> initialize() async {
    try {
      _latestFile = await findLatestLog();
    } on Object {
      _latestFile = null;
    }
  }

  Future<LogDocument> start(LogSessionMetadata metadata) async {
    final active = _activeFile;
    if (active != null) {
      return active;
    }
    final now = DateTime.now().toUtc();
    final stamp = now.toIso8601String().replaceAll(':', '-');
    final document = await openLog(
      'ghost_hunter_$stamp.csv',
      'timestamp,rssi,variance,on_threshold,off_threshold,state,window_fill,source,'
          'window_size,hold_seconds,threshold_multiplier,baseline_variance,calibrated_at',
    );
    _activeFile = document;
    _latestFile = document;
    _metadata = metadata;
    return document;
  }

  void write(DetectorResult result) {
    final document = _activeFile;
    final metadata = _metadata;
    if (document == null || metadata == null) {
      return;
    }
    appendLogLine(
      document,
      [
        result.sample.timestamp.toUtc().toIso8601String(),
        result.sample.rssi,
        result.variance?.toStringAsFixed(4) ?? '',
        result.threshold.toStringAsFixed(4),
        result.offThreshold.toStringAsFixed(4),
        result.state.name,
        result.windowFill.toStringAsFixed(3),
        _escape(result.sample.source),
        metadata.windowSize,
        metadata.holdSeconds,
        metadata.thresholdMultiplier.toStringAsFixed(2),
        metadata.baselineVariance?.toStringAsFixed(4) ?? '',
        metadata.calibratedAt?.toUtc().toIso8601String() ?? '',
      ].join(','),
    );
  }

  Future<LogDocument?> stop() async {
    final document = _activeFile;
    _activeFile = null;
    _metadata = null;
    if (document != null) {
      await closeLog(document);
    }
    return document;
  }

  Future<LogDocument> writeFieldTrials(FieldTrialResults results) async {
    final buffer = StringBuffer('scenario,expected,run,outcome\n');
    for (final scenario in fieldScenarios) {
      for (var run = 0; run < 3; run += 1) {
        buffer.writeln(
          [
            _escape(scenario.title),
            _escape(scenario.expected),
            run + 1,
            results.outcome(scenario.id, run).name,
          ].join(','),
        );
      }
    }
    return writeLog('field_trial_results.csv', buffer.toString());
  }

  Future<void> dispose() async {
    await stop();
  }

  static String _escape(String value) {
    if (!value.contains(RegExp('[,"\n\r]'))) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }
}
