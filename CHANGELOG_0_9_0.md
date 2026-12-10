# DartAi CAD/CAM 0.9.0

## Added
- FreeCAD bridge that generates a FreeCAD Python macro from a validated `TurningPart`.
- Macro creates an axisymmetric solid from the reviewed outer turning profile.
- Optional simplified axial bore subtraction.
- Exports `.FCStd` and `.step`, with material and stock metadata.
- Unit tests for macro content and invalid geometry rejection.

## Scope and limitations
- This is an adapter to a separately installed FreeCAD/OCCT runtime, not a bundled or embedded CAD kernel.
- Current bridge supports axisymmetric turning geometry only. It does not produce milling geometry, arbitrary 3D geometry, 4-axis/5-axis models, fixtures, tools, machine kinematics, CAM paths, or CNC programs.
- The bridge's unit tests verify generated macro text only. No FreeCAD runtime was available in the build environment, so no kernel-level B-rep validation or STEP round-trip was performed.
- Android can generate and transfer the macro; execution requires a compatible FreeCAD desktop installation.
