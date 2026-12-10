# NC Generator v3.2 — contract funcțional

## Operații acceptate în motorul Python
- `rapid`, `linear`: coordonate pe axe activate și validate față de limite.
- `arc`: `direction=cw|ccw`, `plane=G17|G18|G19`, coordonate finale și offseturi I/J, I/K sau J/K. Se verifică raza de început/final.
- `drill_cycle`: G81 demonstrativ, coordonate X/Y, Z, R și F.
- `peck_drill_cycle`: G83 demonstrativ, cu Q pozitiv și G80 de anulare.
- `tool_comp`, `tool_comp_cancel`: G41/G42/G40 demonstrativ, cu registru D.
- `tool_length`, `tool_length_cancel`: G43/G49 demonstrativ, cu registru H.

## Contract de siguranță
Toate comenzile sunt preluate din `code_map` al profilului. Comenzile nemapate, axele dezactivate, limitele depășite, avansurile invalide, arcele geometrice inconsistente și registrele invalide sunt respinse. Profilul de demonstrație nu are eliberare de producție.

## Limitări
Verificarea geometrică a arcelor nu este o simulare CAM. Ciclurile și compensările au semantici care diferă între FANUC, Haas, Siemens, Mazak, Okuma și alți controleri. Calificarea necesită manualul OEM, versiunea controlerului, opțiunile mașinii și teste pe simulatorul/controlerul exact.
