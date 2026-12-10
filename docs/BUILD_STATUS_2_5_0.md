# Build status — DartAi CAD/CAM 2.5.0 Android-only

Date: 2026-12-08

## Passed in this packaging environment

- Source archive extraction: 173 source files recovered from the saved v2.4 source export.
- Material/tool/machine catalog validator: PASS (62 materials, 34 tool families, 25 discovery profiles, 232 bilingual keys).
- Global CNC JSON/SQLite validator: PASS (29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence records).
- SQLite `PRAGMA integrity_check`: PASS (`ok`). The v2.4 source export contained a zero-byte global SQLite file; it was rebuilt from the bundled JSON catalog and verified against the expected record counts.
- Universal capability catalog validator: PASS (68 profiles, 2 inherited emitters, no duplicate IDs).
- Native C++17 CMake build: PASS.
- Native CTest: PASS, 1/1 test target.
- ZIP integrity: PASS after packaging.

## Authored but not executed here

- Four new Dart tests for Job IR binding, tool mismatch/missing preview and 2.5D height-field simulation.
- `dart format`, `flutter analyze`, `flutter test`.
- Android Gradle build and release APK.

The current environment has no Flutter or Dart executable and no Android SDK/Gradle toolchain, so no APK is claimed as built. The Android-only GitHub Actions workflow creates Android platform scaffolding, runs Flutter checks/tests and builds/uploads `app-release.apk`.

## Not implemented / not certified

- Full B-rep/voxel solid simulation, machine kinematics, fixture/holder collision detection.
- New machine-specific NC postprocessors or production NC release integration.
- Physical CNC dry-run, OEM validation or collision-free certification.
- Windows, macOS, Linux, iOS or web build targets in this release branch.
