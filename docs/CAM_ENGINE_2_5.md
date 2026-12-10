# CAM Engine 2.5 — Job IR binding and stock preview simulation

## Implemented

1. `CamJobPipeline` binds every enabled Manufacturing Job IR operation to one CAM preview using the operation ID and tool ID.
2. The binding gate rejects missing/disabled operation IDs, duplicate previews, unknown or mismatched tool IDs, and tool diameter mismatches.
3. The machine-aware Manufacturing Job validator remains in the pipeline. Unsupported operations/axes and machine profile mismatches remain blockers.
4. `StockHeightFieldSimulator` performs a bounded discrete 2.5D height-field stock-removal approximation for milling moves. Grid size is capped at 250,000 cells and the path at 500,000 evaluated samples for Android responsiveness. It reports changed cells, toolpath samples outside the stock envelope, and samples below the configured stock bottom.
5. A mobile-friendly Flutter CAM workspace is accessible from the Android app bar. The initial screen demonstrates face-raster preview and stock height-field simulation.
6. Four tests cover Job IR/tool binding, incompatible strategy, mismatched/missing tool binding and height-field simulation bounds.

## Deliberate restrictions

- This is not a full B-rep solid simulator, voxel boolean engine or machine kinematics engine.
- It does not model holders, fixtures, chuck jaws, tailstock, sub-spindle, rotary axes, machine travel, tool deflection or controller-specific behavior.
- The current Android CAM workspace is a demonstration of 2.5D face-raster preview; it does not yet load an arbitrary user Manufacturing Job from the project database.
- No new NC postprocessor or NC export path is added. The v2.3 qualification gate remains mandatory.
- Existing Haas DS-30Y and Victor Vturn A26Y/FANUC 0i-TF emitters remain limited X/Z subsets and are not machine-certified.

## Next engineering steps

- Persist complete CAM operation geometry and setup references in Manufacturing Job IR.
- Add robust polygon offsetting/pocket strategies via a compatible geometry kernel.
- Add stock, fixture, holder and full machine kinematic models.
- Integrate independent machine-aware simulation and qualification fixtures before NC release.
