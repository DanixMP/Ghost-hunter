import 'package:flutter/material.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';

import '../../app/app_theme.dart';
import '../../card_box.dart';
import '../../models/app_settings.dart';

class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = Theme.of(context).extension<GhostThemeTokens>()!;
    final radius = tokens.panelRadius;
    final background = color ?? scheme.surfaceContainerLow;
    final border = borderColor ?? scheme.outlineVariant;
    final content = Material(
      type: MaterialType.transparency,
      child: Padding(padding: padding, child: child),
    );
    return switch (tokens.visualTheme) {
      GhostHunterVisualTheme.educational => Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
      GhostHunterVisualTheme.fieldTool => NeuContainer(
        color: background,
        borderColor: border,
        borderWidth: 1,
        shadowColor: scheme.primary.withValues(alpha: 0.26),
        offset: const Offset(2, 2),
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
      GhostHunterVisualTheme.cinematic => CardBox(
        color: background,
        borderColor: border,
        borderRadius: BorderRadius.circular(radius),
        padding: EdgeInsets.zero,
        child: content,
      ),
    };
  }
}

class TabPageFrame extends StatelessWidget {
  const TabPageFrame({
    super.key,
    required this.storageKey,
    required this.child,
  });

  final String storageKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth >= 700 ? 32.0 : 16.0;
        return CustomScrollView(
          key: PageStorageKey(storageKey),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1260),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineLarge),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
