# DartAi CAD/CAM v0.9.0 — FreeCAD bridge

This version adds a first CAD-kernel integration boundary for the existing turning-part model.

## What works in code
- `FreeCadBridge.buildRevolutionMacro()` validates a `TurningPart` and emits a FreeCAD macro.
- The macro revolves the outer profile about Z, optionally subtracts a simplified axial bore, and exports FCStd + STEP.
- Unit tests assert the macro structure and reject invalid geometry.

## What is not yet delivered
- FreeCAD/OCCT is not bundled or linked into the Flutter app.
- The macro has not been executed in FreeCAD in this environment.
- No native Android CAD kernel, 2D drawing reconstruction, general 3D modeling, milling CAM, 4/5-axis CAM, collision simulation, or new CNC postprocessor is claimed.
- Haas DS-30Y and Victor Vturn A26Y postprocessors from previous versions are preserved; this CAD bridge does not change their NC output.

## Using the bridge
See `integrations/freecad/README.md`. Generate a `.FCMacro` file in the app using `FreeCadBridge`, then execute it in desktop FreeCAD. Inspect the resulting solid and STEP export independently.

## Verification
The C++ native core is re-tested separately. Flutter/Dart tests require Flutter SDK and are not reported as passed unless actually executed. A FreeCAD-installed runner is required for geometric kernel verification.
