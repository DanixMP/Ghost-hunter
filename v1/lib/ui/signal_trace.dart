import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../detector/detector.dart';

class SignalTrace extends StatelessWidget {
  const SignalTrace({super.key, required this.results});

  final List<DetectorResult> results;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: results.isEmpty
          ? 'No RSSI history collected yet'
          : 'RSSI history from ${results.length} recent samples',
      image: true,
      child: CustomPaint(
        painter: _SignalTracePainter(
          results: results,
          line: scheme.secondary,
          event: scheme.tertiary,
          grid: scheme.outlineVariant,
        ),
        child: const SizedBox(height: 132, width: double.infinity),
      ),
    );
  }
}

class _SignalTracePainter extends CustomPainter {
  const _SignalTracePainter({
    required this.results,
    required this.line,
    required this.event,
    required this.grid,
  });

  final List<DetectorResult> results;
  final Color line;
  final Color event;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var row = 0; row <= 4; row += 1) {
      final y = size.height * row / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (results.isEmpty) {
      return;
    }

    final visible = results.length > 80
        ? results.sublist(results.length - 80)
        : results;
    final minRssi = visible
        .map((result) => result.sample.rssi)
        .reduce(math.min);
    final maxRssi = visible
        .map((result) => result.sample.rssi)
        .reduce(math.max);
    final lower = math.min(-30, minRssi - 2);
    final upper = math.max(-90, maxRssi + 2);
    final range = math.max(1, upper - lower);
    final path = Path();

    for (var index = 0; index < visible.length; index += 1) {
      final result = visible[index];
      final x = visible.length == 1
          ? 0.0
          : size.width * index / (visible.length - 1);
      final normalized = (result.sample.rssi - lower) / range;
      final y = size.height - normalized * size.height;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      if (result.state == PresenceState.present) {
        canvas.drawRect(
          Rect.fromLTWH(x, 0, math.max(2, size.width / visible.length), 4),
          Paint()..color = event,
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SignalTracePainter oldDelegate) {
    return oldDelegate.results != results ||
        oldDelegate.line != line ||
        oldDelegate.event != event ||
        oldDelegate.grid != grid;
  }
}
