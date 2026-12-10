# DartAi CAD/CAM v4.1.0 — Incremental Android release

- Preserves the v4.0.0 evidence-aware manufacturing planner and all earlier version history.
- Adds conservative DXF ASCII intake for LINE, CIRCLE, ARC, POINT and basic LWPOLYLINE entities.
- Adds STEP/STP and STL file identification with explicit CAD-kernel bridge requirements; these formats are not falsely reported as fully parsed.
- Adds exact-profile verified-axis and declared travel-limit preflight for X/Y/Z/A/B/C.
- Adds conservative axis-aligned bounding-box (AABB) interference screening for tool/stock envelopes.
- Adds an Android CAD/Kinematics screen and seven Python regression tests.
- NC generation and production release remain disabled.
