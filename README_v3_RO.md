# DartAi CAD/CAM v3.0 — Android Universal CNC

Versiunea 3 adaugă un nucleu offline de analiză manufacturieră bazat pe dovezi și trasabilitate. Este un motor euristic explicabil, nu un LLM multimodal certificat.

## Pornire teste AI
```bash
python3 scripts/ai_v3/test_dartai_ai_v3.py
```

## Analiza unui document
```bash
python3 scripts/ai_v3/dartai_ai_engine_v3.py --document manual.txt --output report.json
```
PDF: instalează `pypdf`. OCR imagini: instalează `pytesseract`, `Pillow` și Tesseract OCR în mediul de execuție.

## Stare
- Android project: surse Flutter păstrate și serviciu Dart v3 adăugat.
- APK: neconstruit/nevalidat în acest mediu.
- AI: motor determinist offline; OCR opțional; LLM local/cloud și multimodal complet nu sunt incluse.
- NC: nu este generat de motorul AI v3. Gate-ul de calificare existent rămâne obligatoriu.
