# Ghost Hunter

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter with pure Dart detection logic and Android WiFi access through `wifi_iot`.

## Users

Students and experimenters evaluating whether connected-network WiFi RSSI variance can indicate nearby human motion.

## Product Purpose

Ghost Hunter records connected-network RSSI, calibrates an empty-room baseline, detects motion-like variance, and exports evidence for offline analysis. Success means the detector is testable without the UI and real-world performance can be reported honestly.

## Positioning

The app is an auditable experiment harness rather than a supernatural claim: every presence state is tied to visible signal measurements, calibration, and exportable CSV data.

## Operating Context

The phone remains connected to a router or second-phone hotspot and is placed still. Tests are strongest when a person crosses the line between the phone and access point.

## Capabilities and Constraints

- Android for real Wi-Fi measurements; Chrome previews the interface with simulated readings.
- Reads the current WiFi connection's RSSI without active network scans.
- Uses rolling variance, calibrated thresholds, hysteresis, and a presence hold.
- Supports synthetic and CSV replay signal sources for laptop testing.
- Persists calibration and detector settings locally.
- Logs samples and experiment outcomes to CSV for sharing.
- Provides Educational, Paranormal Field Tool, and Cinematic Ghost Hunt themes over the same detector behavior.
- Device RSSI refresh rates vary and must be measured on real hardware.
- A stationary person and motion far from the phone-router path may not be detected.

## Brand Commitments

The product name is Ghost Hunter. Educational is the default interface and explains detector decisions. Paranormal Field Tool and Cinematic Ghost Hunt are selectable presentation themes. Themed language may be spooky, but evidence, limitations, errors, and controls remain literal and clear.

## Evidence on Hand

The project plan is `../GHOSTHUNTER_Plan.md`. Initial device testing found that passing and sustained presence can trigger detection, but detection should be more aggressive and perceived latency may come from sample delivery or rolling-window duration. No numeric device measurements have been supplied, so they must not be fabricated.

## Product Principles

- Show the measurement behind every state.
- Keep detection logic independent and reproducible.
- Prefer clear field controls over decorative effects.
- Record limitations and failed trials as carefully as successful ones.
- Never present synthetic or pending data as measured evidence.

## Accessibility & Inclusion

Presence state must never rely on color alone. Controls use Material semantics, scalable text, and Android-sized touch targets.
