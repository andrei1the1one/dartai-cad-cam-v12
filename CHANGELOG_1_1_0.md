# Changelog 1.1.0

- Consolidate source baseline from v0.9.0 with the reviewed 1.0.x source variants.
- Added explicit postprocessor registry with fail-closed behavior for unknown machine IDs.
- Marked Haas DS-30Y and Victor Vturn A26Y posts as source-derived and not industrially validated.
- Added FrozenSpec content hash verification; timestamps no longer alter the content digest.
- Fixed SQLite table-name interpolation in FrozenSpec persistence.
- Added Windows/Android platform bootstrap scripts and split CI build jobs.
- Added CNC postprocessor support matrix and safety/validation documentation.
- Added a standalone HTML product preview.
- Removed fake 50 mm / 100 mm AI fallback behavior from the final source selection by excluding the prototype runtime.
