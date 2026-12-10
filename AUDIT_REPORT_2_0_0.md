# DartAi CAD/CAM 2.0.0 — Technical audit

Date: 2026-12-01

## Baseline and delta
The package starts from the user-provided Library archive `DartAi_CaD_CaM_v1.4.0_Universal_Manufacturing.zip` and preserves its Flutter project, catalogs, tests, native core, Rust scaffold, FreeCAD bridge, preview and historical references. The 2.0.0 increment adds a native NC structural preflight API, a capability matrix, release-gate documentation, validation script and refreshed preview.

## Test evidence
- Native C++17 CMake build: PASS.
- CTest: PASS, 1/1 test target; assertions cover the prior sanity function and preflight accept/reject cases.
- Material/tool/machine catalog validator: PASS — 62 materials, 34 tool families, 25 discovery profiles; 232 bilingual keys match.
- Capability matrix JSON parse: PASS.
- Preview JavaScript syntax: PASS with Node.
- ZIP archive integrity: checked during packaging.

## Important constraints
- The two inherited Haas DS-30Y and Victor Vturn A26Y/Fanuc 0i-TF posts remain limited to the documented X/Z subset and are not machine-certified.
- Other CNC technologies are catalog/adapter targets, not implemented universal posts.
- Native preflight only checks a small structural subset. It does not interpret all dialects, macros, modal states, machine options, offsets, axes, kinematics, tools, stock, fixtures, cutting parameters or collisions.
- The native preflight API is not yet connected to the Flutter UI through FFI.
- The HTML preview is a browser demonstration, not the Flutter application and not a CAM engine.

## Build limitations
No Flutter or Dart executable was present in the build environment. Therefore Flutter analysis/tests and Android/Windows application builds were not run. No APK, EXE or MSIX is included. FreeCAD/OCCT, Rust integration, full CAM and machine-aware simulation are not completed by this increment.

## Release decision
This is a verified source increment and industrial architecture foundation, not a finished, certified universal industrial CAD/CAM product. Do not send generated NC to a machine solely because the preflight returns zero issues.
