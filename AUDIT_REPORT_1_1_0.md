# Raport audit tehnic — DartAi CAD/CAM 1.1.0

Data: 25 noiembrie 2026  
Surse analizate:
- `DartAi_CaD_CaM_Full_Project.zip`
- `Download.zip`, inclusiv arhivele ZIP imbricate și variantele HTML/CAD-CAM incluse.

## 1. Inventar

| Element | Rezultat |
|---|---:|
| Intrări în arhiva Full Project | 13 |
| Intrări în Download.zip | 33 |
| Arhive ZIP imbricate detectate | 16 |
| Conținuturi text unice după SHA-256 | 167 |
| Linii în conținuturile text unice | 29.237 |
| Fișiere Dart unice în toate variantele | 101 |
| Linii Dart unice în toate variantele | 14.180 |
| Copii duplicate de conținut detectate | 401 |

Multe arhive din Download.zip sunt copii ale aceleiași versiuni 0.5.x/1.0.0. Versiunile cu nume mai nou nu reprezintă întotdeauna o evoluție reală a codului.

## 2. Concluzii din comparația versiunilor

- `DartAi_CaD_CaM_v0.9.0_FULL_SOURCE.zip` conține cea mai coerentă bază Flutter dintre arhivele inspectate: ecrane, modele, servicii AI, generator de strunjire, validare, posturi Haas/Victor, teste și punte FreeCAD.
- Arhivele `v1.0.0_github_build` sunt foarte apropiate de codul `v0.5.1_optimized`; numărul versiunii nu reflectă o rescriere completă.
- `v1.0.0_Autonomous` este un pachet mic, cu un număr redus de fișiere, nu un produs CAD/CAM complet.
- `DartAi_CaD_CaM_Full_Project.zip` conține un set de module noi, dar unele sunt prototipuri și nu pot fi preluate fără corecții.
- Au fost identificate 4 HTML-uri unice de preview; unele depind de Tailwind/JSZip prin CDN, iar un bundle folosește fișiere JS/CSS externe. Acestea sunt prototipuri UI, nu dovadă că funcțiile CAD/CAM au backend operațional.

## 3. Probleme critice identificate

### P0 — geometrie fictivă în fallback AI
`ai_cam_runtime.dart` din pachetul Full Project întorcea valori fixe de 50 mm diametru și 100 mm lungime atunci când runtime-ul AI nu era disponibil. De asemenea, solicitarea către Ollama nu transmitea efectiv imaginea. Modulul a fost exclus din fluxul operațional al versiunii 1.1.0. Sursa 0.9.0 `DrawingExtractor` transmite imaginea către endpoint-urile Vision și tratează rezultatul ca propunere ce trebuie revizuită.

### P0 — fallback la mașina greșită
`UniversalPostRegistry.processorFor()` întorcea primul profil din listă dacă ID-ul nu era recunoscut și emitea printr-un post generic ISO. Asta putea selecta Haas pentru o mașină necunoscută. Implementarea generică nu a fost preluată. `PostprocessorRegistry.requireProcessor()` permite doar cele două emitoare concrete incluse și aruncă `UnsupportedError` pentru orice alt ID.

### P1 — frezare 2.5D incompletă
`Milling25dGenerator` din Full Project nu utiliza parametrul `stepOver`, iar traiectoria de buzunar era un contur dreptunghiular repetat, nu o strategie completă de evacuare a materialului. Nu a fost integrat ca generator NC activ.

### P1 — statusuri prea optimiste
Catalogul conținea familii de controlere care nu aveau emitoare concrete. Catalogul este păstrat ca matrice informativă, dar numai Haas DS-30Y și Victor Vturn A26Y/Fanuc 0i-TF au postprocesoare concrete în această versiune. Ambele sunt marcate ca derivate din exemple și neverificate industrial.

### P1 — persistență incomplet unificată
Proiectele din UI sunt păstrate prin `ProjectRepository` în JSON. Există și servicii SQLite separate (`LocalDatabase`, `ProjectStore`, `FrozenSpecPersistence`). Aceste căi nu sunt încă unificate într-un singur repository folosit de toate ecranele.

### P1 — scaffolding Flutter absent
Arhiva sursă 0.9.0 nu includea directoarele standard `android/` și `windows/`. Au fost adăugate scripturi de bootstrap și joburi CI separate care generează scaffolding-ul înainte de analiză/build.

## 4. Corecții aplicate în 1.1.0

- Numele pachetului Flutter a fost normalizat la `dartai_cad_cam`.
- A fost adăugat registrul de postprocesoare cu selecție explicită și fail-closed.
- `TurningGenerator` folosește acum registrul explicit.
- ID-urile necunoscute nu mai pot cădea automat pe Haas.
- Au fost adăugate snapshot-uri `FrozenSpec` cu verificare SHA-256 a conținutului.
- Timestamp-ul nu mai schimbă hash-ul aceleiași specificații.
- Persistența FrozenSpec verifică hash-ul înainte de salvare și folosește unicitate compusă `(project_id, sha256)`.
- A fost corectată interpolarea numelui tabelului SQLite.
- Macro-urile FreeCAD folosesc un literal JSON escap-at în locul injectării fragile a unui șir între ghilimele triple.
- Au fost adăugate teste pentru registru și integritatea FrozenSpec.
- Au fost adăugate scripturi pentru generarea platformelor Android/Windows și CI separat.
- A fost creat un preview HTML autonom, interactiv, care indică explicit ce este demonstrativ.

## 5. Structura build-ului 1.1.0

| Element | Rezultat |
|---|---:|
| Fișiere în proiectul consolidat | 95 |
| Fișiere Dart în proiectul consolidat | 54 |
| Linii Dart în proiectul consolidat | 5.838 |
| Familii în catalogul informativ de posturi | 23 |
| Emitere NC concretă | 2 postprocesoare |

## 6. Verificări efectuate în acest mediu

| Verificare | Rezultat |
|---|---|
| Integritatea arhivelor ZIP primite | trecută |
| Importuri relative Dart în proiectul nou | fără importuri lipsă |
| Dependențe externe Dart față de `pubspec.yaml` | fără referințe lipsă |
| Echilibru delimitatori în fișierele Dart finale | fără probleme detectate |
| Marcaje TODO/FIXME în Dart final | niciunul detectat |
| Compilare nucleu C++ cu CMake | reușită |
| Test C++ CTest | 1/1 trecut |
| Sintaxă JavaScript din preview nou (Node `--check`) | trecută |
| Sintaxă JS din prototipurile arhivate (inclusiv bundle JS) | trecută |
| Scanare tipare uzuale de chei API/secrete în textul arhivelor | fără potriviri detectate |
| Flutter analyze / flutter test | neexecutate: Flutter/Dart SDK nu sunt instalate |
| APK Android / EXE Windows | neconstruite |
| Macro FreeCAD / STEP round-trip | neverificate: FreeCAD nu este instalat |

Verificările statice nu sunt echivalente cu un build Flutter. Testele Dart adăugate nu pot fi declarate trecute până când nu rulează într-un mediu cu Flutter SDK.

## 7. Ce este efectiv inclus

- Aplicație Flutter cu UI, proiecte, setări AI, generator și ecran AI autonom.
- Extragere desen cu AI Vision (cloud sau Ollama local), cu review gate.
- Generator de strunjire limitat și postprocesoare concrete pentru Haas DS-30Y și Victor Vturn A26Y/Fanuc 0i-TF.
- Validator static G-code pentru subsetul implementat.
- Punte FreeCAD prin macro Python pentru geometrie de strunjire și profil planar.
- Nucleu C++ separat, compilabil și testat.
- Modul Rust păstrat ca sursă, fără integrare FFI validată.
- Servicii FrozenSpec/SQLite disponibile, dar neintegrate complet în UI.
- Preview HTML independent.

## 8. Ce nu trebuie prezentat ca funcționalitate finalizată

- Postprocesoare pentru orice mașină CNC.
- CAM general de frezare 3/4/5 axe.
- Interpolare Y/C și scule antrenate pe Haas/Victor.
- Transfer subarbore și sincronizare arbore principal/secundar.
- Simulare cinematică completă și detectare de coliziuni.
- Integrare nativă FreeCAD/OCCT în aplicație.
- APK/EXE gata de instalare.

**Verdict:** 1.1.0 este o consolidare și o întărire a sursei, nu un produs industrial universal certificat. Pentru a ajunge la un release instalabil trebuie rulate Flutter analyze/tests/build pe Windows și Android, executate macro-urile FreeCAD și validate postprocesoarele pe simulatoare/controlerele mașinilor exacte.
