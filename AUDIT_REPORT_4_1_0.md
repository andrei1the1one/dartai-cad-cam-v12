# DartAi CAD/CAM v4.1.0 — audit

Date: 2026-12-08

## Incremental baseline
Reconstructed from the saved v4.0.0 text source export (272 text files). Existing files and version history were preserved; v4.1 additions are isolated under `scripts/ai_v4_1`, plus one Dart service/screen and navigation/version updates.

## Implemented
- DXF subset intake: LINE, CIRCLE, ARC, POINT, basic LWPOLYLINE; unsupported entities are reported. Units remain unknown until operator confirmation.
- STEP/STP and STL metadata identification only; full solid/mesh import requires a CAD kernel bridge.
- Axis verification and travel-limit screening for declared X/Y/Z/A/B/C axes. Unknown axes block. Missing travel limits warn.
- AABB tool/stock overlap screening. Positive overlap flags potential interference; no overlap is not a collision-free certificate.
- Android screen and CI test invocation.

## Validation performed
- v4.1 Python tests: 7/7 PASS.
- Inherited Python regression suites: 60/60 PASS (v3.3, v3.2, v3.1, AI v2.9, machine profile v2.8, AI v3 and planner v4).
- Combined executed Python tests: 67/67 PASS.
- Python source compilation: PASS for all reconstructed Python scripts.
- Catalog validators: PASS — 62 materials, 34 tool families, 25 discovery profiles, 232 bilingual keys; global catalog 29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence records; universal catalog 68 profiles and 2 integrated emitters.
- Global CNC SQLite regenerated from the JSON catalog; `PRAGMA integrity_check` = `ok`.
- Separate machine-profile validator still reports `No machine profiles found`; this remains an unresolved inherited validation issue.
- Flutter analyzer, Dart tests and Android APK: NOT RUN (Flutter SDK unavailable in this environment).

## Explicit limits
- No STEP B-rep kernel, STL repair, feature recognition from arbitrary solids, full 3D toolpath, inverse kinematics, swept-volume collision simulation, fixture/turret/headstock model or machine digital twin is implemented.
- AABB is only a conservative screening primitive.
- No feeds/speeds or machine-specific M-codes are inferred.
- NC generation and production release remain hard-disabled.
- Existing Haas DS-30Y and Victor Vturn A26Y adapters remain preview-only and are not industrially certified.
