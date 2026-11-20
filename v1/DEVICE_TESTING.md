# Physical Device Test Protocol

These checks require a real Android phone and router or second-phone hotspot. Do not replace pending results with synthetic values.

## Preparation

1. Install the debug APK or run the app with `flutter run`.
2. Connect the detector phone to a stable WiFi router or hotspot.
3. Disable battery saver for the run and keep the app visible.
4. Place the phone still and note the phone model, Android version, router or hotspot, distance, and room layout.
5. Tap **Calibrate empty room**, leave the room undisturbed for 20 seconds, and confirm a baseline appears.
6. Tap **Start logging** before every trial and **Stop logging** afterward.

## Signal Audit

1. Leave the phone still for the full run.
2. Open **Two-minute signal audit** and tap **Run two-minute audit**.
3. Record both reported values:

| Device and setup | Delivered samples/sec | Changed readings/sec | Notes |
|---|---:|---:|---|
| Pending physical run | | | |

Delivered samples measure app polling completions. Changed readings are a conservative observation of RSSI changes, not a guaranteed hardware refresh rate.

## Motion Experiments

Run every scenario three times. Record the result in the app's **Field protocol** and retain each CSV.

| Scenario | Expected | Run 1 | Run 2 | Run 3 |
|---|---|---|---|---|
| Empty room, phone still | ABSENT | Pending | Pending | Pending |
| Walk across phone-router line | PRESENT | Pending | Pending | Pending |
| Walk in a far corner | Weak or no detection | Pending | Pending | Pending |
| Person sits still | Likely missed | Pending | Pending | Pending |
| Phone A hotspot, phone B detector, cross path | PRESENT | Pending | Pending | Pending |

## Report Metrics

- Detection rate for path crossings: detected runs / completed crossing runs
- Empty-room false-positive rate: PRESENT runs / completed empty-room runs
- Response delay: first movement time to first PRESENT sample in CSV
- Recovery delay: movement end to ABSENT after the configured hold
- Calibration baseline, multiplier, window size, and hold time
- Known misses, environmental changes, and any interrupted trials

Export CSV files with **Export CSV**. A valid report identifies physical measurements separately from replay or synthetic tests.
