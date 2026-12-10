# NC generation v3.1

DartAi v3.1 adds a constrained profile-driven NC generator. It can emit a preview using explicit G/M mappings and enabled axes. Linear axes: X/Y/Z/U/V/W. Rotary axes: A/B/C. Axis availability is per machine profile; the generator rejects disabled or out-of-range axes.

## Demonstration dialect
The supplied profile is a generic ISO/FANUC-style mapping for software demonstration only. It is not a certified FANUC, Haas, Victor, Siemens, Mazak or other OEM postprocessor. The sample emits G00/G01, G17/G20/G21, G40/G80/G90/G94, a declared work offset, M03/M04 mapping, M05, M08/M09 and M30.

## Deliberate restrictions
The demo emits only rapid and linear interpolation. It does not emit G02/G03, canned cycles, cutter compensation, tool-length compensation, probing, polar interpolation, TCP/RTCP, simultaneous 5-axis kinematics, sub-spindle handoff or machine-specific M-codes. These require explicit machine/controller-specific implementations and validation.

## Release gate
`production_release` defaults to false. Preview generation is allowed, but production export is not. Release evidence must include OEM manual references, exact machine/controller/software/options, axis travel and sign conventions, kinematic chain, coordinate systems, tool data, workholding, postprocessor qualification, simulation/collision report, dry-run evidence and responsible operator approval.
