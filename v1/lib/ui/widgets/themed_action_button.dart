import 'package:flutter/material.dart';

enum ThemedActionVariant { primary, secondary, quiet }

class ThemedActionButton extends StatelessWidget {
  const ThemedActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.icon,
    this.variant = ThemedActionVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final ThemedActionVariant variant;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      iconSize: const WidgetStatePropertyAll(18),
      animationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : null,
    );
    final leading = Icon(icon);
    final text = Text(label);
    return switch (variant) {
      ThemedActionVariant.primary => FilledButton.icon(
        onPressed: onPressed,
        style: style,
        icon: leading,
        label: text,
      ),
      ThemedActionVariant.secondary => OutlinedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: leading,
        label: text,
      ),
      ThemedActionVariant.quiet => TextButton.icon(
        onPressed: onPressed,
        style: style,
        icon: leading,
        label: text,
      ),
    };
  }
}
