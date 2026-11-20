import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../detector/detector.dart';

class LiveRadar extends StatefulWidget {
  const LiveRadar({super.key, required this.state, required this.isMonitoring});

  final PresenceState state;
  final bool isMonitoring;

  @override
  State<LiveRadar> createState() => _LiveRadarState();
}

class _LiveRadarState extends State<LiveRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(LiveRadar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.isMonitoring && !reduceMotion) {
      if (!_animation.isAnimating) {
        _animation.repeat();
      }
    } else {
      _animation.stop();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = switch (widget.state) {
      PresenceState.warmingUp => scheme.primary,
      PresenceState.absent => scheme.secondary,
      PresenceState.present => scheme.tertiary,
    };
    return Semantics(
      label: 'Live WiFi radar, ${_stateLabel(widget.state)}',
      image: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, _) => CustomPaint(
            painter: _RadarPainter(
              progress: _animation.value,
              accent: accent,
              grid: scheme.onSurface.withValues(alpha: 0.18),
              present: widget.state == PresenceState.present,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  static String _stateLabel(PresenceState state) => switch (state) {
    PresenceState.warmingUp => 'collecting the first signal window',
    PresenceState.absent => 'area clear',
    PresenceState.present => 'presence detected',
  };
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.progress,
    required this.accent,
    required this.grid,
    required this.present,
  });

  final double progress;
  final Color accent;
  final Color grid;
  final bool present;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final radius = math.min(size.width * 0.42, size.height * 0.37);
    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var ring = 1; ring <= 4; ring += 1) {
      canvas.drawCircle(center, radius * ring / 4, gridPaint);
    }
    for (var spoke = 0; spoke < 8; spoke += 1) {
      final angle = spoke * math.pi / 4;
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        gridPaint,
      );
    }

    final angle = progress * math.pi * 2 - math.pi / 2;
    final sweepPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        angle - 0.62,
        0.62,
        false,
      )
      ..close();
    canvas.drawPath(
      sweepPath,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.03),
            accent.withValues(alpha: present ? 0.24 : 0.15),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawLine(
      center,
      center + Offset(math.cos(angle), math.sin(angle)) * radius,
      Paint()
        ..color = accent.withValues(alpha: 0.9)
        ..strokeWidth = 2,
    );

    final pulse = present
        ? 5 + math.sin(progress * math.pi * 4).abs() * 4
        : 5.0;
    canvas.drawCircle(center, pulse, Paint()..color = accent);
    canvas.drawCircle(
      center,
      pulse + 5,
      Paint()
        ..color = accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RadarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accent != accent ||
        oldDelegate.grid != grid ||
        oldDelegate.present != present;
  }
}
