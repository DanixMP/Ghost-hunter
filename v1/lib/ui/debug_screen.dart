import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_theme.dart';
import 'hunt_tab.dart';
import 'trials_tab.dart';
import 'tune_tab.dart';
import 'widgets/signal_error_banner.dart';

const _railBreakpoint = 940.0;
const _destinations = [
  (
    label: 'Hunt',
    icon: CupertinoIcons.scope,
    selectedIcon: CupertinoIcons.scope,
  ),
  (
    label: 'Tune',
    icon: CupertinoIcons.slider_horizontal_3,
    selectedIcon: CupertinoIcons.slider_horizontal_3,
  ),
  (
    label: 'Trials',
    icon: CupertinoIcons.doc_text,
    selectedIcon: CupertinoIcons.doc_text_fill,
  ),
];

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  int _selected = 0;
  int _previous = 0;

  void _select(int index) {
    if (index == _selected) return;
    setState(() {
      _previous = _selected;
      _selected = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final tokens = Theme.of(context).extension<GhostThemeTokens>()!;
    final width = MediaQuery.sizeOf(context).width;
    final expanded = width >= _railBreakpoint;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pages = [
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) =>
            HuntTab(controller: controller, onOpenTune: () => _select(1)),
      ),
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => TuneTab(controller: controller),
      ),
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => TrialsTab(controller: controller),
      ),
    ];

    return PopScope(
      canPop: _selected == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selected != 0) _select(0);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const _Wordmark(),
          toolbarHeight: expanded ? 64 : 56,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1),
          ),
          actions: [
            if (kIsWeb) _DemoLabel(compact: width < 430),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (controller.isLogging && width >= 370)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Tooltip(
                        message: 'CSV logging active',
                        child: Icon(
                          CupertinoIcons.circle_fill,
                          size: 12,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ),
                  if (!kIsWeb)
                    IconButton(
                      tooltip: controller.settings.alertsEnabled
                          ? 'Disable presence alerts'
                          : 'Enable presence alerts',
                      onPressed: () => controller.setAlertsEnabled(
                        !controller.settings.alertsEnabled,
                      ),
                      icon: Icon(
                        controller.settings.alertsEnabled
                            ? CupertinoIcons.bell
                            : CupertinoIcons.bell_slash,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: tokens.canvasGradient),
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.42,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: _CaptureNotice(controller: controller),
                    ),
                  ),
                  Expanded(
                    child: expanded
                        ? Row(
                            children: [
                              NavigationRail(
                                extended: true,
                                minExtendedWidth: 156,
                                selectedIndex: _selected,
                                onDestinationSelected: _select,
                                leading: const SizedBox(height: 12),
                                destinations: [
                                  for (final destination in _destinations)
                                    NavigationRailDestination(
                                      icon: Icon(destination.icon),
                                      selectedIcon: Icon(
                                        destination.selectedIcon,
                                      ),
                                      label: Text(destination.label),
                                    ),
                                ],
                              ),
                              const VerticalDivider(width: 1),
                              Expanded(
                                child: reduceMotion
                                    ? KeyedSubtree(
                                        key: ValueKey(_selected),
                                        child: pages[_selected],
                                      )
                                    : PageTransitionSwitcher(
                                        duration: const Duration(
                                          milliseconds: 240,
                                        ),
                                        reverse: _selected < _previous,
                                        transitionBuilder:
                                            (child, primary, secondary) =>
                                                SharedAxisTransition(
                                                  animation: primary,
                                                  secondaryAnimation: secondary,
                                                  transitionType:
                                                      SharedAxisTransitionType
                                                          .horizontal,
                                                  fillColor: Colors.transparent,
                                                  child: child,
                                                ),
                                        child: KeyedSubtree(
                                          key: ValueKey(_selected),
                                          child: pages[_selected],
                                        ),
                                      ),
                              ),
                            ],
                          )
                        : _CompactPages(
                            selected: _selected,
                            onChanged: _select,
                            pages: pages,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: expanded
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Divider(height: 1),
                  NavigationBar(
                    selectedIndex: _selected,
                    onDestinationSelected: _select,
                    height: MediaQuery.textScalerOf(context).scale(12) > 18
                        ? 84
                        : 68,
                    animationDuration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    destinations: [
                      for (final destination in _destinations)
                        NavigationDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: destination.label,
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _CompactPages extends StatefulWidget {
  const _CompactPages({
    required this.selected,
    required this.onChanged,
    required this.pages,
  });

  final int selected;
  final ValueChanged<int> onChanged;
  final List<Widget> pages;

  @override
  State<_CompactPages> createState() => _CompactPagesState();
}

class _CompactPagesState extends State<_CompactPages> {
  late int _visiblePage;
  late final PageController _pageController;
  Object? _pendingSelection;

  @override
  void initState() {
    super.initState();
    _visiblePage = widget.selected;
    _pageController = PageController(
      initialPage: _visiblePage,
      keepPage: false,
    );
  }

  @override
  void didUpdateWidget(_CompactPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected &&
        _pageController.hasClients &&
        (_pendingSelection != null || _visiblePage != widget.selected)) {
      unawaited(_scrollToSelection());
    }
  }

  Future<void> _scrollToSelection() async {
    final request = Object();
    _pendingSelection = request;
    final selected = widget.selected;
    if (MediaQuery.disableAnimationsOf(context) ||
        (selected - _visiblePage).abs() > 1) {
      _pageController.jumpToPage(selected);
    } else {
      await _pageController.animateToPage(
        selected,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted || _pendingSelection != request) return;
    _pendingSelection = null;
    if (widget.selected != _visiblePage) widget.onChanged(_visiblePage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pageController,
      onPageChanged: (index) {
        _visiblePage = index;
        if (_pendingSelection == null) widget.onChanged(index);
      },
      children: [
        for (var index = 0; index < widget.pages.length; index++)
          TickerMode(
            enabled: index == widget.selected,
            child: widget.pages[index],
          ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<GhostThemeTokens>()!;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.scopeSurface,
            gradient: tokens.scopeGradient,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 34,
            child: Icon(
              CupertinoIcons.dot_radiowaves_left_right,
              color: tokens.scopeInk,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Ghost Hunter',
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: theme.textTheme.titleLarge,
          ),
        ),
      ],
    );
  }
}

class _DemoLabel extends StatelessWidget {
  const _DemoLabel({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Tooltip(
      message: 'Browser demo · readings are simulated',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Text(
            compact ? 'Simulated' : 'Simulated signal',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _CaptureNotice extends StatelessWidget {
  const _CaptureNotice({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final error = controller.errorMessage;
        if (error != null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SignalErrorBanner(
              message: error,
              onRetry: controller.retrySignal,
              onSettings: kIsWeb ? null : controller.openPermissions,
              onDismiss: controller.clearError,
            ),
          );
        }
        return controller.isBusy && !controller.isInitialized
            ? const LinearProgressIndicator(
                semanticsLabel: 'Opening signal recorder',
              )
            : const SizedBox.shrink();
      },
    );
  }
}
