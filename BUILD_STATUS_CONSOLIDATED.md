# Build status — consolidated recovery, 2026-12-10

## Passed in this environment
- Python test suites: 9/9 PASS (67 individual tests across the recovered suites).
- Material/tool/machine catalog validation: PASS (62 materials, 34 tool families, 25 discovery profiles).
- Global CNC catalog: PASS (29 manufacturers, 37 families, 26 models, 8 variants, 49 controller records, 16 axes, 16 sources, 46 evidence records).
- Postprocessor registry validation: PASS (68 records; 2 integrated emitters; no duplicate IDs).
- Global SQLite catalog regenerated from JSON: 227 records.
- Native C++17 CMake build: PASS.
- Native CTest: PASS, 1/1.
- AppsGeyser HTML inline JavaScript syntax: PASS (Node.js `--check`).

## Not run / not passed
- `validate_machine_profile_v2_8.py`: reports `No machine profiles found`; only a template is present.
- Flutter/Dart format, analyze, unit tests, Android APK and Windows EXE: NOT RUN because Flutter/Dart SDK is unavailable in this environment.
- No physical CNC, OEM post qualification, controller simulation, full kinematic collision simulation, or production dry-run was performed.

## Release classification
Source package and web preview are prepared. This is not an APK release and not a production-qualified CAM release.
