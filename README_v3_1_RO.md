# DartAi CAD/CAM v3.1.0 — Android NC Generator

Versiunea 3.1 adaugă un ecran Android `NC v3.1` și un serviciu de generare pentru previzualizare NC.

## Axe
- Liniare: X, Y, Z, U, V, W
- Rotative: A, B, C
- Fiecare axă are comutator `enabled` și limite min/max în profil. Axele dezactivate sau în afara limitelor sunt respinse.

## Coduri demonstrative
G00 rapid, G01 interpolare liniară, G17 plan XY, G20/G21 unități, G40 anulare compensare, G80 anulare ciclu, G90 absolut, G94 avans/minut, G54 origine, M03/M04 sens arbore, M05 oprire arbore, M08/M09 lichid răcire, M30 sfârșit program.

## Teste
- Generator Python v3.1: 10/10 PASS.
- Copilot AI v2.9: 5/5 PASS.
- Profil utilaj v2.8: 4/4 PASS.
- Catalog universal: PASS (68 profile; 2 emitters integrate).
- Catalog global: PASS (29 producători, 37 familii, 26 modele, 49 controlere).
- Test C++ nativ: 1/1 PASS.

## Limitări
Profilul de demonstrație este ISO/FANUC-style și nu este un postprocesor certificat pentru niciun model OEM. Programul NC este preview numai, nu program de producție. Nu se generează încă interpolare circulară G02/G03, cicluri fixe, compensări, TCP/RTCP, cinematică simultană multi-axă, transfer subarbore, scule antrenate sau M-codes specifice utilajului.

APK-ul Android nu a fost construit în acest mediu: Flutter SDK nu este disponibil. Codul Flutter a fost adăugat în proiect, dar trebuie compilat și testat pe toolchain Android înainte de instalare.
