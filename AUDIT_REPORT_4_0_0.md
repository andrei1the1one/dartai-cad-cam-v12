# DartAi CAD/CAM v4.0.0 — build and validation audit

Date: 2026-12-08

## Implemented

- Deterministic evidence-aware manufacturing process planner in Python and Dart.
- Android navigation entry and screen for the v4 planner.
- Feature mappings for turning, milling, drilling, laser, wire EDM and additive workflows.
- Machine process capability and requested-axis checks.
- Machine-specific tool evidence matching and explicit missing-tool states.
- Material grade/datasheet, drawing approval and workholding gates.
- HTML demo preview and sample job fixture.
- Existing v3.3 NC preview adapters preserved unchanged.

## Validation performed

- v4 planner tests: 8/8 PASS.
- v3 AI engine tests: 8/8 PASS.
- v2.9 AI copilot tests: 5/5 PASS.
- v2.8 machine profile tests: 4/4 PASS.
- v3.1 NC generator tests: 10/10 PASS.
- v3.2 NC generator tests: 17/17 PASS.
- v3.3 dedicated postprocessor tests: 8/8 PASS.
- Total across executed Python test suites: 60/60 PASS.
- Material/tool/machine catalog: 62 materials, 34 tool families, 25 discovery profiles, 232 bilingual keys — PASS.
- Global CNC catalog: 29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence records — PASS.
- Universal capability catalog: 68 profiles, 2 integrated emitters, no duplicate IDs — PASS.
- Machine-profile validator printed `No machine profiles found`; this check is NOT counted as a pass and requires investigation.
- Flutter/Dart analyzer and Android APK: NOT RUN; Flutter and Dart executables are unavailable in this environment.
- Physical CNC tests, OEM qualification and production NC release: NOT performed / NOT authorized.

## Safety disposition

The v4 planner is a proposal engine only. It always sets `nc_generation_allowed=false` and `production_release_allowed=false`. v3.3 Haas DS-30Y and Victor Vturn A26Y adapters remain preview-only. No claim of universal CNC support, certified process parameters or collision-free simulation is made.
