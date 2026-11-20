import 'dart:async';

import 'signal_sample.dart';
import 'signal_source.dart';

class FakeSignalSource implements SignalSource {
  FakeSignalSource(
    Iterable<int> values, {
    this.interval = const Duration(milliseconds: 100),
    this.loop = false,
  }) : _values = List<int>.unmodifiable(values) {
    if (_values.isEmpty) {
      throw ArgumentError.value(values, 'values', 'must not be empty');
    }
  }

  factory FakeSignalSource.fromCsv(
    String csv, {
    Duration interval = const Duration(milliseconds: 100),
    bool loop = false,
  }) {
    final lines = csv
        .split(RegExp(r'\r?\n'))
        .where((line) => line.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      throw const FormatException('CSV contains no rows.');
    }

    final headers = _parseCsvRow(
      lines.first,
    ).map((value) => value.trim().toLowerCase()).toList();
    final rssiIndex = headers.indexOf('rssi');
    if (rssiIndex < 0) {
      throw const FormatException('CSV must contain an rssi column.');
    }

    final values = <int>[];
    for (final line in lines.skip(1)) {
      final row = _parseCsvRow(line);
      if (rssiIndex >= row.length) {
        throw FormatException('Missing RSSI value in row: $line');
      }
      final rssi = int.tryParse(row[rssiIndex].trim());
      if (rssi == null) {
        throw FormatException('Invalid RSSI value in row: $line');
      }
      values.add(rssi);
    }

    return FakeSignalSource(values, interval: interval, loop: loop);
  }

  final List<int> _values;
  final Duration interval;
  final bool loop;
  final StreamController<SignalSample> _controller =
      StreamController<SignalSample>.broadcast();

  Timer? _timer;
  int _index = 0;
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
    _emitNext();
    if (_values.length > 1 || loop) {
      _timer = Timer.periodic(interval, (_) => _emitNext());
    }
  }

  void _emitNext() {
    if (_controller.isClosed) {
      return;
    }
    if (_index >= _values.length) {
      if (!loop) {
        stop();
        return;
      }
      _index = 0;
    }
    _controller.add(
      SignalSample(
        timestamp: DateTime.now(),
        rssi: _values[_index],
        source: 'replay',
      ),
    );
    _index += 1;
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

  static List<String> _parseCsvRow(String line) {
    final values = <String>[];
    final current = StringBuffer();
    var quoted = false;

    for (var index = 0; index < line.length; index += 1) {
      final character = line[index];
      if (character == '"') {
        if (quoted && index + 1 < line.length && line[index + 1] == '"') {
          current.write('"');
          index += 1;
        } else {
          quoted = !quoted;
        }
      } else if (character == ',' && !quoted) {
        values.add(current.toString());
        current.clear();
      } else {
        current.write(character);
      }
    }
    if (quoted) {
      throw FormatException('Unclosed quote in row: $line');
    }
    values.add(current.toString());
    return values;
  }
}
