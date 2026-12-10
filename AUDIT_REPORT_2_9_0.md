# Audit report — DartAi CAD/CAM v2.9.0

Date: 2026-12-08
Target: Android only

## Implemented
- Deterministic, explainable AI copilot reference engine (`scripts/ai_v2_9/`).
- Source-aware text/PDF ingestion helper; PDF extraction is optional and requires `pypdf`.
- Heuristic evidence extraction for controller, machine model, technology family and selected axis values.
- Preliminary manufacturing-plan readiness checks and risk flags.
- Preliminary tool-candidate ranking with mandatory engineer confirmation.
- Postprocessor adapter contract and kinematics-chain JSON schema.
- Dart service boundary (`lib/services/ai_copilot_v2_9.dart`).
- Offline HTML preview (`web_preview/ai_copilot_v2_9.html`).

## Verification
- AI copilot unit tests: 5/5 PASS.
- v2.8 machine profile tests: 4/4 PASS.
- v2.8 Haas reference profile structural validation: PASS with expected production-block warning.
- Universal CNC catalog: PASS, 68 profiles and 2 integrated emitters.
- Global CNC catalog: PASS — 29 manufacturers, 37 families, 26 models, 8 variants, 49 controllers, 16 axes, 16 sources, 46 evidence entries.
- Native C++ tests: 1/1 PASS.
- Python bytecode compilation: PASS.

## Not verified / not claimed
- Flutter/Dart analyzer and Android APK build were not run in this environment.
- The Dart service is an integration boundary; no claim is made that every copilot workflow is fully wired into the visible Flutter screens.
- No trained local LLM, full OCR pipeline, autonomous machine control, universal postprocessor, certified kinematics or complete collision simulation is claimed.
- AI output never authorizes NC production. Exact-machine postprocessor qualification and operator approval remain mandatory.

## Safety disposition
NC generation from the new AI copilot is disabled. Extracted values are evidence candidates and require human confirmation against OEM documentation and the physical machine configuration.
