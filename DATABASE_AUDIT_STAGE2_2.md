# Database and build audit — DartAi CAD/CAM 2.2.0

Date: 2026-12-08

## Controller registry

| Metric | Result |
|---|---:|
| Controller records in combined SQLite | 49 |
| OEM/technical source records in combined SQLite | 16 |
| Accepted controller-family evidence records | 29 |
| Pending controller-family review records | 20 |
| Machine/controller pairs physically verified | 0 |
| Postprocessors machine-validated in this stage | 0 |

## Global CNC catalogue

- Manufacturers: 29
- Machine families: 37
- Machine models: 26
- Machine variants: 8
- Controller records: 49
- Axis records: 16
- Sources: 16
- Evidence records: 46

## Validation performed

- `scripts/validate_catalogs.py` — PASS
- `scripts/validate_global_catalog.py` — PASS
- `scripts/validate_universal_catalog.py` — PASS
- `scripts/validate_controller_registry.py` — PASS
- SQLite `PRAGMA integrity_check` — `ok`
- SQLite `PRAGMA foreign_key_check` — no rows
- Inline HTML preview JavaScript — Node syntax check PASS
- Native C++ core build — PASS
- Native CTest — 1/1 PASS

## Not performed / not claimed

- Flutter/Dart analysis and `flutter test` were not run because Flutter and Dart SDKs are unavailable in the build environment.
- Android APK and Windows executable were not produced.
- No new executable NC postprocessor was added.
- No CNC controller/machine pairing was verified on a physical machine.
- No machine-specific postprocessor or NC program is certified for production.

## Safety policy

The catalog is for discovery and traceability. NC output must remain fail-closed unless exact controller model/suffix, software revision, machine serial/configuration, PLC/OEM options, axis kinematics, limits, M-codes, tooling, approved test program, simulation and operator approval are present.
