# DartAi CAD/CAM v10.3.0 — audit tehnic

Data: 2026-12-09

## Bază păstrată

Sursa recuperată din exportul v10.0.0: aplicația Flutter, ecranele și modulele Dart, cataloagele, bazele de date, documentația, scripturile și testele existente. Interfața principală rămâne aplicație Flutter cu modulele Dashboard, Mașini, Proiecte, CAD/CAM, Generator, AI autonom, Setup, NC, Planificator și Cinematică.

## Modificări v10.3.0

- Ridicare versiune la 10.3.0+1030 și Dart SDK minim 3.10.7.
- Integrare runtime local GGUF prin `llamadart`/`llama.cpp`; selecție fișier model local și projector Vision opțional din setările AI.
- Rutare AI încorporat pentru planificarea textuală și analiza desenului cu model multimodal compatibil. Runtime-ul verifică suportul Vision; nu există fallback automat către cloud.
- Păstrate rutele AI existente OpenAI, Anthropic și Ollama.
- Inițializare SQLite desktop prin `sqflite_common_ffi` pentru Windows.
- CI și script de build pentru Windows adăugate; scripturile Android existente păstrate.
- Rebuild catalog SQLite: 227 înregistrări în baza CNC; validare globală: 29 producători, 37 familii, 26 modele, 8 variante, 49 controlere, 16 axe, 16 surse, 46 dovezi.

## Verificări executate în acest mediu

- JSON assets: 7/7 valide.
- Catalog materiale/scule/mașini/traduceri: 62 materiale, 34 familii de scule, 25 profile mașini, 232 chei bilingve — PASS.
- Catalog CNC global — PASS.
- Catalog universal: 68 profile, 2 emitere integrate, fără duplicate — PASS.
- Suită Python: 67 teste PASS (NC v3.1/v3.2/v3.3, AI copilot v2.9, profile v2.8, AI v3, preflight v4.1 și workflow v10).

## Neverificat

Flutter și Dart SDK nu sunt instalate în mediul de lucru. Prin urmare, `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, `flutter build apk --release` și `flutter build windows --release` NU au fost executate. Runtime-ul `llamadart` este integrat în sursă, dar trebuie compilat și verificat pe dispozitiv cu versiunea de Flutter/Dart cerută și un model compatibil.

## Limite funcționale importante

- Nu este inclus un model AI binar GGUF; modelele pot ocupa sute de MB sau GB și au licențe proprii. Utilizatorul selectează modelul local.
- Vision local cere model multimodal și projector compatibil. Nu toate modelele GGUF acceptă imagini.
- OCR/vision extrage propuneri; nu certifică cote sau toleranțe.
- Integrarea FreeCAD este prin bridge/macro; kernelul FreeCAD/OCCT nu este încorporat în APK.
- Nu există încă motor CAD B-rep complet integrat, CAM universal, cinematică completă, simulare swept-volume sau detecție generală a coliziunilor.
- Doar emiterele dedicate documentate sunt considerate integrate. Profilele generice/de descoperire nu sunt postprocesoare certificate.
- Generarea și eliberarea NC pentru producție rămân blocate până la verificarea geometriei, materialului, sculelor, prinderii, cinematicii, limitelor, postprocesorului și simulării pe configurația exactă.
