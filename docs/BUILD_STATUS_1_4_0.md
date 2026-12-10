# DartAi CaD/CaM 1.4.0 — Build status (2026-12-01)

## Delivered in source
- Romanian/English UI language controller; Romanian is the first-launch default and language preference is stored in SQLite.
- New Manufacturing Setup screen: material search/selection, machine/controller discovery profiles, tooling catalog search, tool-magazine inventory, custom material/tool records and setup-sheet export through the platform file picker.
- Local SQLite schema v2: `materials`, `tools`, `machine_catalog`, `tool_inventory`, `app_settings`; existing project, machine profile and audit tables are retained.
- Seed catalogs: 62 material records, 34 generic tool families, 25 machine/controller discovery profiles, 8 tooling manufacturer sources plus CAD/CAM and additive source registries.
- Tool-magazine fields include station, tool number, holder reference, quantity, gauge length and stickout.
- Bilingual labels for primary navigation, settings, manufacturing setup, catalog warnings and key legacy screens.
- Bilingual web preview and catalog validation script.

## Data integrity and safety
- Material records identify material families/standards but do not contain invented cutting speeds, feeds, depths or tool-life values.
- Exact grade, condition, hardness, supplier datasheet and process must be confirmed before cutting data can be used.
- Tool records are generic families until a manufacturer SKU, geometry, grade, coating, holder assembly and official datasheet are recorded.
- Machine records are discovery profiles. They do not prove exact machine options, kinematics, M-codes or post compatibility.
- Only inherited Haas DS-30Y and Victor Vturn A26Y emitters remain executable in the source, and they remain limited to the previously documented X/Z subset. They are not machine-certified.
- Export from Manufacturing Setup is a JSON setup sheet only, not executable NC/G-code.
- No automatic USB write/NC transfer. Android/Windows file picker lets the operator choose a destination; the USB device must be mounted and visible to the OS.

## Verification
- Catalog JSON schema and unique IDs: validated with `scripts/validate_catalogs.py`.
- Flutter `analyze`, Dart tests, Android APK and Windows build: not executed in this environment (Flutter SDK availability must be checked on the target build machine).
- Native C++ tests: see `docs/VALIDATION_RESULTS_1_4_0.md`.
- No physical CNC dry-run or machine verification was performed.
