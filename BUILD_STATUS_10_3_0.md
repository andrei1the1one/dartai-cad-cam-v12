# Build status — DartAi v10.3.0

- Python validation: 67/67 tests PASS.
- JSON assets: PASS.
- Catalog validation: PASS.
- Flutter/Dart compilation: NOT RUN — SDK absent in generation environment.
- Android APK: NOT BUILT.
- Windows EXE: NOT BUILT.

Build locally with Flutter 3.38.6+ / Dart 3.10.7+:
- Android: `bash scripts/build_android.sh`
- Windows: `powershell -ExecutionPolicy Bypass -File scripts/build_windows.ps1`

Embedded AI requires a compatible local GGUF model. Vision additionally requires a compatible multimodal projector.
