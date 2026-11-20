# Ghost Hunter: Project Plan

An **Android-only** Flutter app that detects human presence and motion by watching how the WiFi signal strength (RSSI) fluctuates. Phase 1 to 5 is a **test harness with almost no UI**. The themed UI comes last.

## 1. Goals

- Prove that RSSI variance can detect a person moving near the phone and the router.
- Build a detector that can be tested without the UI.
- Log all data so detection can be tuned offline.

**Non-goals:** iOS, heatmap, extra sensor modes, ESP32/CSI.

## 2. Key Constraints

| Constraint | Consequence |
|---|---|
| Phone must be a WiFi **client** | Needs a router, or a second phone acting as hotspot. |
| Scanning is throttled | Don't use `startScan`. Read the connected network's RSSI. |
| Reported RSSI may update slower than 1 Hz on some phones | **Measure the real update rate in Phase 1.** |
| RSSI is noisy | Use windowed variance, calibration, and hysteresis. |
| A person sitting perfectly still is hard to detect | Document as a known limitation. |
| Detection is best when a person crosses the line between phone and router | Test across a doorway or hallway. |

## 3. Architecture

```
Android WiFi API  ->  SignalSource  ->  Detector  ->  Debug screen + CSV logger
                      (RSSI stream)    (variance,
                                        threshold)
```

- **SignalSource:** abstract class with `RealSignalSource` (Android) and `FakeSignalSource` (CSV replay or synthetic data, so the detector can be tested on a laptop).
- **Detector:** pure Dart, no Flutter imports, fully unit-testable.
- **Logger:** writes every sample and state to CSV.

## 4. Folder Structure

```
lib/
  main.dart
  signal/    signal_source.dart, real_signal_source.dart, fake_signal_source.dart
  detector/  detector.dart, calibration.dart
  logging/   csv_logger.dart
  ui/        debug_screen.dart
test/
  detector_test.dart
```

## 5. Phases

### Phase 0: Setup
- [ ] `flutter create ghost_hunter` (Android target only)
- [ ] Packages: `wifi_iot` (or `network_info_plus`), `permission_handler`, `path_provider`, `share_plus`
- [ ] Manifest permissions: `ACCESS_WIFI_STATE`, `ACCESS_FINE_LOCATION`

### Phase 1: Signal reading (riskiest, do first)
- [ ] `RealSignalSource` reads the connected network's RSSI on a timer
- [ ] Debug screen shows raw RSSI, timestamp, samples per second
- [ ] Measure the true update rate over 2 minutes on a still table: ________
- [ ] If the package is unreliable, write a small Kotlin platform channel around `WifiManager`

**Exit:** stable RSSI stream with a known update rate.

### Phase 2: Detector (pure Dart)
- [ ] Rolling window (start around 10 samples)
- [ ] Variance compared to a threshold, with **hysteresis** (higher to turn ON, lower to turn OFF)
- [ ] Presence hold: stay ON for N seconds after the last motion
- [ ] Unit tests: flat signal gives ABSENT, noisy burst gives PRESENT, burst ends gives ABSENT after the hold

**Exit:** unit tests pass.

### Phase 3: Calibration
- [ ] "Calibrate empty room" button: record 20 to 30 seconds, compute baseline variance
- [ ] Threshold = baseline x multiplier (start at 3 to 5x, adjustable)
- [ ] Save calibration locally

### Phase 4: Test harness UI (one screen)
- Big text: `ABSENT` / `PRESENT`
- Live numbers: RSSI, variance, threshold, samples/sec
- Sliders: window size, threshold multiplier, hold time
- Buttons: Calibrate, Start/Stop logging, Export CSV

### Phase 5: Real-world experiments
Run each 3 times and record the result.

| # | Scenario | Expected | Result |
|---|---|---|---|
| 1 | Empty room, phone still on table | ABSENT | |
| 2 | Walk across the line between phone and router | PRESENT | |
| 3 | Walk in a far corner | Weak or no detection | |
| 4 | Person sits still | Likely missed (known limit) | |
| 5 | Two phones: A hotspot, B detector, walk between | PRESENT | |

Export the CSVs, plot them in Python, and tune window, threshold, and hold time from real data.

### Phase 6: Ghost Hunter theme (last)
- [ ] Spooky UI and "PRESENCE DETECTED" alert
- [ ] Sound and vibration on detection
- [ ] Sensitivity slider shown as "Spirit sensitivity"

## 6. Testing Strategy

- **Unit tests:** detector and calibration
- **Replay tests:** recorded CSVs through `FakeSignalSource`
- **Manual tests:** the Phase 5 table
- **Report metrics:** detection rate when crossing, false positives in empty-room runs, response delay, known limitations

## 7. Risks and Fallbacks

| Risk | Fallback |
|---|---|
| Package doesn't give reliable RSSI | Kotlin platform channel |
| RSSI updates too slowly | Longer window, two-phone setup, or another phone model |
| Too noisy | Add a moving-average or median filter before the variance |
| Unreliable in the classroom | Demo with the controlled doorway setup and report limits honestly |

## 8. Related Work (cite in the report)

- SenseWave (Flutter, RSSI variance, FFT and Kalman filtering)
- Wi-Fi Motion Radar (Android, RSSI variance)
- Ripple (open-source ESP project with calibrated variance threshold and hysteresis)
- Sigg et al., *Passive, Device-Free Recognition on Your Mobile Phone*, MobiQuitous 2013

## 9. Definition of Done

- [ ] Detector unit tests pass
- [ ] Real RSSI read with a measured update rate
- [ ] Calibration works and persists
- [ ] CSV export works
- [ ] Phase 5 table filled with real results
- [ ] Known limitations written down
