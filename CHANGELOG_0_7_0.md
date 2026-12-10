# DartAi CAD/CAM 0.7.0 – Offline AI & Integration Foundation

- Added local-only AI runtime for Ollama text and vision JSON requests.
- Added OpenAI-compatible local endpoint adapter for llama.cpp server / LM Studio / compatible local runtimes.
- Added a postprocessor family catalog with explicit implementation statuses; catalog entries are not misrepresented as completed posts.
- Added integration, licensing, Autodesk interoperability, autonomous pipeline and safety documentation.
- Preserved v0.6.0 code, existing Haas DS-30Y and Victor Vturn A26Y posts, and prior tests.

## Not implemented in this release
- Embedded Android model runtime and model download manager.
- PaddleOCR packaged/embedded integration.
- FreeCAD/OCCT binary integration.
- Production CAM kernels for all 15 technologies.
- Universal or machine-certified postprocessors.
- Full 4/5-axis simulation and collision verification.
- Wired the existing drawing extractor's Ollama image path through the new offline-only runtime.
- Added a typed machine-postprocessor contract for future independently validated adapters.
- C++ CMake build and native CTest were run successfully (1/1).
