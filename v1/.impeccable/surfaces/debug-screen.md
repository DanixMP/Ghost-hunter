# Ghost Hunter App Shell

Mode: Operate. Audience: students and experimenters running an RSSI motion trial on Android. Job: detect presence, understand each decision, tune the detector, and record repeatable trials without mixing those tasks into one long screen.

## Direction contract

**THESIS:** A detector decision should be legible beside the exact signal window that produced it. Hunt pairs a circular signal scope with a practical evidence and capture panel.

**OWN-WORLD:** Rounded Google Sans Flex, Cupertino glyphs, and circular controls tie together three palettes. Glacier has a light blue canvas and a cool cyan scope; Ember moves from warm copper to charcoal; Afterdark puts a violet spotlight against midnight plum. Warm detection marks sit apart from the regular signal in each palette.

**STORY:** Read the state and its cause, start or export a capture, then inspect signal history. Tune owns calibration and response; Trials owns the audit and recorded outcomes. The browser labels its synthetic source at all times.

**FIRST VIEWPORT:** Hunt puts the live detector state beside a circular signal plot. The evidence table and recording actions sit to the right when there is room, with RSSI history below. Compact widths stack the same information above a labeled bar.

**FORM:** The requested circular, gradient UI builds on the rolling-window layout from `seed:84b70ae09c7be21d`. Read time clockwise along the dial's segmented rim. New readings leave a brief echo and detection onsets receive a separate mark. Reduced motion retains the marks and labels.

**FINISH:** Check the scope, controls, and palette changes at desktop and compact widths, including with reduced motion. Record shared rules in `DESIGN.md`.

## Constraints

- Android Material 3 navigation and controls.
- Glacier is the default and explains live decisions.
- Themes alter presentation only, never detector calculations or evidence.
- Color never carries presence or freshness state alone.
- No fabricated physical measurements.
