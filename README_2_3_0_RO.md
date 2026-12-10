# DartAi CAD/CAM v2.3.0 — Etapa 2.3

Increment de calificare a postprocesoarelor și legare strictă la configurația exactă a utilajului.

## Conținut
- Sursă Flutter/Dart + nucleu C++ existent, păstrate din v2.2.0.
- Catalog CNC global offline: 29 producători, 37 familii, 26 modele, 8 variante, 49 controlere, 16 axe, 16 surse, 46 dovezi.
- Registru de postprocesoare existent: 68 profile, 2 emitters integrate (Haas DS-30Y și Victor Vturn A26Y), restul cu statutul lor explicit.
- Poartă nouă de calificare: fingerprint SHA-256 pentru configurația exactă, dovezi și separarea preview/NC release.
- Preview HTML actualizat și audit.

## Validare executată aici
- `scripts/validate_v2.sh`: PASS.
- `scripts/validate_catalogs.py`: PASS.
- `scripts/validate_global_catalog.py`: PASS; SQLite integrity PASS.
- `scripts/validate_universal_catalog.py`: PASS.
- Build C++17 + CTest: PASS (1/1).
- `node --check` pentru scripturile preview: PASS.

## Validare neexecutată
Nu există Flutter/Dart SDK în mediul de împachetare. `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, APK Android și EXE Windows nu au fost executate.

## Important
Poarta 2.3 este implementată ca serviciu și teste Dart, dar nu este încă legată de toate căile legacy de export NC. Nu au fost adăugate postprocesoare noi și nu s-a făcut validare fizică pe utilaj. Nu folosi codul NC ca program de producție fără verificare pe utilajul concret, simulare și aprobare responsabilă.
