import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/detector/calibration.dart';

void main() {
  group('Calibration', () {
    test('calculates population variance and threshold multiplier', () {
      final profile = Calibration.fromSamples([
        -60,
        -62,
        -58,
        -60,
      ], calibratedAt: DateTime.utc(2026));

      expect(profile.baselineVariance, 2);
      expect(profile.thresholdFor(4), 8);
      expect(profile.sampleCount, 4);
    });

    test('uses a threshold floor for a perfectly flat baseline', () {
      final profile = Calibration.fromSamples([-60, -60, -60]);

      expect(profile.baselineVariance, 0);
      expect(profile.thresholdFor(4), 0.25);
    });

    test('matches calibration to rolling detector windows', () {
      final profile = Calibration.fromRollingWindows([
        -60,
        -60,
        -60,
        -50,
      ], windowSize: 3);

      expect(profile.baselineVariance, closeTo(11.1111, 0.0001));
      expect(profile.sampleCount, 4);
    });

    test('requires at least two samples', () {
      expect(() => Calibration.fromSamples([-60]), throwsArgumentError);
    });
  });
}
