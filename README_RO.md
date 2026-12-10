# DartAi CAD/CAM v4.1.0 — incremental release

See `CHANGELOG_4_1_0.md` and `AUDIT_REPORT_4_1_0.md`.

# DartAi CAD/CAM 2.6.0 — exclusiv Android

**Flutter · Android · Română + Engleză · local-first**

## Noutăți v2.6
- Nucleu nativ C++17 pentru simularea discretă 3D a îndepărtării materialului (voxel).
- Verificare preliminară, prin eșantionare, a anvelopei sculei față de obstacole/zone de fixare dreptunghiulare.
- Limite explicite pentru memorie și numărul de eșantioane, potrivite pentru dispozitive mobile.
- Teste native pentru îndepărtarea materialului, intersecții și respingerea grilelor prea mari.
- Se păstrează fluxul CAM/Manufacturing Job IR și simularea 2.5D din v2.5.

## Stadiu real al integrării
Motorul 3D C++ este compilat și testat, dar încă nu este conectat la interfața Flutter prin FFI/JNI. Ecranul CAM Flutter rămâne momentan previzualizarea 2.5D din v2.5. Nu există încă viewport 3D interactiv, kernel OCCT integrat sau cinematică completă a utilajului.

Simularea voxel este o aproximație discretă, iar verificarea AABB este eșantionată. Niciuna nu certifică siguranța mașinii sau un program NC fără coliziuni. Nu folosi rezultatele pentru autorizarea prelucrării nesupravegheate.

## Compilare Android
```bash
bash scripts/build_android.sh
```

## Teste nucleu C++
```bash
cmake -S native -B build/native -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
```
