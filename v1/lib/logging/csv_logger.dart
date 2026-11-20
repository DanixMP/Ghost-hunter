import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../detector/detector.dart';
import '../models/field_trial.dart';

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
  IOSink? _sink;
  File? _activeFile;
  File? _latestFile;
  LogSessionMetadata? _metadata;

  bool get isLogging => _sink != null;

  File? get latestFile => _latestFile;

  Future<void> initialize() async {
    final directory = await _logsDirectory(create: false);
    if (!await directory.exists()) {
      return;
    }
    final logs = await directory
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.csv'))
        .cast<File>()
        .where((file) => file.path.contains('ghost_hunter_'))
        .toList();
    logs.sort((left, right) => left.path.compareTo(right.path));
    if (logs.isNotEmpty) {
      _latestFile = logs.last;
    }
  }

  Future<File> start(LogSessionMetadata metadata) async {
    if (_activeFile != null) {
      return _activeFile!;
    }
    final directory = await _logsDirectory();
    final now = DateTime.now().toUtc();
    final stamp = now.toIso8601String().replaceAll(':', '-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}ghost_hunter_$stamp.csv',
    );
    final sink = file.openWrite();
    sink.writeln(
      'timestamp,rssi,variance,on_threshold,off_threshold,state,window_fill,source,'
      'window_size,hold_seconds,threshold_multiplier,baseline_variance,calibrated_at',
    );
    _activeFile = file;
    _latestFile = file;
    _sink = sink;
    _metadata = metadata;
    return file;
  }

  void write(DetectorResult result) {
    final sink = _sink;
    final metadata = _metadata;
    if (sink == null || metadata == null) {
      return;
    }
    sink.writeln(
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

  Future<File?> stop() async {
    final sink = _sink;
    final file = _activeFile;
    _sink = null;
    _activeFile = null;
    _metadata = null;
    if (sink != null) {
      await sink.flush();
      await sink.close();
    }
    return file;
  }

  Future<File> writeFieldTrials(FieldTrialResults results) async {
    final directory = await _logsDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}field_trial_results.csv',
    );
    final sink = file.openWrite();
    sink.writeln('scenario,expected,run,outcome');
    for (final scenario in fieldScenarios) {
      for (var run = 0; run < 3; run += 1) {
        sink.writeln(
          [
            _escape(scenario.title),
            _escape(scenario.expected),
            run + 1,
            results.outcome(scenario.id, run).name,
          ].join(','),
        );
      }
    }
    await sink.flush();
    await sink.close();
    return file;
  }

  Future<void> dispose() async {
    await stop();
  }

  Future<Directory> _logsDirectory({bool create = true}) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}${Platform.pathSeparator}logs');
    if (create) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static String _escape(String value) {
    if (!value.contains(RegExp('[,"\n\r]'))) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }
}
