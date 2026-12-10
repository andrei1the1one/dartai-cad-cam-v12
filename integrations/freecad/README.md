# FreeCAD / OCCT bridge — DartAi 0.9.0

## Status

**Implemented adapter, not bundled CAD kernel.** DartAi produces a FreeCAD Python macro from a validated `TurningPart`. The macro uses FreeCAD's `Part` workbench and OCCT-backed geometry to revolve the outer lathe profile, optionally subtract a simplified axial bore, and export `.FCStd` and `.step` files.

FreeCAD must be installed separately on Windows or Linux. Android does not run this desktop macro directly; Android can prepare/store the macro and transfer it to a FreeCAD workstation. This is not a native embedded OCCT runtime and not a general 2D/3D drawing recognizer.

## Current geometric scope

- Axis of revolution: global Z.
- Input: reviewed turning profile (`d` diameter, `z` negative toward chuck), millimetres.
- Outer profile: closed to the rotation axis at the front and rear.
- Optional bore: simplified axial revolved cutter with 1 mm overrun.
- Output: FreeCAD document and STEP export.
- No threads, grooves, undercuts, non-axisymmetric features, fixtures, tools, machine kinematics, or CAM toolpaths are created by this bridge.

## Run

1. Generate the macro with `FreeCadBridge.buildRevolutionMacro` after `TurningPart.validate()` passes.
2. Save it as `DartAi_FreeCAD_Export.FCMacro`.
3. Open/run it in FreeCAD (Macro > Macros > Execute).
4. Inspect the resulting solid, dimensions, and STEP file independently before any CAM operation.

## Verification boundary

Unit tests cover macro text generation and rejection of invalid input. They do not prove that FreeCAD executes the macro or that the resulting B-rep is valid. A FreeCAD-installed CI runner is still required for kernel-level smoke tests and volume/bounds checks.
