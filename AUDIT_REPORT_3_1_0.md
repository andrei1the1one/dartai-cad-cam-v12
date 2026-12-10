# Audit DartAi v3.1.0

## Rezumat
Implementat un generator NC bazat pe profil, disponibil ca motor Python de referință și serviciu Dart plus ecran Flutter `NC v3.1`. Poate genera preview G/M pentru mișcări G00/G01 cu axe liniare și rotative declarate în profil.

## Validări automate
- 10 teste generator v3.1: PASS.
- 5 teste AI v2.9: PASS.
- 4 teste profil v2.8: PASS.
- Catalog universal: PASS, 68 profile și 2 emitters integrate.
- Catalog global: PASS, 29 manufacturers / 37 families / 26 models / 8 variants / 49 controllers / 16 axes / 16 sources / 46 evidence.
- CTest nativ: 1/1 PASS.
- ZIP integritate: PASS după creare.

## Safety gates
Profilul demonstrativ are `production_release=false`; output-ul returnează `simulation_preview_only` și `production_export_allowed=false`. Generatorul blochează axe dezactivate, depășirea limitelor, avans/turație peste limite, origine nepermisă, număr program invalid și tipuri de mișcare nemapate. Nu folosește fallback pentru coduri nemapate.

## Neimplementat / nevalidat
- Nu există calificare OEM a profilului demonstrativ.
- Nu există încă postprocesor universal; codurile M și dialectele trebuie configurate pentru controlerul exact și opțiunile mașinii.
- Nu sunt implementate arce G02/G03, cicluri fixe, compensări, TCP/RTCP, cinematica completă, coliziuni, probing, subarbore sau scule antrenate în noul generator.
- APK Android nu a fost compilat deoarece Flutter SDK nu este disponibil în mediul de build. Integrarea Flutter necesită `flutter analyze`, `flutter test` și build APK pe un mediu Android configurat.

## Verdict
Motorul de preview NC este testat la nivel Python. Serviciul Dart și ecranul Android au fost adăugate în surse, dar nu sunt declarate build-validate până la compilarea Flutter. Nicio ieșire demonstrativă nu trebuie executată pe CNC.
