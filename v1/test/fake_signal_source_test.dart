import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/signal/fake_signal_source.dart';

void main() {
  test('replays RSSI values from an exported CSV shape', () async {
    const csv = '''timestamp,rssi,variance,state,source
2026-01-01T00:00:00Z,-60,0.0,absent,test
2026-01-01T00:00:01Z,-55,6.25,present,"replay,quoted"
''';
    final source = FakeSignalSource.fromCsv(
      csv,
      interval: const Duration(milliseconds: 1),
    );
    addTearDown(source.dispose);

    final valuesFuture = source.samples
        .take(2)
        .map((sample) => sample.rssi)
        .toList();
    await source.start();

    await expectLater(valuesFuture, completion([-60, -55]));
  });

  test('rejects CSV without an RSSI column', () {
    expect(
      () => FakeSignalSource.fromCsv('timestamp,value\nnow,-60'),
      throwsFormatException,
    );
  });
}
