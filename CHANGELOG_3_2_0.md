# DartAi CAD/CAM v3.2.0

## NC engine expansion
- Profile-driven G02/G03 circular interpolation for G17/G18/G19 with start-position and radius-consistency checks.
- Demonstrator mappings for G81 drilling and G83 peck drilling, each explicitly cancelled with G80.
- Tool-radius compensation commands G41/G42/G40 and tool-length compensation G43/G49 through controller-specific profile mappings.
- Axis enablement and min/max validation for X/Y/Z/A/B/C/U/V/W.
- G/M mappings are validated; unsupported operations and missing mappings fail closed.
- NC export remains simulation-preview-only unless exact-machine postprocessor release evidence is present.

## Not included / not claimed
- No certified OEM postprocessor is added for every machine.
- No simultaneous 5-axis kinematics, TCP/RTCP, collision-free proof, threading cycles, turning canned cycles, sub-spindle synchronization, live-tool M-code mapping, or production-ready tool compensation lead-in strategy is claimed.
- G81/G83, G41/G42 and G43/G49 are demo mappings only; verify exact controller dialect, parameters and machine builder options.
- Android APK not built in this environment; Flutter SDK availability was not established.
