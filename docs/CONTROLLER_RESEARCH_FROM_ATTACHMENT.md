# Matrice producători CNC și controlere — extras din atașament

Sursa: `Download/CNC_Manufacturer_Controller_Matrix.xlsx`, foi `Matrix`, `Specs`, `Control Reference`, `Sources`. Fișierul notează cercetare din noiembrie 2026. Acesta este material furnizat de utilizator; datele nu au fost reverificate individual cu fiecare producător în această etapă.

## Producători și familii de control menționate
- Haas — Haas NGC.
- DMG Mori — FANUC 0i-F Plus, FANUC 30i/31i-B, Siemens SINUMERIK 840D sl/ONE; sunt menționate și HEIDENHAIN și MAPPS/Mitsubishi pentru anumite configurații.
- Mazak — MAZATROL Smooth, inclusiv EIA/ISO pe anumite moduri și familii.
- Okuma — OSP-P500 L/M/S.
- Doosan / DN Solutions — FANUC 0i-TF Plus, FANUC 31i-B5, Siemens 840D sl / SINUMERIK ONE pe unele configurații, HEIDENHAIN pe anumite modele.
- Hyundai WIA — FANUC 0i-TF Plus; Siemens 828D pe anumite strunguri.
- Matsuura — FANUC 31i-B5 / G-Tech.
- FANUC ROBODRILL — FANUC 31i-B5 Plus / 31i-B Plus.

## Relevanță arhitecturală
Matricea arată de ce catalogul DartAi trebuie să modeleze combinația exactă **constructor + model mașină + control + versiune/opțiuni + cinematică**, nu doar marca controlerului. De exemplu, aceeași familie Haas NGC apare pe strunguri X/Z, strunguri cu axa Y și freze 5 axe cu TCPC/DWO; aceste configurații nu au același postprocesor.

## Reguli de proiectare derivate
1. `MachineCapabilityProfile` nu trebuie dedus din simpla selecție „Fanuc” sau „Haas”.
2. Memoria programului, look-ahead și viteza de procesare sunt date descriptive, nu criterii de generare G-code.
3. Numărul de axe simultane nu este suficient pentru CAM: trebuie modelate cinematica, direcțiile, limitele, axele capabile de interpolare și opțiunile instalate.
4. Fiecare postprocesor trebuie legat de configurația NC exactă și testat cu programe de referință.
5. Controlerele din matrice sunt ținte candidate pentru roadmap, nu postprocesoare disponibile în DartAi 1.2.0.

## Prioritizare pentru roadmap
- Etapa A: Haas DS-30Y / NGC și Victor Vturn A26Y / Fanuc 0i-TF, strict X/Z pentru emitter-ele actuale.
- Etapa B: FANUC 0i-TF Plus / 0i-MF Plus pentru familii distincte de strung și freză; nu un singur post generic.
- Etapa C: Siemens 840D sl / SINUMERIK ONE, Mazak EIA/ISO și Okuma OSP-P500 — numai după obținerea manualelor și a fișierelor NC aprobate pentru mașina exactă.
- Etapa D: 5 axe și mill-turn după model cinematic, verificarea axelor simultane și simulare.

## Limitări ale sursei
Fișierul combină materiale primare și secundare; unele surse din foaia `Sources` sunt broșuri distribuitori sau agregatoare. Datele de model, opțiuni, memorie și performanță pot varia după an, regiune, NCU/CPU, opțiuni și versiune. Înainte de a crea un profil executabil, confirmă configurația cu manualul OEM și oferta mașinii concrete.
