# DartAi CAD/CAM 2.1.0 — Global CNC Catalog Integration

## Reconstructed baseline
- Restored the user project from the 2.0.0 Industrial source archive (182 entries).
- Preserved the existing Flutter app, local SQLite catalog, ManufacturingJob IR, drawing review, FreeCAD bridge, native C++ preflight and the two inherited limited turning emitters.

## New in 2.1.0
- Integrated the Global CNC Database v2.2 Stage 3 into the Flutter asset catalog.
- Added the full normalized source database as an application asset for traceability and offline access.
- Added a compact JSON model index with manufacturer, family, generation, variant, controller, axis, source and evidence relationships.
- Upgraded the local application database to schema v3 and added `global_machine_catalog`.
- Added an offline searchable manufacturer/model catalog to the Machines screen.
- Updated the standalone HTML preview with searchable model discovery data.
- Added an integrity validator that cross-checks JSON records against the bundled SQLite database.

## Catalog snapshot
- 25 manufacturers
- 37 machine families
- 26 machine models
- 8 documented variant records
- 10 controller records
- 16 axis records
- 4 sources and 8 evidence records

## Explicit limits
- Catalog discovery is not proof of the physical machine installed at a user's site.
- A listed controller or variant does not enable an NC postprocessor.
- The inherited Haas DS-30Y and Victor Vturn A26Y emitters remain limited to the documented X/Z subset and are not industrially certified.
- Flutter/Dart analysis, Android APK and Windows EXE were not run in this environment because Flutter/Dart SDKs are unavailable.
- Native C++ tests and catalog integrity checks are executed by `scripts/validate_v2.sh`.
