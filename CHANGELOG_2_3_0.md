# DartAi CAD/CAM 2.3.0 — Postprocessor qualification gate

## Obiectiv
Transformă catalogul de controlere din 2.2.0 într-un flux controlat de calificare a postprocesoarelor, legat de configurația exactă a utilajului.

## Adăugat
- `PostprocessorQualification`: poartă fail-closed pentru maturitatea postprocesorului.
- `MachinePostBinding`: amprentă SHA-256 deterministă pentru ID mașină, controler, versiune, tehnologie, axe și opțiuni.
- `PostQualificationEvidence`: proveniență/licență/versiune, teste golden, program NC de referință, simulare și aprobare tehnologică.
- Separare explicită între generarea unui preview și eliberarea NC.
- Teste automate pentru post catalog-only, preview fără certificare, amprentă greșită și calificare completă.

## Reguli
- Catalogul sau numele controlerului nu autorizează generarea NC.
- Un post integrat/testat poate produce doar preview până la calificarea mașinii exacte.
- Eliberarea NC cere `machineVerified`, fixture tests, fingerprint identic, revizie NC de referință, simulare și aprobare.
- Schimbarea opțiunilor, axelor, controlerului sau versiunii invalidează amprenta și dovezile asociate.

## Limite
Această etapă adaugă infrastructura de calificare, nu postprocesoare noi și nu certifică Haas DS-30Y sau Victor Vturn A26Y. Poarta trebuie conectată în etapa următoare la toate căile de export NC; codul existent de generare nu este declarat certificat prin această etapă.
