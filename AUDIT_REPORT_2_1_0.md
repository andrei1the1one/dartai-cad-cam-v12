# DartAi CAD/CAM 2.1.0 — Reconstruction audit

Date: 2026-12-08

## Recovered baseline
- Restored the industrial source archive `DartAi_CAD_CAM_v2.0.0_Industrial_Source.zip` (182 entries; ZIP integrity passed).
- Preserved the Flutter/Dart app, native C++ core, tests, local catalogs, ManufacturingJob IR, drawing review, FreeCAD bridge, release gates and historical references.
- Integrated the CNC Global Database v2.2 Stage 3 archive (14 entries; ZIP integrity passed).

## Changes in this reconstruction
- App version set to 2.1.0+21.
- Bundled normalized CNC SQLite reference DB and denormalized JSON read model as offline assets.
- Local app DB schema raised to v3 with a `global_machine_catalog` table.
- Catalog initialization imports 26 model records idempotently.
- Machines screen now separates inherited project machine profiles from the searchable global discovery catalog.
- HTML preview updated with a searchable 26-model index and database counts.
- Added `scripts/validate_global_catalog.py` and integrated it into `scripts/validate_v2.sh`.

## Validation performed
- ZIP integrity: PASS for both input archives.
- Native C++17 CMake build: PASS.
- CTest: PASS, 1/1 test target.
- Existing materials/tools/machine catalog validator: PASS (62 materials, 34 tool families, 25 discovery profiles; 232 bilingual keys).
- Global CNC JSON/SQLite cross-check: PASS (25 manufacturers, 37 families, 26 models, 8 variants, 10 controllers, 16 axes, 4 sources, 8 evidence records).
- Bundled SQLite `PRAGMA integrity_check`: PASS (`ok`).
- Preview JavaScript syntax checks: PASS.

## Not run / not claimed
- Flutter and Dart executables were not available in the build environment. `flutter pub get`, `flutter analyze`, `flutter test`, Android APK and Windows EXE builds were therefore not run.
- The UI integration has not been compile-verified by Flutter in this environment.
- No new NC postprocessor, CAM engine, CAD kernel, kinematic simulation or collision detector was added.
- Existing Haas DS-30Y and Victor Vturn A26Y/FANUC 0i-TF emitters remain limited X/Z subsets and are not industrially certified.

## Release assessment
This package is a reconstructed and extended source release with a validated native core and integrated offline catalog. It is not a finished universal industrial CAD/CAM product and does not authorize direct NC execution.
