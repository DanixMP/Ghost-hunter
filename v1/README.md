# Ghost Hunter

Ghost Hunter is an Android-only Flutter experiment harness for detecting motion-like changes in the connected WiFi network's RSSI. It does not scan for networks and does not claim to identify a stationary person.

## Features

- Connected-network RSSI polling through `wifi_iot`
- Pure Dart rolling-variance detector with hysteresis and presence hold
- Persisted 20-second empty-room calibration
- Adjustable window, sensitivity, hold time, sound, and vibration
- Per-sample CSV logs with variance, thresholds, and state
- CSV sharing through the Android share sheet, including session settings and field outcomes
- Synthetic and CSV replay signal sources
- Two-minute device signal audit
- Persisted three-run field protocol for all five planned scenarios
- Responsive Material 3 UI for phone and expanded Android widths

## Run

```shell
flutter pub get
flutter run
```

The phone must be connected to a WiFi router or another phone's hotspot. Grant location access if Android requests it, place the detector phone still, and keep the screen open during an experiment.

## Architecture

```text
Android WiFi API -> SignalSource -> Detector -> AppController -> UI / CSV
                         ^
                         +-- FakeSignalSource (synthetic or CSV replay)
```

The detector and calibration code under `lib/detector/` contain no Flutter imports. Device APIs, persistence, sharing, and presentation remain outside the detector.

## Verification

```shell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

Physical testing cannot be replaced by automated tests. Follow [DEVICE_TESTING.md](DEVICE_TESTING.md) to measure the real RSSI delivery rate and complete the experiment table.

## Known Limitations

- Android devices expose connected-network RSSI at different rates.
- Repeated RSSI values do not prove that Android returned stale data; the signal may genuinely be stable.
- A stationary person may not be detected.
- Motion far from the direct phone-router path may be weak or missed.
- Environmental WiFi changes may create false positives.
