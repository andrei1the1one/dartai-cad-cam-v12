# DartAi CAD/CAM v3.2.0 — Generator NC extins

v3.2 extinde generatorul demonstrativ v3.1 cu:
- interpolare circulară G02/G03 în planurile G17/G18/G19, cu verificare geometrică a razelor și poziției inițiale;
- cicluri demonstrative G81 și G83, urmate de anulare G80;
- compensare rază sculă G41/G42/G40 și lungime sculă G43/G49 prin mapări configurabile;
- validarea axelor X/Y/Z/A/B/C/U/V/W și a limitelor din profil;
- blocare fail-closed pentru operații sau coduri nemapate.

## Fișiere principale
- `scripts/nc_v3_2/nc_program_generator_v3_2.py` — motor Python de referință și validare.
- `lib/services/nc_program_generator_v3_2.dart` — motor Dart pentru interfața Android.
- `lib/screens/nc_program_screen.dart` — ecran NC v3.2.
- `config/nc_v3_2/iso_multiaxis_demo_profile.json` — profil demonstrativ ISO/FANUC-style, necalificat OEM.
- `testdata/nc_v3_2/DARTAI_V32_MULTI_FUNCTION_PREVIEW.nc` — program demonstrativ.
- `web_preview/nc_generator_v3_2.html` — previzualizare interactivă.

## Limitări și siguranță
Acesta nu este un postprocesor universal sau certificat. G81/G83, G41/G42, G43/G49 și M-codes sunt specifice dialectului/controlerului și opțiunilor mașinii. Programul demonstrativ nu este destinat execuției. Nu sunt implementate/validate cinematică simultană multi-axă, TCP/RTCP, simulare completă de coliziuni, filetare, cicluri de strunjire sau sincronizare subarbore. Exportul de producție rămâne blocat. APK-ul Android nu a fost compilat în acest mediu.

## Teste
- Generator Python v3.2: 15 teste.
- Generator Python v3.1: 10 teste.
- Copilot AI v2.9: 5 teste.
- Profil utilaj v2.8: 4 teste.
- Catalog CNC și motor C++: verificate separat în raportul de audit.
