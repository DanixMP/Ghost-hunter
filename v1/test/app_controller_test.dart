import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/app/app_controller.dart';
import 'package:ghost_hunter/detector/detector.dart';
import 'package:ghost_hunter/logging/csv_logger.dart';
import 'package:ghost_hunter/models/app_settings.dart';
import 'package:ghost_hunter/persistence/app_preferences.dart';
import 'package:ghost_hunter/signal/fake_signal_source.dart';
import 'package:ghost_hunter/signal/signal_sample.dart';
import 'package:ghost_hunter/signal/signal_source.dart';

void main() {
  test('disposing during initialization cannot restart the source', () async {
    final source = _DelayedSignalSource();
    final controller = AppController(
      signalSource: source,
      preferences: AppPreferences.memory(),
      logger: _TestCsvLogger(),
      requestPermission: false,
    );

    final initialization = controller.initialize();
    await source.startCalled.future;
    controller.dispose();
    source.releaseStart();
    await initialization;

    expect(source.isRunning, isFalse);
  });

  test('pausing cancels timed runs and resumes with a fresh source', () async {
    final source = FakeSignalSource(
      const [-60, -60, -60],
      interval: const Duration(milliseconds: 10),
      loop: true,
    );
    final controller = AppController(
      signalSource: source,
      preferences: AppPreferences.memory(),
      logger: _TestCsvLogger(),
      requestPermission: false,
      auditDuration: const Duration(seconds: 5),
    );
    await controller.initialize();
    controller.startAudit();

    await controller.pause();
    expect(controller.isMonitoring, isFalse);
    expect(controller.isAuditing, isFalse);

    await controller.resume();
    expect(controller.isMonitoring, isTrue);
    controller.dispose();
  });

  test('visual theme persists through the existing settings store', () async {
    final preferences = AppPreferences.memory();
    final first = AppController(
      signalSource: FakeSignalSource(const [-60], loop: true),
      preferences: preferences,
      logger: _TestCsvLogger(),
      requestPermission: false,
    );
    await first.initialize();
    first.setVisualTheme(GhostHunterVisualTheme.cinematic);
    await Future<void>.delayed(Duration.zero);
    first.dispose();

    final second = AppController(
      signalSource: FakeSignalSource(const [-60], loop: true),
      preferences: preferences,
      logger: _TestCsvLogger(),
      requestPermission: false,
    );
    await second.initialize();

    expect(second.settings.visualTheme, GhostHunterVisualTheme.cinematic);
    expect(
      second.visualThemeListenable.value,
      GhostHunterVisualTheme.cinematic,
    );
    second.dispose();
  });

  test('a stale sample gap resets the detector decision window', () async {
    final source = _ManualSignalSource();
    final controller = AppController(
      signalSource: source,
      preferences: AppPreferences.memory(),
      logger: _TestCsvLogger(),
      requestPermission: false,
    );
    await controller.initialize();
    final start = DateTime.utc(2026);
    for (var index = 0; index < 10; index += 1) {
      source.emit(start.add(Duration(milliseconds: index * 500)), -60);
    }
    await Future<void>.delayed(Duration.zero);
    expect(controller.latestResult?.state, PresenceState.absent);

    source.emit(start.add(const Duration(seconds: 10)), -40);
    await Future<void>.delayed(Duration.zero);

    expect(controller.latestResult?.state, PresenceState.warmingUp);
    expect(controller.latestResult?.variance, isNull);
    controller.dispose();
  });
}

class _TestCsvLogger extends CsvLogger {
  @override
  Future<void> initialize() async {}
}

class _DelayedSignalSource implements SignalSource {
  final StreamController<SignalSample> _controller =
      StreamController<SignalSample>.broadcast();
  final Completer<void> _release = Completer<void>();
  final Completer<void> startCalled = Completer<void>();

  bool _disposed = false;
  bool _running = false;

  @override
  bool get isRunning => _running;

  @override
  Stream<SignalSample> get samples => _controller.stream;

  @override
  Future<void> start() async {
    if (!startCalled.isCompleted) {
      startCalled.complete();
    }
    await _release.future;
    if (_disposed) {
      return;
    }
    _running = true;
  }

  void releaseStart() {
    if (!_release.isCompleted) {
      _release.complete();
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _running = false;
    releaseStart();
    await _controller.close();
  }
}

class _ManualSignalSource implements SignalSource {
  final StreamController<SignalSample> _controller =
      StreamController<SignalSample>.broadcast();
  bool _running = false;

  @override
  bool get isRunning => _running;

  @override
  Stream<SignalSample> get samples => _controller.stream;

  void emit(DateTime timestamp, int rssi) {
    _controller.add(
      SignalSample(timestamp: timestamp, rssi: rssi, source: 'manual'),
    );
  }

  @override
  Future<void> start() async => _running = true;

  @override
  Future<void> stop() async => _running = false;

  @override
  Future<void> dispose() async {
    _running = false;
    await _controller.close();
  }
}
