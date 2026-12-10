# DartAi CaD/CaM 0.5.0 – AI Orchestrator Preview

## Added
- New `AI Autonom` workspace in the main navigation.
- Three-pass AI workflow: process planner, independent reviewer, final synthesis.
- Machine-aware planning context for Haas DS-30Y and Victor Vturn A26Y profiles.
- Structured JSON report with operations, tooling suggestions, optional cutting data, missing information, machine checks and warnings.
- AI provider configuration reachable from Settings.

## Important limitations
- The workflow currently produces a technology plan, not a finished NC program.
- It does not yet map AI recommendations into `TurningPart` / `CuttingData` and call `TurningGenerator` automatically.
- It does not run a machine kinematic simulation or collision detection.
- AI-suggested cutting values are not validated machining recommendations.
- Flutter/Dart SDK was not available in the packaging environment; compilation and tests remain to be run on a Flutter development machine.
