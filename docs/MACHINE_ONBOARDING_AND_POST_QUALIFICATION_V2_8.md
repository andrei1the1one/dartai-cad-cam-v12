# DartAi v2.8 — Machine onboarding and postprocessor qualification

## Purpose
Turn the v2.7 universal discovery catalog into a controlled workflow for adding an exact machine. A manufacturer, family, model name or controller entry is discovery metadata only. It never grants permission to emit NC.

## Onboarding sequence
1. Select technology family and OEM from the local catalog.
2. Enter exact model, variant and (where appropriate) serial-specific configuration.
3. Record controller vendor, model, software version and licensed options from the actual control.
4. Declare every physical axis, axis type, travel limits, rotary range and coupled kinematics. Do not infer missing limits.
5. Record work offsets, tool magazine, holders, probing, sub-spindle, live tooling, pallet changer and machine-builder M-code mapping.
6. Attach builder manuals, parameter lists and the machine's approved programming examples.
7. Select an existing post only when its technology/controller contract matches; otherwise create a dedicated adapter.
8. Run syntax/contract tests, known-program regression, machine simulation and controlled dry-run approval.

## Qualification lifecycle
`not_started → in_development → bench_tested → machine_simulated → operator_approved → production_released`

Stages are evidence gates, not automatic transitions. A profile at any stage before `production_released` is blocked from final production NC export. Production release requires exact controller version, machine-builder documentation, confirmed M-code map, tooling/options record and release evidence. Requalification is required after material machine/controller option or postprocessor changes.

## Universal coverage model
The taxonomy supports adding turning, mill-turn, Swiss-type, milling, drilling, boring, grinding, EDM, laser, plasma, waterjet, additive, robotic, woodworking, stone, PCB and hybrid equipment. The system is extensible by data profile and adapter contract; it does not claim that every machine has a completed postprocessor. Unsupported cycles, axes, M-codes, compensation modes or kinematics are hard blockers. There is no generic fallback.

## v2.8 deliverables
- Exact machine onboarding profile schema.
- Offline profile validation CLI and regression tests.
- A blank turning profile template and a clearly marked non-production Haas DS-30Y reference profile.
- Qualification and evidence requirements.

## Limits
The validator checks profile structure and release evidence presence; it does not verify the truth of uploaded manuals, simulate the physical machine, certify a postprocessor or replace OEM/operator validation. The DS-30Y reference values are placeholders for a template and must be replaced with actual machine data before use.
