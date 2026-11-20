---
name: Ghost Hunter
description: A restrained paranormal evidence recorder built as a trustworthy Android field instrument.
colors:
  archive-brass: "#D8BB78"
  spectral-teal: "#74D0BD"
  signal-coral: "#FFB3A2"
  darkroom-ground: "#17131D"
  darkroom-panel: "#201B25"
  darkroom-panel-high: "#302A35"
  archive-ground: "#FFF8F2"
  archive-panel: "#FAF0EA"
  dark-ink: "#ECE3EE"
  light-ink: "#211A20"
typography:
  headline:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 800
    letterSpacing: "-0.8px"
  title:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 500
  body:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 400
  label:
    fontFamily: "Roboto, sans-serif"
    fontWeight: 500
rounded:
  control: "12px"
  panel: "16px"
spacing:
  xs: "6px"
  sm: "10px"
  md: "16px"
  panel: "20px"
  section: "20px"
  expanded-gutter: "32px"
components:
  button-primary:
    backgroundColor: "{colors.archive-brass}"
    textColor: "{colors.darkroom-ground}"
    rounded: "{rounded.control}"
    height: "48px"
  panel:
    backgroundColor: "{colors.darkroom-panel}"
    textColor: "{colors.dark-ink}"
    rounded: "{rounded.panel}"
    padding: "{spacing.panel}"
---

# Design System: Ghost Hunter

## Overview

**Creative North Star: "The Darkroom Evidence Recorder"**

Ghost Hunter uses the visual discipline of a field evidence contact sheet without pretending to be a certified laboratory tool. The interface is dark by default when the system is dark because experiments are likely to run in dim rooms and hallways; the light theme becomes warm archive paper rather than a simple inversion.

Expression stays inside Material 3 structure. The live radar is the one authored visual moment, while numbers, controls, errors, and protocols remain familiar Android components.

**Key Characteristics:**
- One dominant live state field before settings or protocol detail.
- Warm brass for primary action, teal for clear/live state, coral for detected presence.
- Tonal layers instead of decorative shadows.
- Tabular numerals for measurements and timestamps.
- Literal evidence language even when labels carry the Ghost Hunter theme.

## Colors

### Primary
- **Archive Brass** (`#D8BB78` dark / `#735B1E` light): primary actions, listening state, and active adjustment.

### Secondary
- **Spectral Teal** (`#74D0BD` dark / `#176B5D` light): connected signal, clear state, and RSSI history.

### Tertiary
- **Signal Coral** (`#FFB3A2` dark / `#9A4031` light): presence detection and marked intervals only.

### Neutral
- **Darkroom Ground** (`#17131D`): dark scaffold surface.
- **Darkroom Panels** (`#201B25`, `#251F2A`, `#302A35`): increasing tonal emphasis.
- **Archive Ground** (`#FFF8F2`): light scaffold surface.
- **Archive Panels** (`#FAF0EA`, `#F4EAE4`, `#EEE4DE`): light tonal hierarchy.

**The Evidence Color Rule.** Teal and coral communicate measured state, never decoration. Text always names the state so color is not the sole signal.

## Typography

Roboto follows the Android Material type scale. Headlines use a compact heavy treatment only for `LISTENING`, `AREA CLEAR`, and `PRESENCE DETECTED`; controls and explanatory copy stay in standard title, body, and label roles.

- **Headline:** Material `headlineLarge`, weight 800, `-0.8px` tracking for the detector state.
- **Title:** Material title roles, standard medium weight for sections and panels.
- **Body:** Material body roles for instructions, recovery, and limitations.
- **Label:** Material label roles; measurements add tabular figure features.

**The Literal Label Rule.** Themed language may name sensitivity, but every value, action, unit, and error remains technically explicit.

## Layout

Compact widths use one continuous vertical work sequence: live field, evidence, capture actions, trace, tuning, audit, protocol, limitations. At `840dp` and above, the live field occupies the left side while evidence, actions, and history form a right work column. Content is capped at `1240dp`, with `16dp` compact and `32dp` expanded gutters.

## Elevation & Depth

The system uses no custom shadows. Material tonal surfaces and a single semantic border around the live field establish hierarchy; overlays and snackbars retain standard Material elevation.

**The Tonal Depth Rule.** Raise importance by moving through surface-container roles, not by adding glow or ambient card shadows.

## Shapes

Interactive controls use `12dp` corners and substantial panels use `16dp`. Small live-status tags use `10dp`. Pills are not a general container language, and circles are reserved for the radar geometry and icon buttons.

## Components

- **Live field:** darkroom-lowest surface, one state-colored border, clipped radar geometry, state text and a literal explanation.
- **Panels:** flat tonal containers with `20dp` internal padding and `16dp` corners.
- **Buttons:** Material filled, tonal, and outlined variants; minimum `48dp` height and `12dp` corners.
- **Sliders:** Material tracks with indicators shown during drag; labels always display the exact applied value.
- **Errors:** inline error-container surface with retry, Android settings, and dismiss actions.
- **Protocol rows:** standard expansion tiles and dropdown fields so repetitive recording remains predictable.

## Do's and Don'ts

### Do:
- Do lead with detector state and the measurement behind it.
- Do use standard Material controls and Android lifecycle behavior.
- Do preserve both dark and light tonal systems.
- Do keep units, pending evidence, and known limitations visible.

### Don't:
- Don't use horror ornament, fake paranormal claims, or unexplained glow.
- Don't use coral for anything except presence or related warnings.
- Don't hide field results, settings, or calibration context from exports.
- Don't let backgrounded or interrupted runs appear continuous.
