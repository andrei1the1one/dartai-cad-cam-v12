# DartAi CAD/CAM v10.3.0 — Flutter/Dart

Aplicație local-first pentru Android și Windows. Interfața Flutter păstrează modulele din v10: Dashboard, Mașini, Proiecte, CAD/CAM, Generator, AI autonom, Setup, NC, Planificator și cinematică.

## Ce este inclus

- Sursa Flutter/Dart și testele recuperate din exportul v10.0.
- Cataloage JSON pentru materiale, scule, mașini și catalog CNC extins; stocare SQLite locală.
- Flux desen tehnic → extragere propusă → verificare desen → plan tehnologic AI → audit independent.
- AI cloud existent (OpenAI/Anthropic), AI local prin Ollama și runtime AI încorporat cu `llamadart`/`llama.cpp` pentru modele GGUF.
- Model local ales din fișierele dispozitivului; pentru analiza imaginilor este necesar un model Vision compatibil și projector `mmproj.gguf`.
- Integrare FreeCAD prin macro bridge; nu înseamnă că kernelul FreeCAD/OCCT este încorporat în APK.
- Profiluri și postprocesoare dedicate existente pentru Haas DS-30Y și Victor Vturn A26Y, cu limitele documentate.
- Gate-uri de verificare: AI-ul nu eliberează automat cod NC pentru producție.

## Cerințe build

- Flutter stable 3.38.6+ și Dart 3.10.7+.
- Android SDK/NDK pentru APK; Visual Studio C++ workload pentru Windows.

### Android

```bash
flutter create --platforms=android --project-name dartai_cad_cam --org com.dartai .
flutter pub get
python3 scripts/rebuild_global_catalog_sqlite.py
python3 scripts/validate_catalogs.py
python3 scripts/validate_global_catalog.py
python3 scripts/validate_universal_catalog.py
flutter analyze
flutter test
flutter build apk --release
```

### Windows

```powershell
flutter create --platforms=windows --project-name dartai_cad_cam --org com.dartai .
flutter pub get
flutter analyze
flutter test
flutter build windows --release
```

SQLite desktop folosește `sqflite_common_ffi`; Android folosește pluginul SQLite nativ.

## AI încorporat (offline)

1. În Setări → AI selectează „AI integrat pe dispozitiv (GGUF)”.
2. Alege un model GGUF compatibil; pe telefon începe cu un model instruct mic/quantizat (aprox. 1–3B Q4, în funcție de RAM).
3. Pentru extragerea desenelor, încarcă și projectorul multimodal potrivit modelului (`mmproj.gguf`) și verifică suportul Vision raportat de runtime.
4. Modelul nu este inclus în arhivă: poate ocupa sute de MB sau mai mulți GB și are propria licență.

AI-ul produce propuneri și JSON pentru revizie. Datele extrase din desen nu sunt măsurători certificate.

## Limitări cunoscute / nevalidate

- În mediul de generare nu există Flutter/Dart SDK; `flutter pub get`, `dart analyze`, `flutter test`, APK și EXE nu au fost executate aici.
- Runtime-ul `llamadart` este integrat în sursă, dar trebuie verificat prin build real pe Android și Windows, cu modelul exact ales.
- Suportul Vision depinde de perechea model + projector; nu toate modelele GGUF sunt multimodale.
- Kernel CAD B-rep OCCT, CAM complet multi-axă, simulare swept-volume, cinematică completă și detecție coliziuni nu sunt funcții finalizate doar prin acest pachet.
- Nu există calificare universală pentru toate mașinile/controlerele CNC. Fiecare profil/postprocesor necesită documentație OEM, configurație exactă, teste NC și verificare pe utilaj.

## Proveniență și licențe

DartAi păstrează codul proiectului anterior. Integrarea `llamadart` este prin dependență de pachet MIT; FreeCAD este GPL/LGPL conform distribuției sale, iar OCCT are LGPL-2.1 cu excepția Open CASCADE. Aceste componente nu sunt copiate în APK de această arhivă. Verifică licențele fiecărei dependențe înainte de distribuirea comercială.
