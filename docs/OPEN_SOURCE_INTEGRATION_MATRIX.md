# Matrice integrare open-source și licențe

| Proiect | Rol posibil | Licență observată în sursa publică | Integrare planificată |
|---|---|---|---|
| FreeCAD | CAD parametric, CAM workbench, posturi | LGPL-2.1-or-later | Proces separat / API Python / schimb STEP-DXF |
| Open CASCADE Technology | Kernel B-rep, STEP/IGES | LGPL-2.1 cu excepție OCCT | C++ shared library și ABI stabil |
| OpenCAMLib | Algoritmi de toolpath | Verificare obligatorie a licenței versiunii/forkului | Adaptor CAM selectiv |
| PaddleOCR | OCR offline pentru cote și text | Apache-2.0 | Runtime local sau pachet separat |
| llama.cpp | Inferență LLM/VLM locală | MIT | Server local OpenAI-compatible / binding nativ ulterior |
| CAMotics | Simulare G-code | GPL-2.0 | Proces extern pentru subsetul suportat |
| LinuxCNC | Interpreter/control RS-274 | GPL-2.0 / LGPL în componente | Referință și testare dialect; nu este CAD/CAM |
| bCNC | Sender/editor/utilitare CNC | GPL-2.0 | Referință și integrare numai după audit |

## Proprietar / comercial
AutoCAD și Fusion 360 nu sunt open-source. Nu se includ binare, cod-sursă sau componente Autodesk în distribuția DartAi. Se pot folosi import/export STEP, IGES, DXF și API-uri Autodesk numai în condițiile licențelor și termenilor aplicabili. Orice plugin/API distribuit separat trebuie verificat juridic înainte de release.

## Obligații
Această matrice este o listă de lucru, nu aviz juridic. Înainte de distribuție: fixează commit/tag, salvează LICENSE și NOTICE, generează SBOM, verifică licențele dependențelor tranzitive, păstrează modificările și oferă codul sursă corespunzător acolo unde licențele copyleft o cer. Nu copia direct posturi sau cod terț în nucleul proprietar fără verificare de compatibilitate.
