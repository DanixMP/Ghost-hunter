import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../detector/detector.dart';
import 'widgets/formatters.dart';

const _plotInset = 4.0;

class SignalTrace extends StatelessWidget {
  const SignalTrace({
    super.key,
    required this.results,
    required this.sampleInterval,
  });

  final List<DetectorResult> results;
  final Duration? sampleInterval;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (results.isEmpty) {
      return const SizedBox(
        height: 112,
        child: Center(child: Text('Waiting for signal readings.')),
      );
    }
    final end = results.last.sample.timestamp;
    final visible = results
        .where((reading) {
          return end.difference(reading.sample.timestamp) <=
              const Duration(minutes: 1);
        })
        .toList(growable: false);
    final rssi = visible.map((reading) => reading.sample.rssi);
    final top = ((rssi.reduce(math.max) + 2) / 10).ceil() * 10;
    final bottom = math.min(
      top - 20,
      ((rssi.reduce(math.min) - 2) / 10).floor() * 10,
    );
    final start = visible.first.sample.timestamp;

    return Semantics(
      label:
          'RSSI history from ${visible.length} recent readings. '
          'Latest ${results.last.sample.rssi} dBm.',
      image: true,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 142,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$top', style: labels),
                Text('${(top + bottom) ~/ 2}', style: labels),
                Text('$bottom', style: labels),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _SignalTracePainter(
                      results: visible,
                      top: top,
                      bottom: bottom,
                      gapLimit: math.max(
                        2000,
                        (sampleInterval?.inMilliseconds ?? 0) * 3,
                      ),
                      line: scheme.primary,
                      event: scheme.tertiary,
                      grid: scheme.outlineVariant,
                    ),
                    child: const SizedBox(height: 142, width: double.infinity),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _plotInset),
                  child: Row(
                    children: [
                      if (start != end)
                        Expanded(
                          child: Text(formatClock(start), style: labels),
                        ),
                      Expanded(
                        child: Text(
                          formatClock(end),
                          style: labels,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalTracePainter extends CustomPainter {
  const _SignalTracePainter({
    required this.results,
    required this.top,
    required this.bottom,
    required this.gapLimit,
    required this.line,
    required this.event,
    required this.grid,
  });

  final List<DetectorResult> results;
  final int top;
  final int bottom;
  final int gapLimit;
  final Color line;
  final Color event;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _plotInset,
      8,
      size.width - _plotInset,
      size.height - 8,
    );
    final rules = Paint()..color = grid;
    for (var row = 0; row <= 2; row++) {
      final y = plot.top + plot.height * row / 2;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), rules);
    }
    rules.color = grid.withValues(alpha: 0.5);
    for (var column = 0; column <= 4; column++) {
      final x = plot.left + plot.width * column / 4;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), rules);
    }

    final start = results.first.sample.timestamp;
    final span = results.last.sample.timestamp.difference(start).inMilliseconds;
    final trace = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final marks = Paint()
      ..color = event
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    Offset? previous;
    DetectorResult? last;
    for (final result in results) {
      final sample = result.sample;
      final elapsed = sample.timestamp.difference(start).inMilliseconds;
      final fraction = span <= 0 ? 1.0 : (elapsed / span).clamp(0.0, 1.0);
      final x = plot.left + plot.width * fraction;
      final y = plot.top + plot.height * (top - sample.rssi) / (top - bottom);
      final point = Offset(x, y);
      final gap = last == null
          ? null
          : sample.timestamp.difference(last.sample.timestamp).inMilliseconds;
      final connected = gap != null && gap >= 0 && gap <= gapLimit;
      if (connected) {
        canvas.drawLine(previous!, point, trace);
      } else {
        canvas.drawCircle(point, 1.8, trace);
      }
      if (result.isPresent) {
        final mark = Offset(x, plot.top);
        if (connected && last!.isPresent && previous!.dx != x) {
          canvas.drawLine(Offset(previous.dx, plot.top), mark, marks);
        } else {
          canvas.drawCircle(mark, 1.5, marks);
        }
      }
      previous = point;
      last = result;
    }
    canvas.drawCircle(previous!, 3, trace);
  }

  @override
  bool shouldRepaint(_SignalTracePainter oldDelegate) =>
      !listEquals(oldDelegate.results, results) ||
      oldDelegate.top != top ||
      oldDelegate.bottom != bottom ||
      oldDelegate.gapLimit != gapLimit ||
      oldDelegate.line != line ||
      oldDelegate.event != event ||
      oldDelegate.grid != grid;
}
