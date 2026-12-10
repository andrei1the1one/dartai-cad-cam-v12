# Build status – v0.7.0

- ZIP archive integrity: verified with `unzip -t`.
- C++ native core: configured and compiled with CMake/G++; CTest 1/1 passed.
- Flutter/Dart analyzer and Flutter tests: not run; Flutter and Dart SDK are not installed in the build environment.
- Rust tests: not run; Cargo/Rust SDK is not installed in the build environment.
- Android APK / Windows EXE: not built.
- Offline AI: Dart transport/service code added and wired into the existing drawing extractor's Ollama image path; actual inference requires separately installed local server and downloaded vision model.
- OCR engine: documented integration target, not packaged or embedded.
- CAD kernel: FreeCAD/OCCT integration remains external/not linked.
- Postprocessors: existing Haas/Victor implementations retained. Other families are catalog entries or external-engine candidates, not completed/validated posts.
