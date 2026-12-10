# DartAi CAD/CAM v2.8.0 — audit report

## Scope
Android-only continuation of v2.7. Adds exact-machine onboarding and evidence-gated postprocessor qualification. Retains the universal discovery taxonomy and earlier native simulation/CAM components.

## Checks executed
- `python3 scripts/validate_machine_profile_v2_8.py testdata/machine_profiles/haas_ds30y_reference.json` — PASS; emits explicit production-NC block warning.
- `python3 scripts/test_machine_profile_v2_8.py` — PASS, 4 tests.
- `python3 scripts/validate_universal_catalog.py` — PASS, 68 postprocessor catalog entries, 2 integrated emitters.
- `python3 scripts/validate_global_catalog.py` — PASS, 29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence records.
- Native CTest result is recorded in the build output; no Flutter/Android APK build is claimed.

## Safety gates
- Catalog discovery is not executable support.
- Profiles before `production_released` are blocked from production NC export.
- Production release requires exact controller version, M-code mapping, OEM documentation, tooling/options record and release evidence references.
- Validator checks structure and evidence-reference presence only; it cannot certify that evidence is genuine or that a machine is safe.

## Not completed / not claimed
- No universal postprocessor for every CNC model.
- No physical-machine validation or OEM certification.
- No guarantee of collision-free simulation.
- No signed or installable APK generated in this environment.
