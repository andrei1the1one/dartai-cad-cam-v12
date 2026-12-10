# DartAi CAD/CAM v3.2.0 — raport de audit

Data: 2026-12-08  
Țintă: Android / Flutter, cu motor de referință Python pentru validarea NC.

## Livrat
- Motor NC Python v3.2 cu mapări G/M din profilul mașinii.
- Serviciu Dart v3.2 și ecran Android actualizat la NC v3.2.
- Interpolare circulară G02/G03 pentru planele G17/G18/G19; verifică poziția inițială, coordonatele finale și consistența razei.
- Cicluri demonstrative G81/G83, anulare G80, verificare axă Z inclusiv poziția R.
- Comenzi demonstrative pentru compensarea razei G41/G42/G40 și lungimii G43/G49.
- Suport profil pentru X/Y/Z/A/B/C/U/V/W; axele inactive sau coordonatele în afara limitelor sunt respinse.
- Preview HTML, profil demo, job JSON și program NC exemplu.

## Teste executate
- NC v3.2 Python: **17/17 PASS**.
- NC v3.1 Python: **10/10 PASS**.
- Copilot AI v2.9: **5/5 PASS**.
- Profil utilaj v2.8: **4/4 PASS**.
- Catalog universal: **PASS**, 68 profile, 2 emitters integrate.
- Catalog global: **PASS**, 29 producători, 37 familii, 26 modele, 8 variante, 49 controlere, 16 axe.
- Motor C++ nativ: **1/1 PASS**.
- Preview HTML: parser HTML **PASS**, sintaxă JavaScript `node --check` **PASS**.
- Profilul demonstrativ Haas DS-30Y: valid; rămâne blocat pentru producție deoarece nu este production-released.

## Limitări constatate
- Flutter SDK/Dart CLI nu sunt disponibile în mediul de construire; testele Flutter și compilarea APK nu au putut fi executate.
- Nu există calificare OEM pentru profilul ISO/FANUC-style demonstrativ.
- G81/G83, G41/G42, G43/G49 și M-codes sunt dialect/controller dependent; mapping-ul demonstrativ nu este recomandare universală.
- Programul exemplu demonstrează sintaxa și verificările de bază; nu este program de prelucrare verificat pentru o piesă sau mașină reală.
- Nu se revendică cinematică simultană multi-axă, TCP/RTCP, simulare completă de coliziuni, filetare, cicluri specifice de strunjire, transfer subarbore, sincronizare spindle/sub-spindle ori strategii complete de intrare/ieșire pentru compensarea sculei.
- Exportul NC de producție rămâne blocat fără profil exact, postprocesor calificat, documentație OEM, dovezi de testare și aprobare operator.

## Verdict
v3.2 extinde efectiv generatorul demonstrativ NC, dar nu este o versiune certificată pentru producție și nu trebuie conectată direct la utilaje fără integrarea și validarea postprocesorului exact.
