# DartAi CAD/CAM — pachet consolidat pentru Android și AppsGeyser

Acest pachet reunește sursa Flutter/Dart v10.3 recuperată din biblioteca proiectului, fișierele native C++ recuperate din exportul v10.4 și interfața HTML furnizată de utilizator la 10 decembrie 2026.

## Ce conține

- Aplicație Flutter Android-first, cu module Dashboard, Mașini, Proiecte, CAD/CAM, Generator, AI autonom, Setup, NC, Planificator și cinematică.
- Cataloage locale JSON și SQLite regenerabil: materiale, familii de scule, profile de mașini, producători, familii CNC, modele, controlere, axe, surse și dovezi.
- AI cloud configurabil și integrare AI locală GGUF prin `llamadart` (modelul nu este inclus; trebuie adăugat separat și trebuie să aibă licență compatibilă).
- Bridge FreeCAD pentru fluxurile documentate; FreeCAD/OCCT nu este inclus în APK.
- Postprocesoare limitate Haas DS-30Y și Victor Vturn A26Y/FANUC 0i-TF; rămân necalificate pentru eliberare de producție.
- Generator NC cu verificări fail-closed, registre de controlere/postprocesoare și teste.
- Nucleu nativ C++17 pentru verificări structurale și simulare voxel simplificată.
- `appsgeyser/DartAi_CAD_CAM_AppsGeyser.html`: varianta WebView bazată pe interfața trimisă de utilizator. Cheia Gemini se introduce în aplicație; nu este inclusă în fișier.

## Compilare Android cu GitHub Actions

1. Creează un repository GitHub nou și încarcă toate fișierele din arhivă în rădăcina repository-ului.
2. Deschide fila **Actions** și pornește workflow-ul **DartAi consolidated Android build**.
3. La final, descarcă artefactul `DartAi-Android-APK` din run-ul reușit.

Alternativ, pe un PC cu Flutter 3.38.6+ și Dart 3.10.7+:

```bash
bash scripts/build_android.sh
```

Pentru Windows, folosește `scripts/build_windows.ps1` pe Windows cu Visual Studio C++ workload.

## AppsGeyser

În AppsGeyser selectează un șablon Website/WebView și folosește fișierul `appsgeyser/DartAi_CAD_CAM_AppsGeyser.html` printr-o adresă HTTPS găzduită (de exemplu GitHub Pages). Această variantă este o interfață WebView, nu înlocuiește nucleul Flutter și AI-ul local GGUF.

În WebView, cheia Gemini este stocată în localStorage. Nu salva cheia pe dispozitive partajate și nu distribui cheia în HTML.

## Limite cunoscute — citește înainte de utilizare

- În acest mediu au trecut 9/9 suite Python, validările cataloagelor și testul C++ CTest 1/1.
- Flutter/Dart SDK nu a fost disponibil aici: `flutter pub get`, `dart format`, `flutter analyze`, `flutter test` și APK-ul nu au fost executate. Workflow-ul GitHub este inclus pentru compilarea reală.
- Validatorul de profile exacte raportează `No machine profiles found`; există doar șablonul de onboarding, nu configurații OEM complete pentru fiecare utilaj.
- Catalogul de 49 controlere și 68 profile de postprocesor este un registru de identificare/stare, nu înseamnă 49 de postprocesoare executabile.
- Sunt două emitters CNC integrate, ambele limitate la domeniul documentat X/Z și fără calificare industrială. Nu declara compatibilitate pentru alte mașini doar pentru că apar în catalog.
- EDM, laser, plasmă, waterjet, frezare 3–5 axe, mill-turn, robotică și fabricație aditivă au infrastructură/catalog/fluxuri parțiale; nu sunt generatoare universale NC certificate.
- Simularea voxel/AABB este screening simplificat, nu simulare completă de cinematică sau coliziuni swept-volume.
- Exportul HTML AppsGeyser este etichetat PREVIEW ONLY și descarcă `.txt`, nu NC de producție.

## Siguranță

Nu conecta un program generat direct la o mașină CNC. Pentru eliberare NC sunt necesare utilajul exact, opțiunile și versiunile controlerului, sculele și offseturile reale, documentația OEM, postprocesor calificat, teste de referință, simulare independentă, verificare operator și dry-run controlat.
