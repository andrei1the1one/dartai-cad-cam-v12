# Registru preliminar licențe — surse primare consultate la 01.12.2026

Acest registru este orientativ și nu este consultanță juridică. Nu s-a copiat cod din proiectele externe în DartAi 1.2.0. Înainte de includerea unui modul trebuie fixate commit/tag-ul și verificate toate licențele tranzitive, fișierele NOTICE, asset-urile, postprocesoarele și dependențele binare.

| Proiect | Rol | Licență identificată în sursa primară | Decizie pentru 1.2.0 |
|---|---|---|---|
| FreeCAD | CAD/CAM extern | LGPL-2.1 (repo oficial) | Integrare ca proces separat/API; audit dependențe |
| OCCT | Kernel geometric | LGPL-2.1 + excepția OCCT | Candidat principal; livrare dinamică și notificări/obligații LGPL de analizat |
| OpenCAMLib | Algoritmi toolpath 3D | LGPL-2.1 | Adaptor separat după test tehnic și verificarea licenței exacte a tag-ului |
| CadQuery | CAD parametric Python | Apache-2.0 | Serviciu CAD extern posibil; OCP/OCCT și dependențe se verifică separat |
| bCNC | GRBL sender/editor | GPL-2.0 | Nu se încorporează în nucleul DartAi proprietar; referință / proces extern separat |
| ivaCAM | CAM 2D/2.5D | GPL-3.0-or-later | Nu se copiază codul în aplicația principală fără strategie GPL |
| CAMotics | Simulare frezare | GPL-2.0 | Evaluare ca proces extern; domeniu limitat |
| OpenCAMStudio | CAM experimental | GPL-3.0-only | Nu se integrează în această etapă |

## Linkuri primare
- FreeCAD LICENSE: https://github.com/FreeCAD/FreeCAD/blob/main/LICENSE
- OCCT LICENSE: https://github.com/Open-Cascade-SAS/OCCT/blob/master/LICENSE_LGPL_21.txt
- OCCT exception: https://github.com/Open-Cascade-SAS/OCCT/blob/master/OCCT_LGPL_EXCEPTION.txt
- OpenCAMLib: https://github.com/aewallin/opencamlib
- CadQuery LICENSE: https://github.com/CadQuery/cadquery/blob/master/LICENSE
- bCNC LICENSE: https://github.com/vlachoudis/bCNC/blob/master/LICENSE.md
- ivaCAM LICENSE: https://github.com/FLK-Corentin/CNC---Gcode/blob/main/LICENSE

## Obligații de release
- Păstrează copii exacte ale licențelor pentru fiecare versiune fixată.
- Generează SBOM pentru binarele Android și Windows.
- Separă procesele GPL de aplicația principală până la o revizie juridică.
- Pentru OCCT, respectă LGPL-2.1 și excepția OCCT; excepția pentru headere nu elimină celelalte obligații LGPL.
- Nu presupune că licența repository-ului acoperă automat toate posturile, modelele, fonturile, documentațiile și asset-urile din el.
