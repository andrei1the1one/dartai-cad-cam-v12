# DartAi CAD/CAM v3.1.0 — NC Generator

## Added
- Profile-driven G/M-code NC preview generator in Python reference engine and Dart application service.
- Configurable linear axes X/Y/Z/U/V/W and rotary axes A/B/C, each with enable flag and soft limits.
- Explicit code map for motion, plane, units, distance/feed modes, compensation/cycle cancellation, spindle, coolant and program end.
- Generator screen in Android navigation (`NC v3.1`) with axis selection, program number, spindle RPM, feed and preview.
- Multi-axis demo job and ISO/FANUC-style demonstration profile.
- Validation for axis enablement, soft limits, feed, spindle speed, work offset, program number and supported motion types.

## Safety and scope
- Demo profile is deliberately `production_release: false`; NC output is simulation preview only.
- This is not a universal postprocessor and does not infer OEM M-codes, kinematics, tool orientation, rotary wrapping, TCP/RTCP, machine zero, workholding, safe planes or collision-free paths.
- Arcs, canned cycles, probing, sub-spindle transfer, driven tools, synchronized axes and machine-specific M-code functions are not emitted by this generic demo generator.
- Production release requires exact machine/controller/software/options, OEM documentation, qualified postprocessor, verified axis travel/kinematics, tool & work offsets, simulation, dry-run evidence and operator approval.
- No APK build is claimed unless Flutter/Android toolchain build is actually run.
