# DartAi CAD/CAM 2.6.0 — Android Only

## New
- Native C++17 bounded 3D voxel stock-removal simulator for flat-end cutter paths.
- Sampled tool-envelope vs axis-aligned fixture/obstacle intersection API.
- Explicit simulation bounds and error statuses to prevent unbounded memory/CPU use on mobile.
- Native regression tests for material removal, obstacle intersections and grid-size rejection.

## Preserved
- v2.5 Manufacturing Job IR/CAM/tool binding and 2.5D Android workspace.
- Catalogs, local SQLite, drawing review, postprocessor qualification gates and existing machine profiles.

## Not claimed
- The new native API is not yet wired into the Flutter screen through FFI/JNI.
- Voxel stock removal is a discrete approximation, not an exact B-rep/OCCT boolean simulation.
- AABB collision checks are sampled envelope checks, not full machine kinematics or a safety certification.
- No new NC postprocessor, machine certification or production-ready collision-free guarantee.
