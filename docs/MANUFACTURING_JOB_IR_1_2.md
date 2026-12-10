# Manufacturing Job IR — schema logică v1

`ManufacturingJob` este reprezentarea neutră dintre interpretarea desenului și CAM/postprocesor. Nu este G-code și nu este un model CAD geometric.

## Principii
1. Fiecare cotă are proveniență și stare de confirmare.
2. Valorile inferate nu pot intra în etapa de postprocesare.
3. Mașina fizică și capabilitățile postprocesorului sunt două lucruri diferite.
4. Operațiile trebuie să fie implementate explicit pentru profilul selectat.
5. Lipsa unui profil exact blochează fluxul; nu există fallback generic.
6. Auditul IR nu simulează coliziuni și nu certifică programul NC.

## Entități
- `SourcedDimension`: ID, valoare, unitate, origine, referință la desen/CAD, confirmare, toleranțe.
- `ToolDefinition`: sculă, tip, diametru, rază, turație maximă, portsculă.
- `ManufacturingOperation`: ordine, tip, axe, sculă și parametri de așchiere.
- `MachineCapabilityProfile`: axe fizice declarate, axe emise de post, operații suportate, ID post și stare de validare.
- `ManufacturingJobAudit`: findings blocker/warning/info.

## Reguli de blocare
- ID/versiune/unități invalide;
- material sau semifabricat lipsă;
- cotă neconfirmată sau nenumerică;
- sculă lipsă sau invalidă;
- operație neimplementată;
- axă absentă din mașină sau neacceptată de emitter;
- turație ori parametri de așchiere invalizi;
- profil de mașină necunoscut sau nepotrivit.

## Profilurile inițiale
Haas DS-30Y și Victor Vturn A26Y au axe fizice declarate separat de setul de axe emise. În 1.2.0, emitter-ele existente rămân limitate la X/Z. Faptul că o mașină are Y/C și scule antrenate nu înseamnă că generatorul poate programa acele funcții.

## Integrare următoare
- adaptoare de intrare DrawingExtractor -> SourcedDimension;
- adaptor TurningPart/CuttingData -> ManufacturingJob;
- validare geometrie și operații;
- conectare la `PostprocessorRegistry` numai după trecerea auditului;
- serializare versionată și hash de conținut pentru job;
- teste golden-file și simulare independentă pentru fiecare mașină/controler.
