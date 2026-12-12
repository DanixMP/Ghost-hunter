import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../detector/detector.dart';

const _scopeRadiusFraction = 0.43;
const _readoutRadiusFraction = 0.57;

/// The rolling window plotted clockwise, with the newest reading at lower right.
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final diameter =
                  constraints.biggest.shortestSide *
                  _scopeRadiusFraction *
                  _readoutRadiusFraction *
                  2;
              return Center(
                child: SizedBox(
                  width: diameter * 0.82,
                  height: diameter * 0.66,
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
              );
            },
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
    final radius = size.shortestSide * _scopeRadiusFraction;
    final grid = Paint()
      ..color = palette.scopeInk.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke;
    final readoutRadius = radius * _readoutRadiusFraction;
    canvas.drawCircle(
      center,
      readoutRadius,
      Paint()..color = palette.scopeSurface.withValues(alpha: 0.60),
    );
    canvas.drawCircle(center, readoutRadius, grid);
    for (final ring in [0.69, 0.84, 0.99]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * ring),
        _start,
        _sweep,
        false,
        grid,
      );
    }

    final segments = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rim = Rect.fromCircle(center: center, radius: radius * 1.09);
    final step = _sweep / (windowSize - 1);
    final segmentSpan = math.min(step * 0.60, 0.23);
    final trace = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final segment = Path();
    final halfStep = step / 2;
    final controlScale = 0.5 / math.cos(halfStep);
    final firstReading = windowSize - readings.length;
    Offset? previous;
    for (var slot = 0; slot < windowSize; slot++) {
      final angle = _start + step * slot;
      final reading = slot < firstReading
          ? null
          : readings[slot - firstReading];
      final signal = reading?.state == PresenceState.present
          ? palette.scopePresence
          : palette.scopeSignal;
      segments
        ..color = reading == null
            ? palette.scopeMuted.withValues(alpha: 0.25)
            : signal.withValues(alpha: fresh ? 0.86 : 0.32)
        ..strokeWidth = reading == null ? 1.25 : 2.4;
      canvas.drawArc(
        rim,
        angle - segmentSpan / 2,
        segmentSpan,
        false,
        segments,
      );
      if (reading == null) continue;
      if (reading.stateChanged && reading.isPresent) {
        canvas.drawCircle(
          _point(center, angle, radius * 1.16),
          2.5,
          Paint()..color = segments.color,
        );
      }

      // WiFi RSSI is typically between -100 and -30 dBm. Higher values
      // plot farther from the center. Keep the scale fixed across samples.
      final normalized = ((reading.sample.rssi + 100) / 70).clamp(0.0, 1.0);
      final sampleRadius = radius * (0.62 + 0.37 * normalized);
      final point = _point(center, angle, sampleRadius);
      trace.color = signal.withValues(alpha: fresh ? 0.92 : 0.38);
      if (previous != null) {
        // Follow the dial's rim between samples, even on short windows.
        final controlRadius =
            ((previous - center).distance + sampleRadius) * controlScale;
        final control = _point(center, angle - halfStep, controlRadius);
        segment
          ..reset()
          ..moveTo(previous.dx, previous.dy)
          ..quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
        canvas.drawPath(segment, trace);
      }
      if (slot == windowSize - 1) {
        _drawLatest(canvas, point, trace.color, reading);
      } else if (windowSize <= 24) {
        canvas.drawCircle(point, 1.6, Paint()..color = trace.color);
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
