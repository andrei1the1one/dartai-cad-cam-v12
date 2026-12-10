# DartAi CAD/CAM v2.9.0 — Android Only

**Direcție:** AI avansat, explicabil și controlat pentru fluxul industrial CNC.

### Module noi
- Copilot AI local cu extracție de dovezi din documentație și referințe de sursă.
- Recunoaștere euristică a controlerelor, modelelor, tehnologiilor și indiciilor despre axe.
- Planificator preliminar al procesului, cu identificarea lipsurilor și riscurilor.
- Clasificare preliminară a sculelor și contract pentru adaptoare de postprocesor.
- Model de lanț cinematic și serviciu Dart pentru integrarea în Android.

### Comenzi de test
```bash
python3 scripts/test_ai_copilot_v2_9.py
python3 scripts/test_machine_profile_v2_8.py
python3 scripts/validate_machine_profile_v2_8.py testdata/machine_profiles/haas_ds30y_reference.json
```

### Limitări reale
AI-ul din această etapă nu controlează utilajul și nu emite G-code. Extracția este euristică; documentele scanate au nevoie de OCR separat. Fiecare valoare trebuie confirmată. Nu este inclus un APK semnat.
