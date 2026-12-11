---
name: Ghost Hunter
description: One auditable WiFi detector presented through educational, field, and cinematic visual worlds.
colors:
  educational-blue: "#2458A6"
  educational-teal: "#006B63"
  educational-ground: "#F5F8F7"
  field-amber: "#E4BA65"
  field-green: "#9CC69C"
  field-ground: "#101511"
  cinematic-silver: "#D4C7F1"
  cinematic-violet: "#4E3C76"
  cinematic-signal: "#FFB2B8"
  cinematic-ground: "#100E18"
typography:
  educational:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 400
  field:
    fontFamily: "sans-serif-condensed, Roboto, sans-serif"
    fontWeight: 500
  cinematic-display:
    fontFamily: "serif"
    fontWeight: 700
  controls:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 500
rounded:
  field-panel: "8px"
  educational-panel: "18px"
  cinematic-panel: "22px"
spacing:
  compact-gutter: "16px"
  panel: "20px"
  section: "20px"
  expanded-gutter: "32px"
components:
  educational-panel:
    backgroundColor: "#EDF2F1"
    textColor: "#171D1C"
    rounded: "{rounded.educational-panel}"
    padding: "{spacing.panel}"
  field-panel:
    backgroundColor: "#171D18"
    textColor: "#E2E7DC"
    rounded: "{rounded.field-panel}"
    padding: "{spacing.panel}"
  cinematic-panel:
    backgroundColor: "#191621"
    textColor: "#E9E0EE"
    rounded: "{rounded.cinematic-panel}"
    padding: "{spacing.panel}"
---

# Design System: Ghost Hunter

## Overview

**Creative North Star: "One Signal, Three Lenses"**

Ghost Hunter is one auditable detector with three selectable visual worlds. Educational uses Moon Design because the product's primary purpose is to demonstrate how RSSI variance becomes a presence decision. Paranormal Field Tool uses Neubrutalism UI for physical, assertive field controls. Cinematic Ghost Hunt uses locally generated Orient UI components. The kits change atmosphere and density without changing measurements or detector behavior.

Crystal Navigation owns compact Hunt, Tune, and Trials navigation, synchronized to horizontal PageView swipes. Expanded widths use a labeled Material rail and Animations shared-axis transitions. The radar is the singular expressive object and changes geometry by theme, but it pauses and labels itself when readings become stale.

**Key Characteristics:**
- Hunt leads with state, radar, signal freshness, and decision timing.
- Tune separates calibration and detector tradeoffs from active hunting.
- Trials keeps repeated experiments and limitations together.
- Theme changes are persistent and presentation-only.
- Semantic labels accompany every color and motion state.

## Colors

### Educational
- **Teaching Blue** (`#2458A6`): primary actions and the listening state.
- **Evidence Teal** (`#006B63`): fresh signal, clear state, and history.
- **Lab Air** (`#F5F8F7`): clear light-capable ground with cool tonal panels.

### Paranormal Field Tool
- **Instrument Amber** (`#E4BA65`): primary controls and acquisition state.
- **Field Green** (`#9CC69C`): live signal and clear state.
- **Equipment Black-Green** (`#101511`): dark-first ground with squared tonal layers.

### Cinematic Ghost Hunt
- **Spectral Silver** (`#D4C7F1`): primary actions and illuminated type.
- **Deep Violet** (`#4E3C76`): selected surfaces and atmosphere.
- **Signal Red** (`#FFB2B8`): detected presence only.
- **Theater Dark** (`#100E18`): dark-first scene ground.

**The Evidence Color Rule.** Presence, freshness, errors, and selection use semantic color roles consistently. Theme palettes may change hue, never meaning.

## Typography

- **Educational:** Roboto with strong title weights and ordinary sentence case for explanations.
- **Field Tool:** Android condensed sans for dense labels and assertive state text.
- **Cinematic:** System serif only for radar state and major titles; controls remain familiar sans.
- **Measurements:** tabular figures for RSSI, variance, thresholds, rates, and timestamps.

**The Control Voice Rule.** Every action and technical value uses literal language regardless of theme.

## Layout

Three persistent destinations define the app: Hunt, Tune, and Trials. Each destination owns one continuous scroll position. Content uses `16dp` compact and `32dp` expanded gutters with a maximum working width appropriate to the task. The app switches to navigation rail at `960dp`, Tune pairs calibration and response at `1000dp`, and Hunt becomes a radar/evidence split at `1100dp`.

## Elevation & Depth

Tonal surfaces provide hierarchy without custom shadows. Educational uses borders and teaching-color fields, Field Tool uses tighter corners and darker tonal steps, and Cinematic uses broader corners and larger quiet regions. Standard Material overlays retain platform elevation.

**The Flat Instrument Rule.** No theme earns decorative glass, glow cards, or arbitrary shadows. The moving radar owns atmosphere.

## Shapes

Educational panels use `18dp` corners, Field Tool uses `8dp`, and Cinematic uses `22dp`. Controls derive from the active panel radius while preserving 48dp touch targets. Circles belong to radar geometry, state markers, and standard icon controls.

## Components

- **Navigation:** Crystal Navigation below `960dp` with labels, blur, and synchronized swipes; Material navigation rail above it; system Back returns non-Hunt tabs to Hunt.
- **Actions:** Moon buttons in Educational, animated Neubrutalism buttons in Field Tool, and generated Orient buttons in Cinematic.
- **Panels:** neutral educational surfaces, Neubrutalism hard-border/offset field panels, and generated Orient CardBox cinematic surfaces.
- **Radar:** theme-specific rings and marks, state-colored sweep, explicit stale state, and reduced-motion support.
- **Decision explanation:** Educational-only three-step annotation for reading, variance, and rolling-window timing.
- **Theme selector:** three visible previews with persistent selection and descriptions.
- **Panels:** reusable tonal containers whose radius follows the selected theme.
- **Trials:** expansion tiles and standard dropdowns for predictable repeated recording.

## Do's and Don'ts

### Do:
- Do keep the same information architecture and evidence across themes.
- Do show freshness and estimated window duration near live decisions.
- Do suspend hidden radar animation and stale signal sweeps.
- Do use Educational as the safe, explanatory default.

### Don't:
- Don't let a theme change detector settings or logged values.
- Don't use cinematic atmosphere to obscure measurements or errors.
- Don't duplicate calibration and experiment workflows across tabs.
- Don't treat a fast radar animation as proof of fresh WiFi data.
