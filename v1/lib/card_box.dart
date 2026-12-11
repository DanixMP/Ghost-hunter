import 'package:flutter/widgets.dart';

import 'style.dart';

enum CardBoxVariant { bordered, filled }

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final CardBoxVariant variant;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  const CardBox({
    super.key,
    required this.child,
    this.padding,
    this.variant = CardBoxVariant.filled,
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final ColorTokens colors = Style.of(context).colors;

    final BoxDecoration decoration = switch (variant) {
      CardBoxVariant.bordered => BoxDecoration(
        color: color,
        border: Border.all(color: borderColor ?? colors.border, width: 1),
        borderRadius: borderRadius ?? BorderRadius.circular(Style.radii.medium),
      ),
      CardBoxVariant.filled => BoxDecoration(
        color: color ?? colors.surfaceContainer,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: 1),
        borderRadius: borderRadius ?? BorderRadius.circular(Style.radii.medium),
      ),
    };

    Widget card = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      card = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: card,
        ),
      );
    }

    return card;
  }
}
