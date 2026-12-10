# DartAi CAD/CAM 2.5.0 — 2026-12-08

## Android-only scope
- CI and build documentation now target Android APK only.
- Removed desktop-only SQLite FFI dependency and Windows-specific startup setup.
- Added Android CAM workspace route and RO/EN labels.

## CAM integration
- Bound CAM preview to Manufacturing Job IR operation IDs and exact tool IDs.
- Added strategy-to-operation compatibility checks.
- Added tool diameter consistency checks.
- Missing, duplicate, mismatched or unsupported CAM bindings block continuation.
- Added a bounded 2.5D height-field stock-removal approximation with overcut/out-of-stock sample reporting.

## Catalog integrity repair
- Rebuilt the empty (0-byte) global CNC SQLite database from the bundled JSON catalog.
- Verified expected row counts and SQLite integrity.

## Limitations
- No new NC postprocessor.
- No solid B-rep, full kinematic simulation or real collision detection.
- No physical CNC qualification or production certification.
- Flutter/Dart tests and APK build are pending execution in an Android Flutter environment.
