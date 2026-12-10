# DartAi CAD/CAM v10.8.0 — motor CAM modular

Bază reconstruită din exportul consolidat al proiectului DartAi disponibil în Library. Această versiune adaugă un registru tipizat pentru 10 tehnologii și o poartă de preflight care blochează eliberarea NC dacă lipsesc datele sau dovezile de calificare.

## Module în registru

- Strunjire — X/Z
- Frezare — XYZ
- EDM cu fir — XYUV
- EDM cu electrod — XYZ
- Laser — XYZ
- Plasmă — XYZ
- Waterjet — XYZ
- FDM — XYZE
- Rășină — Z
- Fuziune pat pulbere — XYZ

## Ce s-a adăugat în 10.8

- `lib/services/cam_technology_registry_v10_8.dart`: contracte de tehnologie, axe, tipuri de traseu și parametri obligatorii.
- `CamPreflightV108`: verifică tehnologia, strategia, parametrii, materialul, scula/electrodul, fingerprint-ul mașinii și postprocesorul.
- Eliberarea NC cere cumulativ: postprocesor calificat, teste de referință trecute, simulare independentă și aprobare operator.
- Teste Flutter pentru registru, blocarea EDM incomplet, blocarea fără aprobare și trecerea porții când toate condițiile sunt satisfăcute.
- Interfața AppsGeyser include selectorul celor 10 tehnologii și afișează axele/parametrii ceruți.

## Limite explicite

- Registrul și preflight-ul nu reprezintă un generator universal de trasee NC.
- Noile module EDM, laser, plasmă, waterjet și additive sunt contracte de planificare/preflight; nu au încă emitters OEM executabili.
- Modulele existente de strunjire și frezare rămân preview geometric în limitele documentate.
- Niciun program nu este calificat pentru producție doar pentru că trece preflight-ul software.
- APK-ul nu a fost compilat în acest mediu; testele Flutter nu au fost executate deoarece Flutter/Dart SDK nu este instalat aici.

## Build Android prin GitHub Actions

1. Încarcă toate fișierele arhivei în rădăcina unui repository GitHub.
2. Deschide **Actions** și rulează workflow-ul `DartAi consolidated Android build`.
3. Verifică rezultatul fiecărui job și descarcă artefactul APK numai dacă workflow-ul este verde.

Pentru AppsGeyser, folosește `appsgeyser/DartAi_CAD_CAM_AppsGeyser.html` ca pagină WebView. HTML-ul este un preview și nu înlocuiește aplicația Flutter sau nucleul CAM.
