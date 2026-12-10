# Matrice de suport CNC — DartAi CAD/CAM 1.1.0

Catalogul informativ din `lib/services/postprocessor_registry.dart` listează 23 de familii/dialecte. Numai două au emitere NC concretă în codul acestei versiuni; celelalte intrări sunt clasificări și cer adaptoare sau motoare externe.

## Postprocesoare executabile incluse

| Profil | Control | Tehnologie emisă | Maturitate |
|---|---|---|---|
| Haas DS-30Y | Haas NGC | Strunjire X/Z, funcțiile din generatorul existent | Derivat din exemple; neverificat industrial |
| Victor Vturn A26Y | Fanuc 0i-TF | Strunjire X/Z, funcțiile din generatorul existent | Derivat din exemple; neverificat industrial |

Axa Y, axa C, sculele antrenate, sincronizarea arborilor, transferul piesei, subarborele și simularea cinematică nu sunt implementate complet de generatorul inclus. Faptul că o mașină are o axă nu înseamnă că DartAi știe să o programeze.

## Familii care necesită adaptoare dedicate

Fanuc frezare, Siemens SINUMERIK, Heidenhain, Mazak/Mazatrol, Okuma, Mitsubishi, Brother, Syntec, GRBL, LinuxCNC, Mach3/Mach4, routere, laser, plasmă și EDM nu au postprocesoare executabile în această versiune.

Pentru fiecare profil nou trebuie implementate și testate:
- dialectul exact și versiunea controlerului;
- maparea axelor și cinematicii;
- ciclurile fixe și parametrii lor;
- codurile M specifice mașinii;
- schimbul de scule, origini, limite și secvențe de siguranță;
- teste golden-file pe programe aprobate;
- simulare cu modelul cinematic real.

## Contract de extensie

1. Implementează `CncPostProcessor` pentru dialectul exact.
2. Creează `PostProcessorProfile` cu axele și operațiile efectiv implementate.
3. Înregistrează adaptorul prin `PostProcessorRegistry.register`.
4. Păstrează `sourceDerivedUnverified` până la validarea pe controlerul/mașina exactă.
5. Nu utiliza `machineValidated` fără dovezi: manual, test NC, simulare și aprobare tehnologică.

Registrul refuză ID-urile necunoscute. Nu selectează automat Haas sau alt profil ca fallback.
