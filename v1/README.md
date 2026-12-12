# Ghost Hunter

Ghost Hunter is a Flutter experiment harness for detecting motion-like changes in the connected WiFi network's RSSI on Android. Chrome runs a simulated preview. The app does not scan for networks or claim to identify a stationary person.

## Features

- Connected-network RSSI polling through `wifi_iot`
- Pure Dart rolling-variance detector with hysteresis and presence hold
- Persisted 20-second empty-room calibration
- Adjustable window, sensitivity, and hold time, with sound and vibration alerts on Android
- Per-sample CSV logs with variance, thresholds, and state
- CSV sharing through the Android share sheet, including session settings and field outcomes
- Synthetic and CSV replay signal sources
- Two-minute device signal audit
- Persisted three-run field protocol for all five planned scenarios
- Hunt, Tune, and Trials navigation that adapts from phone bar to expanded rail
- Three persistent gradient themes in **Tune → Interface theme**: Glacier, Ember, and Afterdark
- Cupertino icons, rounded Google Sans Flex typography, and a circular rolling scope that echoes incoming readings and marks detections
- Compact page swipes, wide-screen transitions, and animated capture progress that respect reduced-motion settings
- Live sample freshness, measured window span in Hunt, and an estimated response time in Tune

## Run

```shell
flutter pub get
flutter run
```

The phone must be connected to a WiFi router or another phone's hotspot. Grant location access if Android requests it, place the detector phone still, and keep the screen open during an experiment.

### Browser preview

```shell
flutter run -d chrome
```

Browsers cannot read connected-network RSSI, so the web build substitutes `DemoSignalSource` (`lib/signal/demo_signal_source.dart`): a quiet synthetic baseline broken by periodic motion bursts. Calibration, detection, themes, and the CSV export flow all run normally; CSVs are downloaded through the browser instead of written to app storage, and permission prompts are skipped. This build is for UI work and demos only, not for measurements.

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
