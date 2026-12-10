# Build status — DartAi CAD/CAM v12.0.0

- Source package assembled for GitHub Actions / Android APK.
- Python catalog validation passed: 62 materials, 34 tool families, 25 machine profiles; global catalog and universal catalog checks passed.
- Python regression suites passed: NC v3.3 dedicated posts, NC v3.2, NC v3.1, AI Copilot v2.9, machine profile v2.8, AI v3, AI v4.1 preflight.
- Added Dart unit tests for AI Workbench v12 setup and safety rules.
- Dart/Flutter executables are not installed in the authoring environment. `dart format`, `flutter analyze`, `flutter test` and APK compilation have not been executed locally. GitHub Actions performs these checks and builds the release APK.
- No installable APK is included in this source ZIP; it is produced as a GitHub Actions artifact after a successful workflow run.
