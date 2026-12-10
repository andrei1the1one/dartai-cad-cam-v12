# DartAi CAD/CAM 2.8.0 — Android / Universal CNC onboarding

## Added
- Exact-machine onboarding schema with controller version/options, axis limits, tooling, M-code map, OEM documents and release evidence.
- Offline profile validator and four regression tests.
- Explicit qualification evidence gates; development-stage profiles remain blocked from production NC export.
- Blank turning profile template and non-production Haas DS-30Y reference profile.
- Interactive offline HTML preview and Romanian onboarding guide.

## Preserved
- v2.7 universal CNC taxonomy and controller discovery catalog.
- v2.6 C++17 bounded simulation core and tests.
- Existing Haas DS-30Y and Victor Vturn A26Y emitters remain restricted to their documented implemented subsets.

## Not claimed
- An executable postprocessor for every CNC make/model/controller.
- Certified kinematics, collision-free simulation, production NC or a signed Android APK.
