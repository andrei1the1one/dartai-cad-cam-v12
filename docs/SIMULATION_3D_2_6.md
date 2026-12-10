# 3D simulation core — v2.6.0

## Native API
`native/include/dartai_voxel_sim.h` exposes two C ABI calls:

- `dartai_voxel_simulate`: discretizes a rectangular stock into voxels and removes cells intersecting a sampled flat-end cutter envelope along an XYZ path.
- `dartai_toolpath_aabb_collision`: samples the tool envelope against one axis-aligned obstacle box, suitable for preliminary fixture/holder-zone checks.

## Limits
- Maximum stock grid: 1,200,000 voxels.
- Maximum path: 20,000 points.
- Maximum evaluated cutter positions: 2,000,000.
- Grid resolution and cutter radius are supplied in millimetres.
- The voxel model is an approximation; thin features smaller than the voxel size may disappear or remain inaccurately.
- Collision sampling can miss events between samples. Use a sufficiently small step and treat every reported result as preliminary.
- Tool envelope is simplified to a vertical cylindrical cutter. No flute geometry, holder, spindle head, chuck, jaws, tailstock, rotary axes, axis limits, acceleration or machine kinematics are represented.

## Integration state
The C++ API is compiled into `dartai_core` and covered by native CTest. Flutter FFI/JNI wiring and the interactive 3D viewport are intentionally marked pending; the v2.5 Flutter 2.5D workspace remains available. This release must not be used to certify NC programs or authorize unattended machining.
