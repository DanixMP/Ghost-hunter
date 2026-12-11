import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../detector/detector.dart';

/// The rolling window plotted in time order, with the newest reading at right.
class LiveRadar extends StatefulWidget {
  const LiveRadar({
    super.key,
    required this.readings,
    required this.windowSize,
    required this.fresh,
  });

  final List<DetectorResult> readings;
  final int windowSize;
  final bool fresh;

  @override
  State<LiveRadar> createState() => _LiveRadarState();
}

class _LiveRadarState extends State<LiveRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _echo = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate =
        TickerMode.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (!_animate) _echo.value = 1;
  }

  @override
  void didUpdateWidget(LiveRadar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_animate || !widget.fresh) {
      _echo.value = 1;
    } else if (widget.readings.isNotEmpty &&
        (oldWidget.readings.isEmpty ||
            oldWidget.readings.last.sample != widget.readings.last.sample)) {
      final newest = widget.readings.last;
      _echo.duration = Duration(
        milliseconds: newest.stateChanged && newest.isPresent ? 460 : 260,
      );
      _echo.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _echo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GhostThemeTokens>()!;
    final rssi = widget.fresh && widget.readings.isNotEmpty
        ? widget.readings.last.sample.rssi
        : null;
    return Semantics(
      image: true,
      excludeSemantics: true,
      label: rssi == null
          ? 'No current RSSI reading'
          : 'Latest RSSI: $rssi dBm. The scope shows ${widget.readings.length} readings, oldest to newest.',
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ScopePainter(
            readings: widget.readings,
            windowSize: widget.windowSize,
            fresh: widget.fresh,
            palette: palette,
            echo: _echo,
          ),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: 0.50,
              heightFactor: 0.40,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rssi?.toString() ?? '—',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: palette.scopeInk,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'RSSI · dBm',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.scopeMuted,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopePainter extends CustomPainter {
  _ScopePainter({
    required this.readings,
    required this.windowSize,
    required this.fresh,
    required this.palette,
    required this.echo,
  }) : super(repaint: echo);

  final List<DetectorResult> readings;
  final int windowSize;
  final bool fresh;
  final GhostThemeTokens palette;
  final Animation<double> echo;

  static const _start = math.pi * 0.75;
  static const _sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.45;
    final grid = Paint()
      ..color = palette.scopeMuted.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke;
    for (final ring in [0.43, 0.61, 0.79, 0.97]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * ring),
        _start,
        _sweep,
        false,
        grid,
      );
    }

    final ticks = Paint()..strokeCap = StrokeCap.round;
    final trace = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final firstReading = windowSize - readings.length;
    Offset? previous;
    for (var slot = 0; slot < windowSize; slot++) {
      final angle = _start + _sweep * slot / (windowSize - 1);
      final reading = slot < firstReading
          ? null
          : readings[slot - firstReading];
      final signal = reading?.state == PresenceState.present
          ? palette.scopePresence
          : palette.scopeSignal;
      ticks
        ..color = reading == null
            ? palette.scopeMuted.withValues(alpha: 0.25)
            : signal.withValues(alpha: fresh ? 0.86 : 0.32)
        ..strokeWidth = reading == null ? 1 : 2;
      final tickEnd = _point(center, angle, radius * 1.10);
      canvas.drawLine(_point(center, angle, radius * 1.02), tickEnd, ticks);
      if (reading == null) continue;
      if (reading.stateChanged && reading.isPresent) {
        canvas.drawCircle(tickEnd, 2.6, ticks);
      }

      // WiFi RSSI is typically between -100 and -30 dBm. Higher values
      // plot farther from the center. Keep the scale fixed across samples.
      final normalized = ((reading.sample.rssi + 100) / 70).clamp(0.0, 1.0);
      final point = _point(center, angle, radius * (0.43 + 0.54 * normalized));
      trace.color = signal.withValues(alpha: fresh ? 0.92 : 0.38);
      if (previous != null) canvas.drawLine(previous, point, trace);
      if (slot == windowSize - 1) {
        _drawLatest(canvas, point, trace.color, reading);
      }
      previous = point;
    }
  }

  void _drawLatest(
    Canvas canvas,
    Offset point,
    Color color,
    DetectorResult reading,
  ) {
    canvas.drawCircle(point, 4, Paint()..color = color);
    if (!fresh || echo.isCompleted) return;
    final detected = reading.stateChanged && reading.isPresent;
    final progress = Curves.easeOutCubic.transform(echo.value);
    canvas.drawCircle(
      point,
      6 + progress * (detected ? 23 : 11),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = detected ? 2 : 1.4
        ..color = color.withValues(alpha: 0.8 * (1 - echo.value)),
    );
  }

  Offset _point(Offset center, double angle, double radius) =>
      center + Offset(math.cos(angle), math.sin(angle)) * radius;

  @override
  bool shouldRepaint(_ScopePainter oldDelegate) =>
      !listEquals(oldDelegate.readings, readings) ||
      oldDelegate.windowSize != windowSize ||
      oldDelegate.fresh != fresh ||
      oldDelegate.palette != palette ||
      oldDelegate.echo != echo;
}
