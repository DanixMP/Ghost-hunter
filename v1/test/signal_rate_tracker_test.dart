import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/signal/signal_rate_tracker.dart';

void main() {
  test('reports observed sample frequency inside the rolling window', () {
    final tracker = SignalRateTracker(window: const Duration(seconds: 10));
    final start = DateTime.utc(2026);

    tracker.add(start);
    tracker.add(start.add(const Duration(milliseconds: 500)));
    tracker.add(start.add(const Duration(seconds: 1)));

    expect(tracker.samplesPerSecond, 2);
  });
}
