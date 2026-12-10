# DartAi CAD/CAM 2.7.0 — audit tehnic

Data: 2026-12-08
Bază: arhiva Android v2.6.0 extrasă și extinsă incremental.

## Adăugiri
- Catalog de 32 familii tehnologice CNC: strunjire, frezare, EDM, laser/plasmă/oxigaz/jet de apă, router, rectificare, danturare, roboți, fabricație aditivă, hibridă și utilaje specializate.
- Catalog de 36 familii de controlere industriale, open-source, robotice și additive.
- JSON Schema pentru profilul exact al utilajului: producător, model, controler/versiune/opțiuni, axe și limite, unități, scule și starea calificării postprocesorului.
- Politică explicită de calificare în șase etape și blocarea fallback-ului generic.
- Preview HTML Android pentru catalogul universal.

## Verificări executate
- CMake configure + C++17 build: PASS.
- CTest: 1/1 PASS.
- Catalog materiale/scule/profiluri și chei bilingve: PASS (62 materiale, 34 familii de scule, 25 profiluri, 232 chei).
- Catalog global CNC: PASS (29 producători, 37 familii, 26 modele, 8 variante, 49 controlere, 16 axe, 16 surse, 46 dovezi).
- Catalog universal: PASS (68 profiluri; 2 emitters integrate; fără ID-uri duplicate).
- JSON catalog și schema profil: PASS.
- Arhivă ZIP: verificare integritate PASS.

## Limitări reale
- „Universal” înseamnă taxonomie și onboarding pentru familii CNC, nu postprocesor executabil pentru fiecare combinație producător/model/controler.
- Doar emitters existenți în proiect rămân disponibili în limitele lor documentate; profilurile noi necesită dezvoltare și validare individuală.
- Flutter analyze, teste Flutter și APK Android nu au fost executate în acest mediu; integrarea FFI/viewport 3D nu este declarată finalizată.
- Simularea voxel și verificările AABB moștenite din v2.6 nu reprezintă simulare cinematică completă și nu certifică siguranța NC.
