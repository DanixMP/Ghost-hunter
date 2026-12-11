import 'dart:async';
import 'dart:math';

import 'signal_sample.dart';
import 'signal_source.dart';

/// Synthetic RSSI stream for the web build.
///
/// Browsers cannot read the connected network's signal strength, so Ghost
/// Hunter replays a believable signal instead: a quiet baseline that is
/// broken by periodic "somebody walked past" bursts. The detector math is
/// unchanged, which keeps the browser build useful for demos and UI work.
class DemoSignalSource implements SignalSource {
  DemoSignalSource({this.pollInterval = const Duration(milliseconds: 500)});

  final Duration pollInterval;
  final StreamController<SignalSample> _controller =
      StreamController<SignalSample>.broadcast();
  final Random _random = Random();

  Timer? _timer;
  bool _disposed = false;
  int _value = -57;
  int _ticksUntilBurst = 30;
  int _burstTicks = 0;

  @override
  Stream<SignalSample> get samples => _controller.stream;

  @override
  bool get isRunning => _timer != null;

  @override
  Future<void> start() async {
    if (isRunning || _disposed) {
      return;
    }
    _emit();
    if (_disposed || _controller.isClosed) {
      return;
    }
    _timer = Timer.periodic(pollInterval, (_) => _emit());
  }

  void _emit() {
    if (_controller.isClosed) {
      return;
    }
    _controller.add(
      SignalSample(
        timestamp: DateTime.now(),
        rssi: _nextValue(),
        source: 'demo_wifi',
      ),
    );
  }

  int _nextValue() {
    if (_burstTicks > 0) {
      _burstTicks -= 1;
      _value += _random.nextInt(9) - 4;
    } else {
      _ticksUntilBurst -= 1;
      if (_ticksUntilBurst <= 0) {
        _burstTicks = 8 + _random.nextInt(8);
        _ticksUntilBurst = 24 + _random.nextInt(20);
      }
      if (_random.nextInt(100) < 20) {
        _value += _random.nextBool() ? 1 : -1;
      }
    }

    // Pull the synthetic signal back toward its router baseline.
    if (_value < -63) {
      _value += 1;
    } else if (_value > -51) {
      _value -= 1;
    }
    _value = _value.clamp(-80, -35);
    return _value;
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await stop();
    await _controller.close();
  }
}

SignalSource createSignalSource() => DemoSignalSource();
