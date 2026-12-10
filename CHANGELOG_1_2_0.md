# DartAi CaD/CaM 1.2.0 — Manufacturing Contract Foundation

## Nou în această versiune
- Contract CAM neutru (`ManufacturingJob`) separat de interfață, AI și postprocesoare.
- Proveniență pentru fiecare cotă: desen, CAD importat, confirmare operator sau inferență.
- Gate determinist: cote neconfirmate, mașină necunoscută, operații nesuportate, scule lipsă și axe neacoperite blochează postprocesarea.
- Separare explicită între axele declarate ale mașinii și axele emise efectiv de postprocesor.
- Profiluri inițiale pentru Haas DS-30Y și Victor Vturn A26Y/Fanuc 0i-TF; ambele rămân neverificate industrial.
- Teste unitare pentru proveniența cotelor, blocarea axei Y, mașină necunoscută și serializarea deterministă a contractului.
- Preview web standalone pentru fluxul și porțile de validare.

## Limitări intenționate
- Nu este adăugat un postprocesor nou.
- Nu este pretins CAM 2.5D/3D, simulare cinematică sau detectare de coliziuni.
- Nu se emite G-code din noul contract. Contractul este un strat de verificare înaintea conectării la generatoare.
- Flutter/Dart nu au fost disponibile în mediul de construire; testele Dart trebuie rulate într-un mediu Flutter real.
