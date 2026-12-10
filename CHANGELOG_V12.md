# DartAi CAD/CAM v12.0.0 — Android

## AI Workbench integrat
- Ecran nou `DartAi Industrial Copilot v12`, integrat în navigația principală.
- Conversație tehnică multi-turn cu istoric în sesiunea curentă și copierea răspunsurilor.
- Context selectabil pentru Haas DS-30Y și Victor Vturn A26Y; profilul și opțiunile sunt atașate solicitării.
- Motoare suportate: model GGUF pe dispozitiv (llamadart), Ollama local, OpenAI și Anthropic.
- Diagnostic de configurare pentru GGUF/Ollama și avertizări pentru configurarea cheilor API.
- Prompt de sistem cu reguli de non-inventare și separare între recomandări AI și validarea NC deterministă.
- Setările și cheile rămân în `flutter_secure_storage`; nu sunt hardcodate în sursă.

## Siguranță și limite
- AI-ul este consultativ; nu există conexiune de control la CNC și nu poate porni utilajul.
- Modelul GGUF nu este inclus în APK. Utilizatorul trebuie să furnizeze un model compatibil, ținând cont de RAM, licență și arhitectura ARM64.
- Vision local cere un model multimodal și projector compatibil; fluxul de chat v12 este text.
- Ollama necesită un server accesibil de pe telefon; `localhost` în Android indică telefonul, nu PC-ul.
- Solicitările OpenAI/Anthropic trimit text către furnizorul cloud selectat.
- Planurile și codurile propuse de AI nu sunt NC certificat. Rămân obligatorii verificarea desenului, generatorul, postprocesorul exact, validarea, simularea disponibilă și aprobarea operatorului.

## Build
- Versiune Flutter: `12.0.0+1200`.
- Workflow GitHub Actions produce `DartAi-CAD-CAM-v12.0-Android-APK` după `flutter analyze`, `flutter test` și `flutter build apk --release`.
