# DartAi CAD/CAM 2.6.0 — audit tehnic

Date: 2026-12-08

## Proveniență
Pornit din arhiva verificată `DartAi_CAD_CAM_v2.5.0_ANDROID_ONLY.zip` recuperată din Library. Modificările v2.6 sunt incrementale; fișierele și cataloagele anterioare sunt păstrate.

## Implementat în această etapă
- API C ABI pentru simulare voxel 3D cu freză cilindrică cu capăt plat.
- Limită de 1.200.000 voxeli, 20.000 puncte pe traiectorie și 2.000.000 poziții evaluate.
- API de verificare preliminară a intersecției anvelopei sculei cu o cutie AABB.
- Teste native pentru îndepărtarea materialului, coliziune AABB și refuzul grilei care depășește limita.
- Actualizare versiune pachet la 2.6.0 și documentație RO/EN.

## Validare executată
- CMake configure: PASS
- C++17 build: PASS
- CTest: 1/1 PASS

## Neexecutat / neintegrat
- Flutter analyze și Flutter tests: neexecutate (SDK Flutter/Dart indisponibil în mediul de audit).
- APK Android: neconstruit în acest mediu.
- FFI/JNI Flutter pentru noul API: neimplementat.
- Viewport 3D Flutter: neimplementat.
- OCCT/B-rep exact, cinematică completă, model cinematic Haas/Victor și coliziuni cu toate componentele utilajului: neimplementate.

## Verdict
v2.6.0 adaugă un nucleu nativ 3D discret, compilat și testat. Nu este încă un simulator industrial complet și nu certifică siguranța NC. Ecranul Flutter existent rămâne 2.5D până la integrarea FFI și a viewport-ului.
