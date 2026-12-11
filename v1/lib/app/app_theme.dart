import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';

@immutable
class GhostThemeTokens extends ThemeExtension<GhostThemeTokens> {
  const GhostThemeTokens({
    required this.visualTheme,
    required this.scopeSurface,
    required this.scopeInk,
    required this.scopeMuted,
    required this.scopeSignal,
    required this.scopePresence,
    required this.panelRadius,
  });

  final GhostHunterVisualTheme visualTheme;
  final Color scopeSurface;
  final Color scopeInk;
  final Color scopeMuted;
  final Color scopeSignal;
  final Color scopePresence;
  final double panelRadius;

  @override
  GhostThemeTokens copyWith({
    GhostHunterVisualTheme? visualTheme,
    Color? scopeSurface,
    Color? scopeInk,
    Color? scopeMuted,
    Color? scopeSignal,
    Color? scopePresence,
    double? panelRadius,
  }) {
    return GhostThemeTokens(
      visualTheme: visualTheme ?? this.visualTheme,
      scopeSurface: scopeSurface ?? this.scopeSurface,
      scopeInk: scopeInk ?? this.scopeInk,
      scopeMuted: scopeMuted ?? this.scopeMuted,
      scopeSignal: scopeSignal ?? this.scopeSignal,
      scopePresence: scopePresence ?? this.scopePresence,
      panelRadius: panelRadius ?? this.panelRadius,
    );
  }

  @override
  GhostThemeTokens lerp(GhostThemeTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return GhostThemeTokens(
      visualTheme: t < 0.5 ? visualTheme : other.visualTheme,
      scopeSurface: Color.lerp(scopeSurface, other.scopeSurface, t)!,
      scopeInk: Color.lerp(scopeInk, other.scopeInk, t)!,
      scopeMuted: Color.lerp(scopeMuted, other.scopeMuted, t)!,
      scopeSignal: Color.lerp(scopeSignal, other.scopeSignal, t)!,
      scopePresence: Color.lerp(scopePresence, other.scopePresence, t)!,
      panelRadius: panelRadius + (other.panelRadius - panelRadius) * t,
    );
  }
}

ThemeMode themeModeFor(GhostHunterVisualTheme visualTheme) =>
    visualTheme == GhostHunterVisualTheme.educational
    ? ThemeMode.light
    : ThemeMode.dark;

GhostThemeTokens scopeThemeFor(GhostHunterVisualTheme visualTheme) =>
    switch (visualTheme) {
      GhostHunterVisualTheme.educational => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.educational,
        scopeSurface: Color(0xFF1B1C39),
        scopeInk: Color(0xFFF7F4FF),
        scopeMuted: Color(0xFFB9BCD8),
        scopeSignal: Color(0xFFC4B7FF),
        scopePresence: Color(0xFFFFC687),
        panelRadius: 16,
      ),
      GhostHunterVisualTheme.fieldTool => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.fieldTool,
        scopeSurface: Color(0xFF18231C),
        scopeInk: Color(0xFFF1F4E7),
        scopeMuted: Color(0xFFB1C4B3),
        scopeSignal: Color(0xFFAADEC0),
        scopePresence: Color(0xFFFFC275),
        panelRadius: 10,
      ),
      GhostHunterVisualTheme.cinematic => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.cinematic,
        scopeSurface: Color(0xFF251B33),
        scopeInk: Color(0xFFF5EDFC),
        scopeMuted: Color(0xFFC9B9D5),
        scopeSignal: Color(0xFFD4B9FF),
        scopePresence: Color(0xFFFFB2BF),
        panelRadius: 16,
      ),
    };

ThemeData buildGhostTheme(
  GhostHunterVisualTheme visualTheme,
  Brightness brightness,
) {
  final palette = _palette(visualTheme, brightness);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        primaryContainer: palette.primaryContainer,
        onPrimaryContainer: palette.onPrimaryContainer,
        secondary: palette.secondary,
        onSecondary: palette.onSecondary,
        tertiary: palette.tertiary,
        error: palette.error,
        surface: palette.surface,
        onSurface: palette.onSurface,
        onSurfaceVariant: palette.muted,
        surfaceContainerLowest: palette.surfaceLowest,
        surfaceContainerLow: palette.surfaceLow,
        surfaceContainer: palette.surfaceContainer,
        surfaceContainerHigh: palette.surfaceHigh,
        outline: palette.outline,
        outlineVariant: palette.outlineVariant,
      );
  final scope = scopeThemeFor(visualTheme);
  final radius = scope.panelRadius;
  final railIndicatorShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );
  final actionShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius * 0.55),
  );
  final textTheme = _textTheme(scheme);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainerLowest,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: railIndicatorShape,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: railIndicatorShape,
      selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      selectedLabelTextStyle: textTheme.labelLarge?.copyWith(
        color: scheme.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: actionShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
        shape: actionShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: actionShape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius * 0.66),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    sliderTheme: SliderThemeData(
      showValueIndicator: ShowValueIndicator.onDrag,
      inactiveTrackColor: scheme.surfaceContainerHigh,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearMinHeight: 4,
      linearTrackColor: scheme.surfaceContainerHigh,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    extensions: [scope],
    visualDensity: VisualDensity.standard,
  );
}

TextTheme _textTheme(ColorScheme scheme) {
  final base = ThemeData(brightness: scheme.brightness).textTheme.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  const display = TextStyle(
    fontFamily: 'Barlow Semi Condensed',
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -0.3,
  );
  return base.copyWith(
    displaySmall: base.displaySmall?.merge(display).copyWith(fontSize: 51),
    headlineLarge: base.headlineLarge?.merge(display).copyWith(fontSize: 40),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600),
  );
}

_GhostPalette _palette(
  GhostHunterVisualTheme visualTheme,
  Brightness brightness,
) {
  final dark = brightness == Brightness.dark;
  return switch (visualTheme) {
    GhostHunterVisualTheme.educational => _GhostPalette(
      primary: dark ? const Color(0xFFC6BBFF) : const Color(0xFF4D3DA5),
      onPrimary: dark ? const Color(0xFF281B64) : Colors.white,
      primaryContainer: dark
          ? const Color(0xFF413677)
          : const Color(0xFFE6DFFF),
      onPrimaryContainer: dark
          ? const Color(0xFFECE7FF)
          : const Color(0xFF352673),
      secondary: dark ? const Color(0xFF9CE3D1) : const Color(0xFF17645A),
      onSecondary: dark ? const Color(0xFF003733) : Colors.white,
      tertiary: dark ? const Color(0xFFFFCA8F) : const Color(0xFF94500D),
      error: dark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      surface: dark ? const Color(0xFF17182B) : const Color(0xFFEEEFF7),
      onSurface: dark ? const Color(0xFFEDEAFF) : const Color(0xFF20213B),
      muted: dark ? const Color(0xFFBDBCD5) : const Color(0xFF555873),
      surfaceLowest: dark ? const Color(0xFF121326) : const Color(0xFFFCFCFF),
      surfaceLow: dark ? const Color(0xFF202239) : const Color(0xFFF9F9FE),
      surfaceContainer: dark
          ? const Color(0xFF252741)
          : const Color(0xFFF0F0FA),
      surfaceHigh: dark ? const Color(0xFF30324C) : const Color(0xFFE2E2F0),
      outline: dark ? const Color(0xFF9899B5) : const Color(0xFF71748C),
      outlineVariant: dark ? const Color(0xFF42445F) : const Color(0xFFDADBE9),
    ),
    GhostHunterVisualTheme.fieldTool => _GhostPalette(
      primary: dark ? const Color(0xFFE4BA65) : const Color(0xFF725800),
      onPrimary: dark ? const Color(0xFF3D2E00) : Colors.white,
      primaryContainer: dark
          ? const Color(0xFF544100)
          : const Color(0xFFFFE17E),
      onPrimaryContainer: dark
          ? const Color(0xFFFFE17E)
          : const Color(0xFF241A00),
      secondary: dark ? const Color(0xFF9CC69C) : const Color(0xFF356B3E),
      onSecondary: dark ? const Color(0xFF0A3818) : Colors.white,
      tertiary: dark ? const Color(0xFFF3A184) : const Color(0xFF98472E),
      error: dark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      surface: dark ? const Color(0xFF101511) : const Color(0xFFF7F5EB),
      onSurface: dark ? const Color(0xFFE2E7DC) : const Color(0xFF1A1C17),
      muted: dark ? const Color(0xFFB7C5B9) : const Color(0xFF485849),
      surfaceLowest: dark ? const Color(0xFF090D0A) : Colors.white,
      surfaceLow: dark ? const Color(0xFF171D18) : const Color(0xFFF0EEE4),
      surfaceContainer: dark
          ? const Color(0xFF1D241E)
          : const Color(0xFFEAE8DE),
      surfaceHigh: dark ? const Color(0xFF283029) : const Color(0xFFE1DFD5),
      outline: dark ? const Color(0xFF899487) : const Color(0xFF6B7468),
      outlineVariant: dark ? const Color(0xFF3C463C) : const Color(0xFFC0C8BC),
    ),
    GhostHunterVisualTheme.cinematic => _GhostPalette(
      primary: dark ? const Color(0xFFD4C7F1) : const Color(0xFF604D8E),
      onPrimary: dark ? const Color(0xFF37265F) : Colors.white,
      primaryContainer: dark
          ? const Color(0xFF4E3C76)
          : const Color(0xFFE9DDFF),
      onPrimaryContainer: dark
          ? const Color(0xFFE9DDFF)
          : const Color(0xFF211047),
      secondary: dark ? const Color(0xFFB9A5D5) : const Color(0xFF675474),
      onSecondary: dark ? const Color(0xFF30253B) : Colors.white,
      tertiary: dark ? const Color(0xFFFFB2B8) : const Color(0xFFA9374B),
      error: dark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      surface: dark ? const Color(0xFF100E18) : const Color(0xFFFFF7FB),
      onSurface: dark ? const Color(0xFFE9E0EE) : const Color(0xFF201A20),
      muted: dark ? const Color(0xFFC7B9CF) : const Color(0xFF62536A),
      surfaceLowest: dark ? const Color(0xFF09070F) : Colors.white,
      surfaceLow: dark ? const Color(0xFF191621) : const Color(0xFFF9EEF5),
      surfaceContainer: dark
          ? const Color(0xFF211D2A)
          : const Color(0xFFF2E8EF),
      surfaceHigh: dark ? const Color(0xFF2C2736) : const Color(0xFFECE2E9),
      outline: dark ? const Color(0xFF978D9C) : const Color(0xFF7A7079),
      outlineVariant: dark ? const Color(0xFF4A424F) : const Color(0xFFCDC2CB),
    ),
  };
}

class _GhostPalette {
  const _GhostPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.error,
    required this.surface,
    required this.onSurface,
    required this.muted,
    required this.surfaceLowest,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.outline,
    required this.outlineVariant,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color tertiary;
  final Color error;
  final Color surface;
  final Color onSurface;
  final Color muted;
  final Color surfaceLowest;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color outline;
  final Color outlineVariant;
}
