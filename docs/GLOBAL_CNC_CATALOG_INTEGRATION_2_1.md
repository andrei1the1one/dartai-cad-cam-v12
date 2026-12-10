# Global CNC catalog integration — 2.1.0

The Stage 3 global CNC database is embedded as two offline assets:

- `assets/catalogs/global_cnc_database.sqlite`: normalized reference database.
- `assets/catalogs/global_cnc_catalog.json`: denormalized read model used by the Flutter app.

At first catalog initialization, the app imports model records into the local `global_machine_catalog` table. Database schema version 3 adds this table without replacing user projects, tool inventory, settings or existing machine profiles. The import is keyed by stable model ID and is repeatable.

The Machines screen keeps the three project machine profiles separate from the discovery catalog. Search covers manufacturer, family, model and controller names. Each result is labeled by its source verification status and displays documented variants separately.

## Snapshot counts

| Entity | Count |
|---|---:|
| Manufacturers | 25 |
| Families | 37 |
| Models | 26 |
| Variants | 8 |
| Controllers | 10 |
| Axes | 16 |
| Sources | 4 |
| Evidence records | 8 |

## Data governance

The database deliberately preserves unknown year ranges and unknown machine options as unknown. User-reported machine details are not silently promoted to OEM-verified evidence. Discovery entries do not authorize NC generation. The existing manufacturing release gates remain mandatory.
