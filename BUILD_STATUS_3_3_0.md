# Build status — DartAi CAD/CAM 3.3.0

- Source baseline: v3.2.0 Android project, 254 text-source files recovered.
- New dedicated adapter Python tests: 8/8 passed.
- Regression tests from NC v3.1/v3.2 and AI/profile modules: 44/44 passed.
- Total Python test result: 52/52 passed.
- Catalog validators: PASS; global SQLite rebuilt from JSON and integrity checked.
- Native C++17 build and CTest: PASS, 1/1.
- JavaScript syntax and v3.3 preview HTML parsing: PASS.
- Flutter/Dart formatting, analysis, unit tests and APK build: NOT RUN (Flutter/Dart SDK absent).
- OEM qualification, machine simulation, physical dry-run and production NC release: NOT DONE.

The new Dart service and four Flutter tests are included in source but require a configured Flutter environment for compilation and execution.
