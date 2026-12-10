# DartAi AI avansat v2.9 — arhitectură și limite

## Ce aduce
- Copilot explicabil cu rezultate structurate, sursă, nivel de încredere și marcaj obligatoriu de revizuire.
- Extracție de indicii din documentație text și PDF (PDF necesită `pypdf` instalat); păstrează hash SHA-256 și numele sursei.
- Identificare euristică de controlere, familii tehnologice, modele și valori de axe. Nu tratează potrivirile ca adevăr confirmat.
- Planificator de proces care semnalează intrări lipsă și blochează etapele cu risc.
- Clasificare preliminară a sculelor pe baza interfeței, familiei materialului, operației și referinței documentare.
- Contract pentru adaptoare de postprocesor și schemă pentru lanț cinematic.
- Serviciu Dart pentru integrarea copilotului în aplicația Android.

## AI online și offline
Motorul inclus este determinist și rulează local; oferă extracție euristică și planificare cu reguli explicabile. Interfața AI online existentă poate fi folosită separat prin gateway-ul configurat de utilizator. În această versiune nu se pretinde că există un model local LLM antrenat, OCR industrial complet sau un agent autonom care comandă mașina. Documentele scanate necesită OCR separat și confirmare manuală.

## Siguranță
- Niciun modul AI din v2.9 nu generează G-code.
- Nicio recomandare de sculă sau parametru nu este aprobare de proces.
- Valorile extrase au `needs_review=true`.
- Exportul NC rămâne supus gate-ului v2.8: profil exact, postprocesor calificat, documentație OEM, teste, simulare și aprobare operator.
- Contractul adapter interzice fallback-ul generic și ignorarea axelor/opțiunilor necunoscute.

## Testare
`python3 scripts/test_ai_copilot_v2_9.py`
`python3 scripts/test_machine_profile_v2_8.py`
`python3 scripts/validate_machine_profile_v2_8.py testdata/machine_profiles/haas_ds30y_reference.json`

Exemplul din `testdata/ai_v2_9/` este fixture sintetic pentru teste, nu manual OEM.
