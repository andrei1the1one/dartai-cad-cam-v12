# Universal CNC coverage — v2.7.0 (Android)

## What “all CNC machines” means in this release
DartAi now has a universal taxonomy for the major CNC technology families and a broad controller-family discovery catalog. This is a foundation for adding any manufacturer's exact machine/model profile. It is **not** a claim that every machine has a working postprocessor.

## Included technology families
- Turning: 2-axis, Y-axis, C-axis, sub-spindle, Swiss-type and mill-turn.
- Milling: 3/4/5-axis, vertical/horizontal, gantry, drilling/tapping and machining centers.
- EDM: wire, sinker and hole-popper.
- Cutting: fiber/CO2 laser, plasma, oxyfuel, waterjet, knife.
- Other subtractive: router, grinding, gear machining, broaching, wood and stone CNC.
- Robotics: 6-axis robots and external axes.
- Additive/hybrid: FDM/FFF, SLA/DLP, metal additive and hybrid machines.

## Controller discovery catalog
Includes FANUC, Siemens SINUMERIK, HEIDENHAIN, Mazak MAZATROL, Okuma OSP, Haas NGC, Mitsubishi, Brother, Syntec, GSK, Fagor, LinuxCNC, GRBL/grblHAL, Mach, Centroid, OSAI, NUM, B&R, Beckhoff, Bosch Rexroth, TRUMPF, Bystronic, AMADA, Hypertherm, KUKA, ABB, Yaskawa, Stäubli, Marlin/Klipper, Duet and additive-machine ecosystems. See `config/universal_cnc_catalog_v2_7.json` for the machine-readable list.

## Exact machine onboarding
Every production profile must capture manufacturer, exact model/variant, controller model and software version, enabled options, physical axes and travel limits, kinematics, tool changer/turret, work offsets, builder-specific M-codes, safety interlocks and authoritative documentation. The profile is validated separately from the controller family.

## Postprocessor qualification states
`not_started` → `in_development` → `bench_tested` → `machine_simulated` → `operator_approved` → `production_released`.
A profile cannot emit production NC merely because its controller family appears in the catalog. Unknown cycles, axes, M-codes, options or operations block output. No generic fallback is allowed.

## Android architecture
- Catalogs are local JSON/SQLite and importable offline.
- Exact machine profiles are versioned and exportable.
- Postprocessors are isolated adapters selected by exact machine profile.
- Controller syntax, machine kinematics and machine-builder PLC/M-code behavior remain separate layers.
- Online updates are optional; the core catalog remains usable offline.

## Preserved and deferred
The v2.6 C++17 voxel stock-removal engine and AABB obstacle sampling are preserved. v2.7 adds the taxonomy, profile schema and qualification workflow. Full machine kinematics, exact B-rep simulation, a complete postprocessor for every make/model, and a production APK are not claimed as completed.
