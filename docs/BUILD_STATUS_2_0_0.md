# DartAi CAD/CAM 2.0.0 — Build status

Date: 2026-12-01

## Carried forward from 1.4.0
- Flutter UI and Romanian/English localization.
- SQLite local-first storage and catalogs: 62 materials, 34 tooling families, 25 machine/controller discovery profiles.
- Manufacturing setup, tool inventory, drawing review, Manufacturing Job IR, FreeCAD bridge and legacy turning workflow.
- Two limited X/Z turning emitters: Haas DS-30Y and Victor Vturn A26Y / Fanuc 0i-TF.

## Added in 2.0.0 source increment
- Native C++ `dartai_nc_preflight` API with structural checks for O-number, M30/M02 terminator, balanced parenthesis comments and unresolved executable placeholders.
- Explicit universal-CNC capability matrix: technology adapters remain separate; no generic fallback postprocessor.
- Industrial release gate documentation and bilingual interactive architecture preview.
- Validation script `scripts/validate_v2.sh`.

## Verified in this environment
- CMake/G++ native build: passed.
- CTest native test target: 1/1 passed (includes positive and negative preflight assertions).
- Catalog validation: passed (62/34/25 and 232 matching translation keys).
- Capability matrix JSON parse: passed.
- Preview JavaScript syntax check: passed when Node is available.
- ZIP integrity: verified at packaging.

## Not verified / not delivered as completed
- Flutter `pub get`, `dart format`, `flutter analyze`, `flutter test`.
- Android APK and Windows EXE/MSIX builds.
- Native C++ preflight is an API in the native library; it is not yet wired through Flutter FFI to the result screen.
- OCCT/FreeCAD kernel packaging, general CAM engine, full machine kinematics, collision simulation and all non-turning postprocessors.
- Physical machine dry-run or OEM certification.

A successful structural preflight does not certify NC correctness or machine safety. Production use requires exact machine configuration, OEM documentation, independent machine-aware simulation and controlled dry-run.
