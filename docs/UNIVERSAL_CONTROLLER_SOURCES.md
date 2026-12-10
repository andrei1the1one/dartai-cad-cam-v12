# Surse primare pentru catalogul universal

Verificate la 1 decembrie 2026. Catalogul identifică familii și ecosisteme; nu certifică postprocesor executabil.

- Autodesk Fusion Post Library: https://cam.autodesk.com/hsmposts — posturi pentru frezare, strunjire, mill-turn, cutting, additive și roboți; fiecare post trebuie potrivit mașinii și testat.
- Autodesk Post Library reference: https://help.autodesk.com/cloudhelp/ENU/Fusion-CAM/files/MFG-POST-PROCESSOR-LIBRARY-REF.htm — categorii și familii de posturi.
- FreeCAD CAM post documentation: https://github.com/FreeCAD/FreeCAD-documentation/blob/main/wiki/CAM_Post.md — posturi Centroid, Dynapath, GRBL, JTech, LinuxCNC, Mach3/Mach4, OpenSBP, Smoothie, UCCNC etc.
- LinuxCNC G-code overview: https://linuxcnc.org/docs/html/gcode/overview.html — dialect RS274/NGC specific LinuxCNC.
- LightBurn controller requirements: https://github.com/LightBurnSoftware/Documentation/blob/master/PreReq.md — Ruida, Trocen, Smoothie, GRBL și Marlin.
- LightBurn device types: https://docs.lightburnsoftware.com/latest/Reference/DeviceTypes/ — GRBL, Ruida, Trocen, TopWisdom, Marlin, Smoothie, xTool și alte profile.
- LightBurn laser controller families: https://docs.lightburnsoftware.com/2.0/Explainers/LaserTypes/ — separă G-code, DSP și Galvo; EZCAD2/BSL au fluxuri distincte.

## Concluzie de compatibilitate
Nu există un singur format universal pentru toate CNC-urile. Chiar și în interiorul unei familii, opțiunile, versiunea firmware, cinematica și M-code-urile pot schimba rezultatul. Prin urmare, catalogul DartAi este un registru extensibil, iar emiterea NC rămâne blocată până la existența adaptorului exact.
