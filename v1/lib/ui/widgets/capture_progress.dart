import 'package:flutter/material.dart';

class CaptureProgress extends StatelessWidget {
  const CaptureProgress({
    super.key,
    required this.label,
    required this.remaining,
    required this.progress,
    required this.onCancel,
  });

  final String label;
  final Duration remaining;
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: text.labelLarge)),
            const SizedBox(width: 8),
            Text(
              '${seconds}s left',
              style: text.labelMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(end: progress),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) =>
              LinearProgressIndicator(semanticsLabel: label, value: value),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: onCancel, child: const Text('Cancel')),
        ),
      ],
    );
  }
}
