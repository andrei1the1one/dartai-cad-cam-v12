# Validation results — 1.4.0

Date: 2026-12-01

## Passed
- `python scripts/validate_catalogs.py`: passed — 62 material records, 34 tooling families, 25 machine profiles and 232 matching Romanian/English translation keys.
- JSON parse check: all JSON assets and configuration files parsed successfully.
- Relative Dart import path check: all relative imports resolve to files in the project tree.
- SQLite smoke test: schema shape, catalog seeding, tool-magazine insert and language setting insert passed in a Python SQLite validation harness.
- Native C++ CMake build: succeeded.
- Native C++ CTest: 1/1 test passed.
- Preview JavaScript syntax check (`node --check`): passed.
- ZIP integrity: verified at packaging time.

## Not run / not claimed
- Flutter `pub get`, `dart format`, `flutter analyze` and `flutter test` were not executed because the Flutter/Dart SDK is not installed in this build environment.
- Android APK and Windows release builds were not produced.
- No physical USB device transfer was tested.
- No NC output from the new materials/machine/tool setup module was generated. The setup export is JSON only.
- No physical CNC dry-run, collision simulation or machine verification was performed.
