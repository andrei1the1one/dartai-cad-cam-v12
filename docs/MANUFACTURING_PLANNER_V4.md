# DartAi CAD/CAM v4.0 — Evidence-aware manufacturing planner

## Scope

v4 adds a deterministic, offline process-planning layer in Python and Dart. It maps declared drawing features to candidate operations for turning, milling, drilling, laser, wire EDM and additive workflows. It checks declared machine process capability, requested axes, material confirmation, tool-to-machine evidence, drawing approval and workholding confirmation.

## Output contract

- Schema: `dartai.manufacturing_plan.v4`
- Ordered operation proposals with explicit tool requirements and match status.
- Missing inputs, blocking capability errors and warnings are reported separately.
- Cutting parameters are intentionally null/not generated.
- `nc_generation_allowed` and `production_release_allowed` are always false.
- Human engineering review is mandatory.

## Run reference planner

```bash
python3 scripts/ai_v4/manufacturing_planner_v4.py testdata/ai_v4/turning_job_example.json --output /tmp/dartai-v4-plan.json
python3 scripts/ai_v4/test_manufacturing_planner_v4.py
```

## Limits

This is an explainable rule engine, not a trained or multimodal AI model. It does not interpret CAD geometry, derive feeds/speeds, perform toolpath generation, kinematic simulation, collision checking, or certify an NC program. The machine/tool/material fields are only as trustworthy as their attached evidence. Unknown or unverified inputs remain blockers or warnings; no axis or M-code is inferred.

The Dart service mirrors the reference contract but Flutter/Dart analysis and Android build must be run in a Flutter-enabled environment. Existing v3.3 postprocessors remain preview-only and are not promoted to production qualification by v4.
