import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/detector/detector.dart';
import 'package:ghost_hunter/signal/signal_sample.dart';

void main() {
  group('Detector', () {
    test('flat signal becomes absent after the rolling window fills', () {
      final detector = Detector(
        const DetectorConfig(windowSize: 4, threshold: 2),
      );
      final start = DateTime.utc(2026);

      DetectorResult? result;
      for (var index = 0; index < 4; index += 1) {
        result = detector.addSample(_sample(start, index, -60));
      }

      expect(result!.state, PresenceState.absent);
      expect(result.variance, 0);
      expect(result.windowFill, 1);
    });

    test('noisy burst turns presence on', () {
      final detector = Detector(
        const DetectorConfig(windowSize: 4, threshold: 10),
      );
      final start = DateTime.utc(2026);

      final values = [-60, -48, -66, -50];
      late DetectorResult result;
      for (var index = 0; index < values.length; index += 1) {
        result = detector.addSample(_sample(start, index, values[index]));
      }

      expect(result.state, PresenceState.present);
      expect(result.variance, greaterThan(result.threshold));
    });

    test('presence clears only after the burst and hold end', () {
      final detector = Detector(
        const DetectorConfig(
          windowSize: 4,
          threshold: 10,
          presenceHold: Duration(seconds: 3),
        ),
      );
      final start = DateTime.utc(2026);
      final values = [-60, -48, -66, -50, -60, -60, -60, -60];

      late DetectorResult result;
      for (var index = 0; index < values.length; index += 1) {
        result = detector.addSample(_sample(start, index, values[index]));
      }
      expect(result.state, PresenceState.present);

      result = detector.addSample(_sample(start, 9, -60));
      expect(result.state, PresenceState.absent);
    });

    test('hysteresis holds presence between on and off thresholds', () {
      final detector = Detector(
        const DetectorConfig(
          windowSize: 2,
          threshold: 25,
          hysteresisRatio: 0.5,
          presenceHold: Duration.zero,
        ),
      );
      final start = DateTime.utc(2026);

      detector.addSample(_sample(start, 0, -60));
      var result = detector.addSample(_sample(start, 1, -50));
      expect(result.state, PresenceState.present);

      result = detector.addSample(_sample(start, 2, -58));
      expect(result.variance, 16);
      expect(result.state, PresenceState.present);

      result = detector.addSample(_sample(start, 3, -58));
      expect(result.state, PresenceState.absent);
    });
  });
}

SignalSample _sample(DateTime start, int seconds, int rssi) {
  return SignalSample(
    timestamp: start.add(Duration(seconds: seconds)),
    rssi: rssi,
    source: 'test',
  );
}
