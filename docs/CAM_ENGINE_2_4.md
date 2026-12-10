# DartAi CAD/CAM 2.4.0 — CAM Engine Stage 2.4

## Scope implemented

- Deterministic CAM preview service (`lib/services/cam_engine.dart`).
- Turning profile preview: radial roughing passes and profile finishing in X-diameter/Z coordinates.
- Milling 2.5D: rectangular face-raster, closed 2D centreline contour and peck-drilling preview.
- Cutting-data helper: spindle RPM from surface speed and diameter, clamped to the configured maximum RPM.
- Immutable move/result records, validation and explicit preview-only warnings.
- Five focused tests for RPM limiting, face raster, contour validation, peck drilling and turning profile bounds.
- Standalone browser preview: `web_preview/cam_engine_2_4.html`.

## Engineering boundaries

This stage creates geometric move sequences only. It does **not** create new machine-ready NC output and does not change the Haas DS-30Y or Victor Vturn A26Y postprocessors. Turning roughing uses a simplified profile envelope and is not an insert-nose-compensated toolpath. Milling contour follows the nominal profile centreline; no cutter-radius offset is computed. Face raster is limited to a rectangular boundary. Arbitrary pocket offsets, rest machining, 4/5-axis, full machine kinematics and collision detection are not implemented.

The preview engine is not a stock-removal simulator. It does not account for holder geometry, fixtures, chuck jaws, tailstock, sub-spindle, machine travel or controller-specific behavior. It cannot certify a program for production.

## Required next integration

1. Bind CAM operations to the existing Manufacturing Job IR and exact tool/machine setup.
2. Add robust polygon offsetting and pocket strategies through a licensed/compatible geometry kernel (e.g. OCCT/FreeCAD integration).
3. Add stock/fixture/holder models and kinematic simulation with collision checks.
4. Add machine/controller-specific post adapters and qualification fixtures; retain the 2.3 release gate.
5. Require independent simulation and operator approval before NC release.

## Validation status

- Dart/Flutter SDK: unavailable in this build environment; Dart formatting, `flutter analyze`, `flutter test`, APK and Windows builds were not run.
- Native C++ tests: run independently; results are recorded in `BUILD_STATUS_2_4_0.md`.
- Browser preview: JavaScript syntax checked when Node.js is available; preview is illustrative only.
