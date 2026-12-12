import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  }) : _scope = false;

  const AppPanel.scope({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  }) : _scope = true;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool _scope;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = theme.extension<GhostThemeTokens>()!;
    return Material(
      color: _scope ? tokens.scopeSurface : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.panelRadius),
        side: _scope
            ? BorderSide.none
            : BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: _scope
            ? BoxDecoration(gradient: tokens.scopeGradient)
            : null,
        child: Padding(padding: padding, child: child),
      ),
    );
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
