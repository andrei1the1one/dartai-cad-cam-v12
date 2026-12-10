# DartAi CAD/CAM 2.0 Industrial — Release Gate

Date: 2026-12-01

## Scope
The 2.0 line preserves the v1.4.0 Flutter application, local catalogs, manufacturing setup, bilingual UI, Manufacturing Job IR, FreeCAD bridge and the two inherited limited turning emitters. This increment adds an explicit native NC preflight contract and a release capability matrix. It does **not** turn the catalog into universal machine support.

## NC preflight (native C++17)
The new `dartai_nc_preflight` routine checks only:
- program-number header `O####` exists;
- an `M30` or `M02` program terminator exists;
- parenthesis comment delimiters are balanced;
- executable text does not contain unresolved `TODO`, `TBD` or `PLACEHOLDER` markers.

It is a structural screening function. It does not parse every dialect, resolve macros/variables, validate modal state, machine options, tool offsets, axis limits, workholding, cutting data, toolpaths, collisions or machine safety. A zero result is not authorization to run a program.

## Capability status
- Implemented inherited limited emitters: Haas DS-30Y and Victor Vturn A26Y / Fanuc 0i-TF, documented X/Z subset only.
- Other machine families and technologies: discovery/catalog/adaptor targets until a dedicated emitter, golden tests, exact OEM documentation and machine-specific validation exist.
- CAM 2.5D/3D/4/5-axis, mill-turn, Wire EDM, laser, plasma, waterjet, additive and robotics remain separate technology adapters; no generic fallback emitter is permitted.
- CAD kernel integration, complete kinematic simulation and collision detection are not claimed as complete.

## Mandatory operator/release gates
1. Confirm every drawing dimension and tolerance against the original drawing.
2. Confirm material grade/condition and cutting data from traceable supplier/OEM documentation.
3. Confirm exact machine serial/options, control version, axes, workholding, tools, holders and offsets.
4. Confirm the postprocessor dialect and version against the exact control manual.
5. Run NC through an independent machine-aware simulator and review all warnings.
6. Perform controlled dry-run/single-block verification on the actual machine under qualified operator supervision.

## Build evidence for this package
CMake/G++ build and CTest are run by `scripts/validate_v2.sh`. Flutter/Dart analysis, Android APK and Windows EXE require Flutter SDK plus platform toolchains and are not represented as completed by this source archive.
