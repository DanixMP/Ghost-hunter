import 'dart:async';

import 'package:flutter/material.dart';

import '../signal/real_signal_source.dart';
import '../ui/debug_screen.dart';
import 'app_controller.dart';

class GhostHunterApp extends StatefulWidget {
  const GhostHunterApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<GhostHunterApp> createState() => _GhostHunterAppState();
}

class _GhostHunterAppState extends State<GhostHunterApp> {
  late final AppController _controller =
      widget.controller ?? AppController(signalSource: RealSignalSource());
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
    return MaterialApp(
      title: 'Ghost Hunter',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: DebugScreen(controller: _controller),
    );
  }
}

ThemeData _theme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF8D7253),
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: isDark ? const Color(0xFFD8BB78) : const Color(0xFF735B1E),
        onPrimary: isDark ? const Color(0xFF3B2D00) : const Color(0xFFFFFFFF),
        primaryContainer: isDark
            ? const Color(0xFF51420F)
            : const Color(0xFFF2D990),
        onPrimaryContainer: isDark
            ? const Color(0xFFF7DEA0)
            : const Color(0xFF2A2100),
        secondary: isDark ? const Color(0xFF74D0BD) : const Color(0xFF176B5D),
        onSecondary: isDark ? const Color(0xFF00382F) : const Color(0xFFFFFFFF),
        tertiary: isDark ? const Color(0xFFFFB3A2) : const Color(0xFF9A4031),
        error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
        surface: isDark ? const Color(0xFF17131D) : const Color(0xFFFFF8F2),
        onSurface: isDark ? const Color(0xFFECE3EE) : const Color(0xFF211A20),
        surfaceContainerLowest: isDark
            ? const Color(0xFF110E15)
            : const Color(0xFFFFFFFF),
        surfaceContainerLow: isDark
            ? const Color(0xFF201B25)
            : const Color(0xFFFAF0EA),
        surfaceContainer: isDark
            ? const Color(0xFF251F2A)
            : const Color(0xFFF4EAE4),
        surfaceContainerHigh: isDark
            ? const Color(0xFF302A35)
            : const Color(0xFFEEE4DE),
        outline: isDark ? const Color(0xFF9B909E) : const Color(0xFF7C717A),
        outlineVariant: isDark
            ? const Color(0xFF4C444F)
            : const Color(0xFFCFC4CC),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface.withValues(alpha: 0.94),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    sliderTheme: SliderThemeData(
      showValueIndicator: ShowValueIndicator.onDrag,
      inactiveTrackColor: scheme.surfaceContainerHigh,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    visualDensity: VisualDensity.standard,
  );
}
