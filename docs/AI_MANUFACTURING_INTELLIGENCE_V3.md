# DartAi v3.0 — AI Manufacturing Intelligence

## Ce aduce
- Ingestie locală de TXT/MD/CSV/JSON/XML/YAML, PDF cu strat text și imagini prin Tesseract opțional.
- Hash SHA-256 pentru trasabilitatea fiecărui document; păstrează sursa, metoda, dimensiunea și avertismentele.
- Extragere euristică de indicii: controlere, familii tehnologice, modele, axe și dimensiuni cu conversie cm/in în mm. Fiecare rezultat are sursă, nivel orientativ și necesită confirmare.
- Căutare locală lexicală pe fragmente de documentație, cu identificator de sursă; nu pretinde semantic embeddings sau LLM.
- Propunere explicabilă a etapelor de proces și clasare transparentă a sculelor pe baza compatibilităților declarate.
- Validare structurală a axelor cinematice (nume unic, limite, unități, tip). Nu efectuează încă simulare cinematică completă.
- Interfață Dart de raportare și evaluare a condițiilor de eliberare.

## Limitele AI
Motorul inclus este determinist/offline și bazat pe euristici. Nu este un model neuronal multimodal, nu interpretează geometric complet desene, nu deduce parametri de așchiere și nu garantează corectitudinea documentației. OCR este opțional și depinde de Tesseract + Pillow; PDF text necesită pypdf. Un LLM local sau OpenAI poate fi conectat ulterior prin gateway, cu surse și validare obligatorii.

## Siguranță
- Nu generează G-code/NC.
- Nu promovează automat un candidat la fapt confirmat.
- Nicio recomandare de sculă nu devine selecție de producție fără revizuire inginerească.
- NC rămâne blocat până când desenul, materialul, profilul utilajului, prinderea, simularea și postprocesorul exact sunt validate separat.

## Testare
`python3 scripts/ai_v3/test_dartai_ai_v3.py`
