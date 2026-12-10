# DartAi CAD/CAM v2.4.0 — Etapa 2.4 CAM Engine

Etapă incrementală peste sursa v2.3.0, cu un motor determinist de generare a mișcărilor geometrice pentru preview CAM.

## Implementat
- Strunjire: degroșare în treceri și finisare pe profil X/Z (X în diametru).
- Frezare 2.5D: planare raster pentru limită dreptunghiulară, contur 2D nominal și găurire cu retrageri peck.
- Calcul RPM din Vc și diametru, limitat de RPM maxim configurat.
- Validare input, rezultate imutabile și avertismente explicite de preview-only.
- Teste Dart adăugate pentru strategiile principale.
- Preview HTML interactiv și audit de build.

## Ce NU este implementat încă
- Nu există pocketing robust pentru contururi arbitrare sau compensare reală a razei sculei.
- Nu există rest machining, 4/5 axe, cinematică completă, model de portsculă/prindere sau detecție de coliziuni.
- Nu s-a adăugat postprocesor nou și motorul nu este conectat încă la toate fluxurile Manufacturing Job IR / export NC.
- Traseele generate sunt mișcări geometrice de preview, nu cod NC executabil.

## Validare
- C++17 CMake build: PASS.
- CTest: PASS (1/1).
- JavaScript preview syntax: PASS.
- Flutter/Dart, testele Dart, APK și EXE: NEEXECUTATE (SDK absent).
- Validare pe mașină fizică și simulare cinematică: NEEXECUTATE.

Păstrează poarta de calificare v2.3: eliberarea NC necesită postprocesor calificat pentru fingerprint-ul exact al utilajului, fixture tests, simulare verificată și aprobare tehnologică.
