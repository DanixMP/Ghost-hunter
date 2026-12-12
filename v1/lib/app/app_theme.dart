import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';

@immutable
class GhostThemeTokens extends ThemeExtension<GhostThemeTokens> {
  const GhostThemeTokens({
    required this.visualTheme,
    required this.canvasGradient,
    required this.scopeGradient,
    required this.scopeSurface,
    required this.scopeInk,
    required this.scopeMuted,
    required this.scopeSignal,
    required this.scopePresence,
    required this.panelRadius,
  });

  final GhostHunterVisualTheme visualTheme;
  final Gradient canvasGradient;
  final Gradient scopeGradient;
  final Color scopeSurface;
  final Color scopeInk;
  final Color scopeMuted;
  final Color scopeSignal;
  final Color scopePresence;
  final double panelRadius;

  @override
  GhostThemeTokens copyWith({
    GhostHunterVisualTheme? visualTheme,
    Gradient? canvasGradient,
    Gradient? scopeGradient,
    Color? scopeSurface,
    Color? scopeInk,
    Color? scopeMuted,
    Color? scopeSignal,
    Color? scopePresence,
    double? panelRadius,
  }) {
    return GhostThemeTokens(
      visualTheme: visualTheme ?? this.visualTheme,
      canvasGradient: canvasGradient ?? this.canvasGradient,
      scopeGradient: scopeGradient ?? this.scopeGradient,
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
      canvasGradient: Gradient.lerp(canvasGradient, other.canvasGradient, t)!,
      scopeGradient: Gradient.lerp(scopeGradient, other.scopeGradient, t)!,
      scopeSurface: Color.lerp(scopeSurface, other.scopeSurface, t)!,
      scopeInk: Color.lerp(scopeInk, other.scopeInk, t)!,
      scopeMuted: Color.lerp(scopeMuted, other.scopeMuted, t)!,
      scopeSignal: Color.lerp(scopeSignal, other.scopeSignal, t)!,
      scopePresence: Color.lerp(scopePresence, other.scopePresence, t)!,
      panelRadius: panelRadius + (other.panelRadius - panelRadius) * t,
    );
  }
}

GhostThemeTokens themeTokensFor(GhostHunterVisualTheme visualTheme) =>
    switch (visualTheme) {
      GhostHunterVisualTheme.educational => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.educational,
        canvasGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDFF3FE), Color(0xFFECF5FD), Color(0xFFF0F1FC)],
        ),
        scopeGradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF0E263C), Color(0xFF123857), Color(0xFF20608C)],
        ),
        scopeSurface: Color(0xFF0E263C),
        scopeInk: Color(0xFFF3FBFF),
        scopeMuted: Color(0xFFD0E7F4),
        scopeSignal: Color(0xFF8AF1F6),
        scopePresence: Color(0xFFFFD486),
        panelRadius: 20,
      ),
      GhostHunterVisualTheme.fieldTool => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.fieldTool,
        canvasGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3C2020), Color(0xFF26181D), Color(0xFF1A1015)],
        ),
        scopeGradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF281418), Color(0xFF482427), Color(0xFF75382C)],
        ),
        scopeSurface: Color(0xFF281418),
        scopeInk: Color(0xFFFFF5EA),
        scopeMuted: Color(0xFFFFD6BE),
        scopeSignal: Color(0xFFFFB89C),
        scopePresence: Color(0xFFFFE393),
        panelRadius: 18,
      ),
      GhostHunterVisualTheme.cinematic => const GhostThemeTokens(
        visualTheme: GhostHunterVisualTheme.cinematic,
        canvasGradient: RadialGradient(
          center: Alignment(0.7, -0.85),
          radius: 1.3,
          colors: [Color(0xFF352653), Color(0xFF1D1734), Color(0xFF120F23)],
        ),
        scopeGradient: RadialGradient(
          center: Alignment(0.58, -0.2),
          radius: 1.1,
          colors: [Color(0xFF553C8B), Color(0xFF34235D), Color(0xFF21163E)],
        ),
        scopeSurface: Color(0xFF21163E),
        scopeInk: Color(0xFFFCF6FF),
        scopeMuted: Color(0xFFE7D7FA),
        scopeSignal: Color(0xFFD6C9FF),
        scopePresence: Color(0xFFFFB4D9),
        panelRadius: 24,
      ),
    };

ThemeData buildGhostTheme(GhostHunterVisualTheme visualTheme) {
  final brightness = visualTheme == GhostHunterVisualTheme.educational
      ? Brightness.light
      : Brightness.dark;
  final palette = _palette(visualTheme);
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
  final tokens = themeTokensFor(visualTheme);
  final radius = tokens.panelRadius;
  const roundedControl = StadiumBorder();
  final textTheme = _textTheme(scheme);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: _fontFamily,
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
      indicatorShape: roundedControl,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium?.copyWith(
          color: states.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: roundedControl,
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
        shape: roundedControl,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
        shape: roundedControl,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: roundedControl,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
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
      borderRadius: BorderRadius.circular(4),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    extensions: [tokens],
    visualDensity: VisualDensity.standard,
  );
}

const _fontFamily = 'Google Sans Flex';

TextTheme _textTheme(ColorScheme scheme) {
  final base = ThemeData(brightness: scheme.brightness, fontFamily: _fontFamily)
      .textTheme
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  const display = TextStyle(
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -1.0,
    fontVariations: [FontVariation('ROND', 94), FontVariation.weight(730)],
  );
  return base.copyWith(
    displaySmall: base.displaySmall?.merge(display).copyWith(fontSize: 49),
    headlineLarge: base.headlineLarge?.merge(display).copyWith(fontSize: 40),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600),
  );
}

_GhostPalette _palette(GhostHunterVisualTheme visualTheme) =>
    switch (visualTheme) {
      GhostHunterVisualTheme.educational => const _GhostPalette(
        primary: Color(0xFF16567F),
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFCCE9FA),
        onPrimaryContainer: Color(0xFF113C55),
        secondary: Color(0xFF0E6F6B),
        onSecondary: Colors.white,
        tertiary: Color(0xFF97430B),
        error: Color(0xFFBA1A1A),
        surface: Color(0xFFEBF5FB),
        onSurface: Color(0xFF14324A),
        muted: Color(0xFF476278),
        surfaceLowest: Color(0xFFF8FCFF),
        surfaceLow: Color(0xFFF8FCFF),
        surfaceContainer: Color(0xFFEDF6FB),
        surfaceHigh: Color(0xFFDDEDF8),
        outline: Color(0xFF58778E),
        outlineVariant: Color(0xFFCDDFEA),
      ),
      GhostHunterVisualTheme.fieldTool => const _GhostPalette(
        primary: Color(0xFFFFAD89),
        onPrimary: Color(0xFF471B12),
        primaryContainer: Color(0xFF613126),
        onPrimaryContainer: Color(0xFFFFDCC8),
        secondary: Color(0xFFEBC699),
        onSecondary: Color(0xFF3E2815),
        tertiary: Color(0xFFFFE393),
        error: Color(0xFFFFB4AB),
        surface: Color(0xFF26181D),
        onSurface: Color(0xFFFFF2E9),
        muted: Color(0xFFDEC3B8),
        surfaceLowest: Color(0xFF211316),
        surfaceLow: Color(0xFF301E22),
        surfaceContainer: Color(0xFF3A2529),
        surfaceHigh: Color(0xFF513034),
        outline: Color(0xFFB68B7E),
        outlineVariant: Color(0xFF624243),
      ),
      GhostHunterVisualTheme.cinematic => const _GhostPalette(
        primary: Color(0xFFCEBCFF),
        onPrimary: Color(0xFF33215E),
        primaryContainer: Color(0xFF4F3A7A),
        onPrimaryContainer: Color(0xFFF0E4FF),
        secondary: Color(0xFFE0B9F3),
        onSecondary: Color(0xFF452454),
        tertiary: Color(0xFFFFB4D9),
        error: Color(0xFFFFB4AB),
        surface: Color(0xFF1D1734),
        onSurface: Color(0xFFF4ECFF),
        muted: Color(0xFFD2C1E9),
        surfaceLowest: Color(0xFF151026),
        surfaceLow: Color(0xFF261C3D),
        surfaceContainer: Color(0xFF302449),
        surfaceHigh: Color(0xFF3E2F58),
        outline: Color(0xFFA995C2),
        outlineVariant: Color(0xFF564468),
      ),
    };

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
