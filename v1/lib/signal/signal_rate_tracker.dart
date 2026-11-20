import 'dart:collection';

class SignalRateTracker {
  SignalRateTracker({this.window = const Duration(seconds: 10)});

  final Duration window;
  final Queue<DateTime> _timestamps = Queue<DateTime>();

  void add(DateTime timestamp) {
    _timestamps.addLast(timestamp);
    final cutoff = timestamp.subtract(window);
    while (_timestamps.isNotEmpty && _timestamps.first.isBefore(cutoff)) {
      _timestamps.removeFirst();
    }
  }

  double get samplesPerSecond {
    if (_timestamps.length < 2) {
      return 0;
    }
    final span = _timestamps.last.difference(_timestamps.first).inMilliseconds;
    return span <= 0 ? 0 : (_timestamps.length - 1) / (span / 1000);
  }

  void reset() => _timestamps.clear();
}
