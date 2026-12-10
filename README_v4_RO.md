# DartAi CAD/CAM v4.0.0 — Android Universal CNC

v4 introduce motorul determinist de planificare tehnologică, cu dovezi și verificări explicabile. Include un ecran Android nou (`AI Plan v4`), serviciu Dart, motor Python de referință, teste și previzualizare HTML.

## Pornire

```bash
python3 scripts/ai_v4/manufacturing_planner_v4.py testdata/ai_v4/turning_job_example.json --output plan.json
python3 scripts/ai_v4/test_manufacturing_planner_v4.py
```

## Limitări

Motorul propune operații, nu produce trasee CAM, parametri de așchiere sau G-code. Nu face simulare cinematică/coliziuni și nu califică utilaje. Datele de material, mașină, axe și scule trebuie susținute de documentație și confirmate de inginer. Eliberarea NC de producție rămâne dezactivată.

Consultă `docs/MANUFACTURING_PLANNER_V4.md` și `AUDIT_REPORT_4_0_0.md`.
