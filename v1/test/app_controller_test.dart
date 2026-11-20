import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/app/app_controller.dart';
import 'package:ghost_hunter/logging/csv_logger.dart';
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
