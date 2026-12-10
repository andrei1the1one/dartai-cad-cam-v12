# DartAi CAD/CAM 2.3.0 — Stage 2.3 audit

Date: 2026-12-08

## Baseline
- Reconstructed from the user's saved 2.2.0 source export (160 source files extracted).
- Preserved the 2.2.0 catalog, controller registry, native C++ core, Flutter UI, database and existing limited turning emitters.

## Stage 2.3 changes
- Added deterministic machine/controller/options fingerprinting.
- Added explicit postprocessor maturity levels and qualification evidence model.
- Added separate preview and NC-release decisions.
- Added four focused Dart tests.
- Updated app package version to 2.3.0+23.

## Safety behavior
- Unknown/catalog-only adapters cannot pass the preview gate.
- Source-derived/unverified adapters cannot release production NC.
- Any mismatch in machine fingerprint blocks release.
- NC release requires exact-machine sample review, simulation review, approval, fixture tests and `machineVerified` status.

## Not claimed
- No new executable machine-specific postprocessor was added.
- Existing Haas DS-30Y and Victor Vturn A26Y emitters remain limited X/Z subsets and not industrially certified.
- The new qualification service is not yet wired into every legacy NC export path.
- Flutter/Dart tests and Android/Windows builds are not claimed unless run in a Flutter environment.
- No physical machine dry-run or production approval was performed.
