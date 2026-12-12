# Ghost Hunter

**A Wi-Fi motion experiment you can inspect, tune, and replay.**

Ghost Hunter is a Flutter app that tests whether motion near an Android phone changes the strength of its connected Wi-Fi signal. The app shows the readings behind each decision, lets you calibrate for an empty room, and exports CSV files for offline analysis. Chrome runs the same detector with simulated readings so you can try the interface without a phone.

[Quick start](#quick-start) · [Detector](#how-detection-works) · [Field experiments](#run-a-field-experiment) · [CSV exports](#csv-exports) · [Build and test](#build-and-test)

![Ghost Hunter's desktop Hunt screen in Afterdark, showing the circular signal scope, live readings, and a marked detection interval on the RSSI chart](docs/images/hunt-desktop.webp)

*The Hunt screen in Chrome. The readings and detection shown here are simulated.*

## Quick start

Install [Git](https://git-scm.com/downloads) and the [Flutter SDK](https://docs.flutter.dev/install). Use a Flutter SDK with Dart `^3.10.8`. The project was verified with Flutter `3.38.9` and Dart `3.10.8`. Run `flutter doctor` to check your setup.

```sh
git clone https://github.com/DanixMP/Ghost-hunter.git
cd Ghost-hunter/v1
flutter pub get
```

Run the remaining Flutter commands from `v1/`.

### Try the simulated feed in Chrome

With Chrome installed, run:

```sh
flutter run -d chrome
```

Open **Hunt** and watch the scope update. The demo alternates quiet periods with synthetic bursts so you can try calibration, detector tuning, and logging. The app labels this feed **Simulated** and disables sound and vibration alerts in the browser.

### Measure live Wi-Fi on Android

Set up the [Android toolchain](https://docs.flutter.dev/platform-integration/android/setup), enable USB debugging on a physical phone, and connect it to your computer. Connect the phone to a router or a second phone's hotspot and grant location access if prompted.

```sh
flutter devices
flutter run -d <android-device-id>
```

Replace `<android-device-id>` with the ID reported by `flutter devices`. For an installable debug APK, see [Build and test](#build-and-test). Use a physical phone for signal measurements; an emulator is useful for checking the UI.

## Explore the app

| Screen | What you can do |
| --- | --- |
| **Hunt** | Read RSSI in dBm, watch the rolling scope and recent signal history, and see the variance, trigger threshold, and sample rate behind the decision. Start and stop logging and export the latest session. |
| **Tune** | Capture a 20-second empty-room baseline, adjust sensitivity, rolling window and hold time, and see how long it may take to fill the window at the current sample rate. |
| **Trials** | Compare delivered and changed readings in a two-minute signal audit. Record three outcomes for each of the five field scenarios. |

Compact layouts use a labeled bottom bar and swipe navigation. Wider layouts use a side rail. The scope echoes new readings, marks detections, and labels stale readings. The interface uses Cupertino icons and rounded Google Sans Flex, and honors reduced-motion settings.

![Three circular scopes: cyan Glacier, copper Ember, and violet Afterdark](docs/images/scope-themes.webp)

Choose **Glacier** (default, ice blue and cyan), **Ember** (copper and charcoal), or **Afterdark** (violet and midnight plum) in **Tune → Interface theme**. Your choice is saved locally and does not change the detector. See the [design system](v1/DESIGN.md) for the palettes, typography, and motion details.

## How detection works

**RSSI** is the received signal strength indicator. On Android, Ghost Hunter asks for the current Wi-Fi connection's RSSI about every 500 ms; it does not scan nearby networks. That polling interval is a request cadence. The phone and network determine how often the reported value actually changes.

1. **Fill the window.** The [Dart detector](v1/lib/detector/detector.dart) collects the most recent RSSI readings. Until the window fills, the state is `warmingUp` and variance is unavailable.
2. **Estimate normal variation.** [Empty-room calibration](v1/lib/detector/calibration.dart) averages the population variance across full windows captured during the 20-second run. The on-threshold is `max(baseline variance × multiplier, 0.25 dBm²)`. Before calibration, the default on-threshold is `4.0 dBm²`.
3. **Trigger and clear presence.** A full window at or above the on-threshold sets `present`. Each such window refreshes the hold timer. The state returns to `absent` once variance drops below 60% of the on-threshold and the hold time has elapsed. This gap between thresholds is hysteresis; it keeps the state from flipping near a single cutoff.

| Setting | Default | Effect |
| --- | --- | --- |
| Rolling window | 10 readings (range: 5–60) | Shorter windows can react sooner. Longer windows spread the decision over more readings. |
| Sensitivity | 4× baseline (multiplier range: 2×–8×) | Raising sensitivity lowers the multiplier, so smaller changes can trigger detection. |
| Presence hold | 5 seconds (range: 0–20) | A longer hold keeps the presence state active after the last above-threshold window. |

Recalibrate after changing the window size or moving the phone or access point. A stationary person or motion far from the phone–router path can be missed, and ordinary Wi-Fi fluctuations can trigger detection. `present` is a signal-variance decision, not proof that someone is there.

## Run a field experiment

1. **Fix the setup.** Put the connected Android phone on a stable surface. Note the phone model, Android version, access point, distance, and room layout. Keep the app visible throughout the run.
2. **Calibrate.** In **Tune**, tap **Calibrate empty room**. Leave the room undisturbed for 20 seconds and confirm that a baseline was saved.
3. **Audit the feed.** In **Trials**, tap **Run two-minute audit**. Record both delivered samples per second (successful readings) and changed readings per second (values different from the previous sample). A repeated value can mean the signal was stable; the change rate does not establish a hardware refresh rate.
4. **Record each trial.** In **Hunt**, tap **Start logging**, perform the scenario, then tap **Stop logging**. Record the outcome in **Trials → Field protocol** and export the CSVs before logging the next run. Run each scenario three times.

| Scenario | Procedure | Expected result |
| --- | --- | --- |
| Empty room | Leave the connected phone still in an undisturbed room. | `ABSENT` |
| Cross the signal path | Walk between the phone and the router or hotspot. | `PRESENT` |
| Walk in a far corner | Move away from the direct phone–router path. | Weak or no detection |
| Sit still | Remain motionless near the monitored area. | Likely missed |
| Two-phone hotspot | Connect phone B to phone A's hotspot and cross the path between them. | `PRESENT` |

Treat these expectations as hypotheses. Note when motion begins and ends if you plan to measure response and recovery delays. Report the detection rate for path crossings, the false-positive rate for empty-room runs, and the device and settings used. The [physical device protocol](v1/DEVICE_TESTING.md) has worksheets for recording real outcomes separately from simulation or replay.

## CSV exports

After you stop logging, **Hunt → Export CSV** opens Android's share sheet or downloads both files in Chrome. Android keeps sample logs in app storage; save the browser downloads before reloading because sample logs there are held in memory. Settings, calibration, the last completed audit, and trial outcomes are saved locally across launches.

| File | Contents |
| --- | --- |
| `ghost_hunter_<UTC timestamp>.csv` | One row per reading: UTC `timestamp`, `rssi` in dBm, rolling `variance` and on/off thresholds in dBm², `state`, `window_fill` from 0 to 1, and `source`. Also includes the window size, hold time, multiplier, baseline variance, and calibration timestamp captured at the start of logging. |
| `field_trial_results.csv` | All 15 run slots, including pending entries, with `scenario`, `expected`, `run` (1–3), and `outcome` (`pending`, `detected`, `notDetected`, or `inconclusive`). |

Use `source` to distinguish Android readings (`android_wifi`) from the browser feed (`demo_wifi`) and injected replay (`replay`). In the sample CSV, `variance` is blank during warm-up and calibration fields are blank when no baseline exists. See [CsvLogger](v1/lib/logging/csv_logger.dart) for the exact column names and order.

## Project structure

Each signal source emits timestamped RSSI readings. `AppController` feeds them to the pure Dart detector, publishes the decisions to the UI, and passes results to the CSV logger while a session is active.

```mermaid
flowchart TD
    accTitle: From Wi-Fi reading to result
    accDescr: The controller reads samples from Android, Chrome, or replay and sends them to the same detector. It publishes the decisions to the screens and the CSV logger during recording.
    android["Android Wi-Fi RSSI"] --> signal["SignalSource"]
    chrome["Chrome simulation"] --> signal
    replay["Synthetic input or CSV replay"] --> signal
    signal --> controller["AppController"]
    controller <-->|Samples and decisions| detector["Rolling-variance detector"]
    controller --> screens["Hunt, Tune, and Trials"]
    controller --> logger["CSV logger"]
```

| Path | Responsibility |
| --- | --- |
| [`v1/lib/signal/`](v1/lib/signal) | Android polling via `wifi_iot`, browser simulation, sample rate tracking, and `FakeSignalSource.fromCsv` for tests and development. Replay uses the CSV's `rssi` values at a configurable interval. |
| [`v1/lib/detector/`](v1/lib/detector) | Rolling variance, calibration, hysteresis, and the presence hold. These modules do not depend on Flutter. |
| [`v1/lib/app/`](v1/lib/app) and [`v1/lib/persistence/`](v1/lib/persistence) | App lifecycle, capture coordination, theme setup, and local preferences. |
| [`v1/lib/logging/`](v1/lib/logging) | CSV schemas and platform-specific storage and export. |
| [`v1/lib/ui/`](v1/lib/ui) | The three screens, responsive navigation, scope, and history chart. |
| [`v1/test/`](v1/test) | Detector, calibration, replay, controller, settings, and widget tests. |

## Build and test

From `v1/` after `flutter pub get`:

```sh
flutter analyze
flutter test
```

| Target | Build command | Output |
| --- | --- | --- |
| Android debug APK | `flutter build apk --debug` | `v1/build/app/outputs/flutter-apk/app-debug.apk` |
| Chrome preview | `flutter build web --no-web-resources-cdn` | `v1/build/web/` |

To try the built web preview, serve `build/web/` over HTTP. With Python 3 installed, run `python -m http.server 8080 --bind 127.0.0.1 --directory build/web` from `v1/` and open `http://127.0.0.1:8080/`.

## Troubleshooting

| What you see | What to check |
| --- | --- |
| No connected Wi-Fi signal | Connect the Android phone to the router or hotspot, check the app's location permission in Android settings, and tap **Retry**. |
| Readings arrive but rarely change | Run the signal audit and compare the two rates. Try a different device or setup if few changes are visible during a controlled crossing. |
| Calibration receives too few samples | Confirm readings are fresh, keep the app visible, and try again. Calibration needs enough samples to fill at least one window. |
| A capture stops when you leave the app | Return to the app and restart the capture for a continuous run. |
| Chrome is missing from `flutter devices` | Check that Chrome is installed and that `flutter doctor` detects it. See the [Flutter web setup guide](https://docs.flutter.dev/platform-integration/web/setup). |

## Project notes

- [Original project plan](GHOSTHUNTER_Plan.md) · [Physical device protocol](v1/DEVICE_TESTING.md) · [Design system](v1/DESIGN.md)
- To [report an issue](https://github.com/DanixMP/Ghost-hunter/issues), include the platform, Flutter version, signal source, and steps to reproduce it. A simulated or replay trace is useful when the issue does not require live Wi-Fi.
- The bundled Google Sans Flex font uses the [SIL Open Font License](v1/assets/fonts/GoogleSansFlex-OFL.txt). The repository does not declare a project-wide license.
