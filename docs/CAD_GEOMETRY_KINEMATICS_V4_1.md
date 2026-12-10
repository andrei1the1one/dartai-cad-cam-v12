# CAD intake and kinematic preflight v4.1

## DXF subset
The reference parser extracts LINE, CIRCLE, ARC, POINT and basic LWPOLYLINE entities from ASCII DXF. It does not resolve units, blocks, splines, bulges, constraints, dimensions or topology. Every extracted dimension/geometry requires operator review.

## STEP/STL
The intake identifies STEP/STP and STL files and reports metadata. It does not claim solid or mesh geometry import. A validated OCCT/FreeCAD bridge is required before using those geometries for CAM.

## Kinematics
`kinematics_preflight_v4_1.py` checks only axes declared verified for the exact machine profile and numeric travel limits supplied by that profile. Missing limits generate warnings; undeclared axes and out-of-range coordinates block. It is not inverse kinematics or motion simulation.

## Collision screening
AABB overlap is a coarse interference flag for supplied envelopes. No overlap is not proof of collision freedom. Swept volumes, fixtures, holders, turrets, spindle, machine structure, offsets and rotary-axis transforms are outside scope.

## Release policy
The output is preflight only. NC generation and production release are always false.
