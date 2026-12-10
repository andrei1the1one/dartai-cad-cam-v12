# Siguranță și limite de validare

DartAi este un asistent CAD/CAM. Nu este un sistem de control certificat și nu certifică programe NC.

## Flux obligatoriu
1. Import desen și extragere AI.
2. Revizuire manuală a cotelor, toleranțelor, materialului și semifabricatului.
3. Validare geometrică deterministă.
4. Selectare profil de mașină/controler exact.
5. Generare CAM numai pentru operații implementate.
6. Postprocesare cu adaptor explicit.
7. Validare statică și simulare externă cu mașina/sculele/prinderile reale.
8. Aprobare de către operator/programator înainte de orice transfer la control.

## Ce înseamnă testele incluse
Testele unitare verifică anumite reguli de model, generator și șiruri de ieșire. Ele nu demonstrează lipsa coliziunilor, corectitudinea tuturor ciclurilor, timpii reali, integritatea piesei sau siguranța la rulare.

## Reguli fail-closed
- Fără cote obligatorii: CAM blocat.
- Fără profil de mașină exact: postprocesare blocată.
- Operație/axă neimplementată: export blocat.
- AI indisponibil sau răspuns invalid: nu se substituie cote fictive.
- Postprocesor neverificat: avertisment clar și aprobare manuală obligatorie.
- Niciun program nu este trimis automat către CNC.

## Starea acestei versiuni
- Implementat în sursă: flux de strunjire limitat, extracție desen asistată AI, review gate, două adaptoare de strunjire bazate pe sursele furnizate, punte macro FreeCAD și preview web. FrozenSpec/SQLite există ca modul, dar nu este conectat complet la ecranele de proiect.
- Parțial/experimental: persistență desktop, punte FreeCAD (macro-ul trebuie rulat cu FreeCAD instalat), generarea CAM limitată.
- Neimplementat: CAM general de frezare, 4/5 axe, simulare cinematică/coliziuni, toate dialectele CNC.
