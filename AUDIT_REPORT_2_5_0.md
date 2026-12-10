# DartAi CAD/CAM 2.5.0 — Android-only audit

Date: 2026-12-08

## Baseline
- Recovered the 173-file v2.4.0 source export from the user's Library.
- Preserved Flutter/Dart UI, catalogs, Manufacturing Job IR, CAM preview engine, native C++ core, tests, controller data and v2.3 postprocessor qualification model.

## Stage 2.5 changes
- Added `CamJobPipeline` to bind preview paths to Manufacturing Job IR operation IDs and tool IDs.
- Added CAM strategy/operation compatibility and tool-diameter matching checks.
- Added a bounded 2.5D height-field stock-removal simulator for milling preview paths.
- Added an Android CAM workspace route and bilingual labels.
- Updated app version to `2.5.0+25`.
- Removed desktop SQLite FFI dependency and desktop-specific database startup logic.
- Replaced cross-platform CI with Android-only Flutter analysis, tests and APK build workflow.
- Rebuilt the global CNC SQLite file because the v2.4 source export contained a zero-byte SQLite artifact; regenerated database was verified against JSON row counts.

## Validation performed
- Material/tool/machine catalog validator: PASS (62/34/25; 232 bilingual keys).
- Global CNC JSON/SQLite validator: PASS (29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence records).
- SQLite integrity: PASS (`ok`).
- Universal capability catalog validator: PASS (68 profiles, 2 inherited emitters, no duplicate IDs).
- Native C++17 CMake build: PASS.
- Native CTest: PASS, 1/1.
- Android CI YAML parse: PASS.
- Modified Dart source delimiter/static scan: PASS.
- Existing preview JavaScript syntax checks: PASS.
- ZIP integrity: PASS.

## Not executed
- Flutter/Dart SDK is unavailable in the packaging environment.
- `dart format`, `flutter analyze`, `flutter test` were not executed.
- Android Gradle build, APK generation and installation on a physical Android device were not executed.
- No physical CNC dry-run, OEM validation, postprocessor qualification or collision certification was performed.

## Release decision
This is an Android-targeted source release with a CAM Job IR binding layer and an approximate 2.5D stock-removal preview. It is not a production-certified CAD/CAM system. Preview moves are not executable NC. Existing Haas DS-30Y and Victor Vturn A26Y/FANUC 0i-TF emitters remain limited X/Z subsets and unverified on physical machines.
