# DartAi CAD/CAM – Offline AI și flux autonom

## Scop
Un flux ghidat: fotografie/PDF -> extragere date -> geometrie 2D -> model 3D -> strategie CAM -> postprocesor specific -> verificări -> export NC. Automatizarea nu elimină confirmarea cotelor ambigue, alegerea semifabricatului, sculelor și datelor mașinii.

## AI offline
`lib/services/offline_ai_runtime.dart` implementează transport local fără fallback cloud:
- Ollama `/api/chat` pentru text JSON;
- Ollama `/api/chat` cu imagine Base64 pentru modele vision;
- endpoint OpenAI-compatible local `/v1/chat/completions` pentru llama.cpp server, LM Studio sau Ollama compatibil.

Runtime-ul nu descarcă modele și nu pornește servere. Acestea se instalează separat și utilizatorul configurează URL-ul/modelul. Pentru Android, `localhost` este telefonul; pentru model găzduit pe PC se folosește IP LAN și firewall configurat. Nu trimite chei sau imagini către cloud în aceste metode.

### OCR offline
Integrarea recomandată este PaddleOCR (Apache-2.0) ca serviciu local/embedded separat. El extrage text, tabele, cote și regiuni. Un VLM local interpretează relațiile dintre vederi și simboluri. OCR/VLM sunt surse de propuneri, nu autoritate dimensională.

## Reconstrucție CAD
- 2D: geometrie vectorială, entități, cote și constrângeri.
- 3D: solid parametric din vederi/cote și/sau STEP/IGES.
- 4D: nu este un format de model; în acest proiect înseamnă CAM cu o axă rotativă coordonată (de ex. X/Y/Z/A sau X/Y/Z/C), numai dacă profilul cinematic confirmă configurația.
- 5+ axe: extensie ulterioară, pe baza cinematicii mașinii.

Geometria trebuie să păstreze proveniența fiecărei cote: citită din desen, importată CAD, introdusă manual sau inferată. Cotele inferate rămân marcate și nu pot trece în NC fără confirmare.

## CAD/CAM extern
- FreeCAD + OCCT: integrare preferată pentru CAD parametric și kernel geometric.
- OpenCAMLib: algoritmi CAM selectați, după audit de licență și compatibilitate.
- CAMotics: simulare G-code pentru domeniul suportat; nu este simulator universal de 5 axe/strung multi-task.
- LinuxCNC: referință/integrare de control și interpretare RS-274, nu înlocuiește CAD/CAM.
- AutoCAD și Fusion 360 sunt produse Autodesk proprietare. DartAi poate importa/exporta formate standard și poate folosi API-uri în limitele licențelor; nu redistribuie executabile, surse proprietare sau API SDK-uri fără drept.

## Postprocesoare
Catalogul `config/postprocessor_catalog.json` enumeră familii uzuale. Statusurile au sens:
- `integrated`: există cod în proiect, dar necesită validare pe modelul/configurația exactă;
- `external-engine`: există post în proiectul extern indicat, trebuie integrat și verificat;
- `adapter-required`: este doar o intrare planificată, nu generează NC.

Nu există un postprocesor universal pentru „Fanuc”, „Siemens” sau „Haas”. Același control poate avea opțiuni, cicluri, M-code, axe și PLC diferite în funcție de producătorul mașinii.

## Pipeline autonom – porți obligatorii
1. Detectează calitatea imaginii și scalează după cote de referință.
2. OCR + detectare vederi + extragere simboluri.
3. Construiește modelul 2D și raportează cote lipsă/conflicte.
4. Reconstruiește 3D; cere confirmare dacă există mai multe soluții geometrice.
5. Încarcă profilul mașinii, cinematică, scule, semifabricat și material.
6. Planifică operațiile CAM numai pentru tehnologiile implementate.
7. Generează trasee și aplică postprocesorul specific mașinii.
8. Rulează verificare statică, cinematică și simulare de îndepărtare material unde există suport.
9. Exportă NC cu raport, surse, versiuni și avertismente.
10. Operatorul aprobă programul și îl verifică în simulatorul/controlul producătorului.

## Siguranță
Un NC nu poate fi etichetat „production-ready” doar pentru că AI a terminat fluxul. Fără model cinematic exact, scule/portscule, prindere, offseturi și verificare pe control, exportul rămâne nevalidat. DartAi nu trimite automat programe la mașină.
