# Embedded AI v10.3

The embedded runtime uses `llamadart` (`llama.cpp`) for on-device GGUF inference. It is separate from the Ollama HTTP runtime and does not silently fall back to cloud.

- Text planning: supported after a compatible local GGUF model is selected and loaded.
- Drawing vision: requires a multimodal model/projector pair; the runtime checks `supportsVision` and refuses unsupported models.
- Model weights are not bundled. The user selects a local model path in AI settings.
- AI output remains advisory. Geometry review, machine capability checks, postprocessor qualification, simulation and human release gates remain mandatory.

Package docs: https://github.com/leehack/llamadart
