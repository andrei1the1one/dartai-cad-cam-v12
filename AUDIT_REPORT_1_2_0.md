# Audit DartAi CaD/CaM 1.2.0 — 01.12.2026

## Surse inspectate
- `Download.zip`: 33 intrări, aproximativ 7,54 MB necomprimate; versiuni istorice Flutter/HTML, XLSX cu matrice de controlere, două scanări de desene.
- `DartAi_CaD_CaM_v1.1.0_Reviewed.zip`: 95 intrări, aproximativ 285 KB necomprimate; sursa Flutter, teste, C++/Rust, documentație și preview.
- Arhivele ZIP au trecut testul de integritate.
- Colecția istorică are copii duplicate și prototipuri HTML; numărul versiunii din numele fișierului nu a fost tratat ca dovadă de progres funcțional.

## Baza 1.1.0
- Aplicație Flutter: 42 fișiere Dart, aproximativ 4.998 linii Dart în sursa consolidată.
- Două postprocesoare executabile: Haas DS-30Y și Victor Vturn A26Y/Fanuc 0i-TF.
- Catalogul de dialecte este informativ; nu înseamnă că toate intrările emit NC.
- Generatorul activ este limitat la strunjire X/Z și anumite operații/documentate în matrice.
- Flutter/Dart, FreeCAD și Rust nu sunt instalate în mediul de audit.

## Schimbări implementate în 1.2.0
- Adăugat `ManufacturingJob` neutru, versionat, cu cote cu proveniență, scule, operații și profil mașină.
- Adăugat `ManufacturingJobValidator` cu blocare pentru cote neconfirmate, profil lipsă/nepotrivit, operații nesuportate, scule lipsă, axe care nu sunt emise de post și parametri invalizi.
- Separată explicit capabilitatea fizică a mașinii de setul de axe emise efectiv.
- Profilurile Haas DS-30Y și Victor Vturn A26Y declară Y/C hardware, dar emitter-ele din această bază sunt X/Z only.
- Adăugate teste Dart pentru cele mai importante reguli ale contractului.
- Revizuite documentar scanările Miza Ø16 scurta / CW106C și Ventilteller 89760 / PVDF; cotele manuscrise sau ambigue rămân neconfirmate și nu au generat G-code.
- Actualizat preview-ul HTML pentru fluxul IR și auditul demonstrativ.

## Verificări efectuate
| Verificare | Rezultat |
|---|---|
| Integritate ZIP | trecut |
| Build C++ existent cu CMake/G++ | trecut |
| CTest C++ | 1/1 passed |
| Sintaxă JavaScript preview v1.2 | trecută cu Node 22 |
| Inspecție statică fișiere Dart noi | efectuată; nu substituie compilarea Dart |
| Flutter analyze / flutter test | neexecutate: Flutter/Dart SDK lipsesc |
| APK Android / Windows EXE | neconstruite |
| Rust cargo test | neexecutat: Cargo lipsește |
| FreeCAD macro / STEP round-trip | neexecutate |
| Simulare CNC / validare controler | neexecutate |

## Riscuri și lucrări rămase
1. Conectarea noului IR la `DrawingExtractor`, `TurningPart`, repository și registrul postprocesoarelor.
2. Testare Flutter completă pe Windows și Android.
3. Teste golden NC pentru Haas/Victor și confirmarea ciclurilor pe manualele exacte.
4. Model cinematic și simulator cu scule, portscule, bacuri, prinderi, arbori și limite.
5. Kernel OCCT integrat prin C++/FFI și construit separat pentru Android arm64 și Windows x64.
6. Integrare CAM 2.5D/3D prin adaptor propriu sau OpenCAMLib, numai după licențiere și benchmark.
7. OCR/VLM local cu păstrarea coordonatelor regiunilor imaginii și a provenienței fiecărei cote.
8. SBOM și verificare juridică a dependențelor.

## Verdict
1.2.0 este o consolidare arhitecturală concretă și un nou strat de control al datelor manufacturabile. Nu este încă un produs industrial complet și nu trebuie prezentat ca având CAM universal, postprocesoare universale sau simulare de coliziuni.
