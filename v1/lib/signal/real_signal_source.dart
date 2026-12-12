import 'dart:async';

import 'package:wifi_iot/wifi_iot.dart';

import 'signal_sample.dart';
import 'signal_source.dart';

class RealSignalSource implements SignalSource {
  RealSignalSource({this.pollInterval = const Duration(milliseconds: 500)});

  final Duration pollInterval;
  final StreamController<SignalSample> _controller =
      StreamController<SignalSample>.broadcast();

  Timer? _timer;
  bool _reading = false;
  bool _disposed = false;

  @override
  Stream<SignalSample> get samples => _controller.stream;

  @override
  bool get isRunning => _timer != null;

  @override
  Future<void> start() async {
    if (isRunning || _disposed) {
      return;
    }
    await _readSignal();
    if (_disposed || _controller.isClosed) {
      return;
    }
    _timer = Timer.periodic(pollInterval, (_) => _readSignal());
  }

  Future<void> _readSignal() async {
    if (_reading || _controller.isClosed) {
      return;
    }
    _reading = true;
    try {
      final rssi = await WiFiForIoTPlugin.getCurrentSignalStrength();
      if (rssi == null || rssi >= 0 || rssi < -127) {
        throw StateError('No valid connected WiFi RSSI is available.');
      }
      if (!_controller.isClosed) {
        _controller.add(
          SignalSample(
            timestamp: DateTime.now(),
            rssi: rssi,
            source: 'android_wifi',
          ),
        );
      }
    } catch (error, stackTrace) {
      if (!_controller.isClosed) {
        _controller.addError(error, stackTrace);
      }
    } finally {
      _reading = false;
    }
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

SignalSource createSignalSource() => RealSignalSource();
