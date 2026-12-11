import 'dart:async';

import 'package:flutter/material.dart';

import '../signal/default_signal_source.dart';
import '../style.dart';
import '../ui/debug_screen.dart';
import 'app_controller.dart';
import 'app_theme.dart';
import '../models/app_settings.dart';

class GhostHunterApp extends StatefulWidget {
  const GhostHunterApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<GhostHunterApp> createState() => _GhostHunterAppState();
}

class _GhostHunterAppState extends State<GhostHunterApp> {
  late final AppController _controller =
      widget.controller ??
      AppController(signalSource: createDefaultSignalSource());
  late final bool _ownsController = widget.controller == null;
  late final AppLifecycleListener _lifecycleObserver;

  @override
  void initState() {
    super.initState();
    _lifecycleObserver = AppLifecycleListener(
      onResume: () => unawaited(_controller.resume()),
      onInactive: () => unawaited(_controller.pause()),
      onPause: () => unawaited(_controller.pause()),
      onHide: () => unawaited(_controller.pause()),
      onDetach: () => unawaited(_controller.pause()),
    );
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    _lifecycleObserver.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GhostHunterVisualTheme>(
      valueListenable: _controller.visualThemeListenable,
      builder: (context, visualTheme, _) {
        final disableAnimations = WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
        return Style(
          brightness: visualTheme == GhostHunterVisualTheme.cinematic
              ? Brightness.dark
              : Brightness.light,
          child: MaterialApp(
            title: 'Ghost Hunter',
            debugShowCheckedModeBanner: false,
            themeMode: themeModeFor(visualTheme),
            theme: buildGhostTheme(visualTheme, Brightness.light),
            darkTheme: buildGhostTheme(visualTheme, Brightness.dark),
            themeAnimationDuration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 420),
            themeAnimationCurve: Curves.easeOutCubic,
            home: DebugScreen(controller: _controller),
          ),
        );
      },
    );
  }
}
