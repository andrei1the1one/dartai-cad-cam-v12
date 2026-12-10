# DartAi CAD/CAM 0.8.0 – Drawing review gate

Această versiune adaugă un filtru determinist între interpretarea desenului de către AI și generarea CAM pentru profiluri simple de strunjire.

## Noutăți

- `lib/services/drawing_review.dart`: verifică structural rezultatul extracției și semnalează blocajele înainte de CAM.
- `test/drawing_review_test.dart`: teste pentru cote lipsă, depășirea brutului/lungimii și cazul structural simplu.
- Documentație: `docs/DRAWING_REVIEW_GATE_0_8_0.md`.

## Statut real

- Implementat în cod: filtru structural determinist pentru rezultatul extractorului de strunjire.
- Teste adăugate: teste Flutter, dar nu au fost executate în acest mediu dacă SDK Flutter/Dart nu este disponibil.
- Nu este inclus: motor OCR complet, CAD kernel FreeCAD/OCCT integrat, CAM universal pentru frezare/4 axe/5 axe, simulator cinematic complet sau toate postprocesoarele.
- Generarea NC rămâne condiționată de verificarea operatorului și de simulare pe configurația exactă a mașinii.

Vezi `docs/BUILD_STATUS_0_8_0.md` și `docs/DRAWING_REVIEW_GATE_0_8_0.md`.
