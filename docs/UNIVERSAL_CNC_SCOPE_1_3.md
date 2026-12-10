# DartAi Universal CNC Scope — 1.3.0

## Obiectiv
DartAi trebuie să poată planifica fabricația pentru tehnologii subtractive, de tăiere, electroeroziune, aditive și robotice. „Universal” înseamnă arhitectură extensibilă și catalog de adaptoare, nu un singur dialect G-code pretins compatibil cu orice utilaj.

## Familii tehnologice
- Strunjire: 2/3/4 axe, Y/C, subarbore, scule antrenate, sincronizare arbori.
- Frezare: 2D/2.5D/3D, 3+2, 4/5 axe simultane, routere și centre de prelucrare.
- Tăiere: laser CO2/fibră/diode, plasmă, oxigaz, waterjet.
- EDM: wire EDM 2/4 axe și sinker EDM.
- Aditiv: FDM/FFF, SLA/MSLA, SLS și LPBF metal.
- Robotic: ABB RAPID, KUKA KRL, FANUC TP/LS, Yaskawa INFORM, Kawasaki AS.

## Principiu fundamental
Modelul CAM neutru (Manufacturing Job IR) descrie intenția, geometria, operațiile, sculele, materialul, cinematică și toleranțele. Postprocesorul determinist traduce numai operațiile suportate în dialectul exact al mașinii/controlerului. AI-ul nu este postprocesor.

## Niveluri de suport
1. `integrated`: cod emitter prezent; nu înseamnă validat industrial.
2. `external_engine`: necesită un motor extern sau import de post; se verifică separat licența.
3. `adapter_required`: profil/catalog existent, dar nu există emitter executabil în DartAi.
4. `machine_specific`: necesită identificarea exactă a utilajului, opțiunilor și parametrilor.

Doar Haas DS-30Y și Victor Vturn A26Y/Fanuc 0i-TF au emitere concretă în codul moștenit la această versiune, și numai pentru subsetul documentat X/Z. Restul catalogului este registru de compatibilitate planificată, nu promisiune de generare NC.

## Profilul minim obligatoriu al mașinii
- producător, model, serie/revizie;
- controler, versiune firmware/NC și opțiuni activate;
- cinematică, axe, direcții, limite și puncte zero;
- unități, planuri, moduri de coordonate, compensări;
- scule, magazie, portscule, capete, arbori și auxiliare;
- M-code, macro-uri, cicluri și convenții de schimbare sculă;
- format fișier, transmisie și handshake, dacă este cazul.

Dacă aceste date lipsesc, aplicația poate genera doar o simulare neutră sau un fișier demonstrativ etichetat, nu NC pentru mașină.

## Aditiv: proces separat
Slicerele FDM/resin/metal au cerințe specifice: temperaturi, extrudare, retracție, ventilatoare, încălzire, expunere, recoating, atmosferă și parametri laser. Nu se transformă traseul de frezare într-un G-code de imprimantă prin simpla schimbare a postului.

## Robotică
Un post robot trebuie să gestioneze TCP, cadre, articulații, limite, singularități și coliziuni. Validarea trebuie făcută în simulatorul producătorului (de ex. RobotStudio pentru ABB), înainte de transfer.

## Criterii de acceptare pentru un post nou
- specificație primară a controlerului și modelului;
- licență și proveniență a codului;
- teste golden-file și teste de regresie;
- validare sintactică și semantică pe dialect;
- simulare cinematică/material removal potrivită procesului;
- confirmare pe mașină în dry-run/single-block de către operator calificat;
- identificator și versiune imuabile ale profilului/postului.
