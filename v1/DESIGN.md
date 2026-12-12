---
name: Ghost Hunter
description: A circular Wi-Fi signal scope with three selectable gradient palettes.
colors:
  glacier-primary: "#16567F"
  glacier-panel: "#F8FCFF"
  glacier-signal: "#8AF1F6"
  glacier-presence: "#FFD486"
  ember-primary: "#FFAD89"
  ember-panel: "#301E22"
  ember-signal: "#FFB89C"
  ember-presence: "#FFE393"
  afterdark-primary: "#CEBCFF"
  afterdark-panel: "#261C3D"
  afterdark-signal: "#D6C9FF"
  afterdark-presence: "#FFB4D9"
typography:
  display:
    fontFamily: "Google Sans Flex"
    fontWeight: 730
  body:
    fontFamily: "Google Sans Flex"
    fontWeight: 400
rounded:
  glacier-panel: "20px"
  ember-panel: "18px"
  afterdark-panel: "24px"
  pill: "999px"
spacing:
  compact-gutter: "16px"
  expanded-gutter: "32px"
  panel: "20px"
components:
  glacier-panel:
    backgroundColor: "{colors.glacier-panel}"
    textColor: "#14324A"
    rounded: "{rounded.glacier-panel}"
    padding: "{spacing.panel}"
  ember-panel:
    backgroundColor: "{colors.ember-panel}"
    textColor: "#FFF2E9"
    rounded: "{rounded.ember-panel}"
    padding: "{spacing.panel}"
  afterdark-panel:
    backgroundColor: "{colors.afterdark-panel}"
    textColor: "#F4ECFF"
    rounded: "{rounded.afterdark-panel}"
    padding: "{spacing.panel}"
---

# Design System: Ghost Hunter

## Overview

One detector, three palettes. Hunt pairs the circular rolling-window scope with the readings and thresholds behind the current decision. Tune owns the room baseline, response estimate, detector settings, and appearance. Trials keeps the field protocol, signal audit, and limitations together.

## Color and shape

| Theme | Canvas gradient | Scope gradient | Signal / detection |
| --- | --- | --- | --- |
| Glacier | Linear ice blue to powder lavender | Linear ocean blue to deep navy | Cyan / amber |
| Ember | Linear rust to charcoal | Linear charcoal to copper | Peach / gold |
| Afterdark | Radial violet into midnight plum | Radial amethyst spotlight | Lilac / rose |

Gradients carry the atmosphere on the canvas, scope, and decision-window estimate. Evidence and controls use solid tonal panels, so their contrast holds as readings change. Pills mark compact controls and navigation selection; circular swatches preview each scope gradient in Tune. Freshness and presence use text as well as color.

## Type and icons

Google Sans Flex is bundled under the SIL Open Font License. The variable font's rounded axis softens headings and the dial readout; measurement values use tabular figures. Cupertino icons supply the navigation and action glyphs. Material controls provide keyboard focus, touch targets, and screen-reader semantics.

## Layout

Below `940dp`, the three destinations share a labeled bottom bar and swipeable pages. Wider windows use a labeled rail. Hunt, Tune, and Trials split into two columns at `824dp` of available content width. Page gutters are `16dp`, rising to `32dp` at `700dp` of available width, with content capped at `1260dp`.

## Motion and data

The dial's segments represent the detector's rolling window, read clockwise to the newest sample at the lower right. Stronger RSSI plots farther from the center. A new reading leaves a short echo; a detection onset leaves an outer mark on the scope and a mark on the RSSI history. The scale stays fixed across themes.

Theme changes take `360ms`. Expanded navigation uses a `240ms` shared-axis transition; adjacent compact pages slide in `260ms`. Calibration and signal-audit progress ease toward the current elapsed time. Reduced motion keeps state, progress, and plotted marks visible without animated transitions. The scope labels stale readings and stops echoing until data resumes.

The selected palette is saved locally. Browser builds label the simulated feed; Android uses the connected Wi-Fi network's RSSI.
