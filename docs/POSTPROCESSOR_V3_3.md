# Dedicated turning postprocessor contracts — v3.3

Two separate adapters are introduced:

- `HaasDs30yV33Post`: machine ID `haas_ds30y`, Haas NGC family.
- `VictorVturnA26yV33Post`: machine ID `victor_vturn_a26y`, FANUC 0i-TF family.

They share a strict implementation base but require separate, identity-matched profiles. A profile for one machine is rejected by the other adapter. The output is always tagged `simulation_preview_only`; `production_export_allowed` is always false.

## Current supported subset

The new adapters can format only explicitly enabled X/Z linear rapid and feed moves (`G00`/`G01`) and basic profile-configured spindle/coolant/end blocks. They do not inherit generic multi-axis assumptions from the v3.1/v3.2 demonstration generator.

## Axes and missing OEM evidence

X/Y/Z travel, sign, coordinate convention and machine limits must be confirmed for the exact serial/options. Therefore the distributed profiles disable all axes by default. Y cannot be enabled by guessing a travel range. C is blocked as a generic coordinate: C-axis indexing needs a dedicated operation model plus the correct clamp/unclamp and orientation codes for the exact machine/options.

## Not implemented in this increment

- Driven-tool spindle start/stop and orientation
- C-axis indexing and milling plane selection
- Live-tool synchronization and spindle phase synchronization
- Sub-spindle transfer / handoff
- Haas- and Victor-specific threading or drilling cycles
- G41/G42 tool-nose compensation strategies
- Tool/holder/chuck collision checks or full machine kinematics

## Required before any production release

1. Exact machine model, serial/variant, control software and installed options.
2. OEM manuals and builder-specific code mapping for all G/M functions.
3. Verified axis travels, signs, home positions and coordinate systems.
4. Tool turret/live-tool station data, holders, offsets, workholding and chuck/jaw envelopes.
5. Golden NC test programs and comparison with the OEM control or an independent machine-aware simulator.
6. Simulation/collision report and controlled dry-run/single-block approval by a qualified operator.

No profile should be switched to production release merely by editing a boolean. The existing qualification gate and evidence model remain authoritative.
