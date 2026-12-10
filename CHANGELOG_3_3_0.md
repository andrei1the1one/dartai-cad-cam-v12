# DartAi CAD/CAM v3.3.0 — Dedicated turning postprocessor contracts

## Incremental changes
- Preserved the v3.2.0 Android/Flutter project, NC v3.2 engine, AI v3 engine, catalogs, native core and existing tests.
- Added separate v3.3 Python adapter classes for Haas DS-30Y / Haas NGC and Victor Vturn A26Y / FANUC 0i-TF.
- Added independent machine identity checks so a profile cannot be passed to the wrong adapter.
- Added explicit preview-only result metadata and a hard `production_export_allowed=false` result.
- Added axis-limit, finite-value, feed, spindle, work-offset and program-number checks.
- Added dedicated machine profile files under `config/nc_v3_3/`.
- Added eight focused tests for the two dedicated adapter contracts.

## Intentionally blocked
- Default X/Y/Z travel limits are disabled until exact machine serial/options and OEM travel/sign conventions are verified.
- Y-axis motion remains blocked by default.
- C-axis indexing/interpolation is explicitly blocked until a machine-specific indexing strategy, clamp/unclamp sequence and OEM code mapping are supplied.
- Driven tools, spindle synchronization, sub-spindle transfer, threading cycles, milling cycles, G41/G42, probing and machine-specific M-codes are not added by these v3.3 adapters.
- Existing v3.2 generic preview generator remains available and unchanged.

This increment adds machine-specific adapter boundaries; it does not claim complete Haas or Victor postprocessors or authorize NC execution.
