# DartAi CaD/CaM (fost CNC AI Studio) — audit tehnic 0.3.1

Data auditului: 2026-11-09
Bază examinată: arhiva `cnc_ai_studio_v0_2(1).zip` și arhiva de exemple `HAAS DS30Y.zip` furnizate în conversație.

## Rezumat

Proiectul este o aplicație Flutter cu un generator determinist, limitat la anumite operații de strunjire exterioară. Nu este încă un sistem CAM general și nu poate genera în mod justificat programe pentru „orice tip de CNC”.

## Ce există în cod

- UI Flutter pentru proiecte, mașini, setări AI, generator și rezultat.
- Extragere propusă de cote dintr-o imagine prin Anthropic, OpenAI sau Ollama.
- Model de piesă de strunjire cu profil exterior, filet exterior opțional și retezare.
- Generator de cod separat de postprocesoarele Haas DS-30Y și Victor Vturn A26Y.
- Previzualizare simplificată a segmentelor G00/G01.
- Teste unitare pentru modele, generator, postprocesoare și parserul de desen.

## Limite confirmate

- Modelul piesei reprezintă doar profilul exterior simplificat; nu descrie alezaje, canale, degajări, contrapante sau geometrii 3D generale.
- Promptul AI cere explicit ignorarea prelucrărilor interioare, canalelor și degajărilor. Prin urmare, aceste date nu pot alimenta generatorul actual.
- Postprocesorul Haas documentează explicit lipsa suportului pentru scule rotative, axa C/Y, transfer pe subarbore, gravură și compensarea razei.
- Fișierele NC Haas furnizate conțin comenzi și cicluri care nu sunt generate de aplicația actuală. De exemplu, O25465.nc include G243, G17/G19, G41, G76, G199, M133/M135 și coduri M specifice mașinii. Prezența acestor coduri în exemple nu dovedește singură semantica sau siguranța lor; acestea trebuie asociate manualului și configurației efective.
- Previzualizarea actuală nu este simulare de material îndepărtat, cinematică sau coliziuni.
- Nu există încă un mecanism complet de modelare a cinematicii mașinii, limitelor axelor, portsculelor, bacurilor, pinolei și subarborelui.
- Citirea AI produce o propunere structurată, nu o măsurare metrologică. Nu există încă verificare automată independentă a tuturor cotelor și toleranțelor din desen.

## Modificări în versiunea 0.3

- Versiunea aplicației a fost ridicată la `0.3.0+2`.
- Validarea piesei respinge coordonate nefinite, diametre nepozitive, puncte duplicate și parametri de filet în afara limitelor de bază.
- `CuttingData.validate()` verifică valori finite/pozitive pentru regimuri, domeniul numerelor de sculă și corecție, formatul numărului de program și originile G54–G59.
- Generatorul refuză intrările care nu trec validarea piesei și a datelor tehnologice.
- Au fost adăugate teste pentru câteva clase noi de intrări invalide.

Aceste verificări sunt validări de domeniu, nu validări tehnologice complete. Nu garantează că o traiectorie evită coliziunile sau că regimurile de așchiere sunt adecvate.

## Verificări încă neefectuate

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- build Android și Windows

Motiv: mediul în care s-a făcut auditul nu are Flutter SDK instalat. Arhiva nu trebuie tratată ca release compilat sau testat până când CI rulează cu succes.

## Priorități tehnice următoare

1. Obținerea manualelor oficiale și a configurației exacte pentru fiecare utilaj/controler.
2. Teste de regresie pe programe reale anonimizate, cu rezultate comparate cu simularea controlerului/CAM.
3. Specificație geometrică independentă de AI și reprezentare CAD reală (2D/3D).
4. Motor CAM separat pe tipuri de operații; nu extinderea generatorului simplu prin adăugarea de șiruri G-code.
5. Postprocesoare versionate per model/opțiuni/controler și teste golden.
6. Simulator cu cinematică, stoc, scule, portscule, prinderi și verificare de coliziuni.
7. CI Android + Windows care execută analiză, teste și build-uri înainte de distribuire.

## GitHub

Căutarea în depozitele GitHub instalate/conectate nu a returnat un repository CNC AI Studio accesibil în această sesiune. Nu a fost creat sau modificat niciun repository remote. Pentru commit și CI este necesar repository-ul `owner/name` și accesul lui prin integrarea GitHub.


## Corecție suplimentară 0.3.1 — degroșare pe axa Z

În revizia următoare a fost corectată o problemă dimensională în calculul capătului trecerii de degroșare. Codul anterior adăuga `allowance` (definit ca adaos radial, în mm pe rază) la coordonata Z. Acest lucru amesteca două axe și deplasa capătul trecerii axial fără o justificare geometrică. Acum adaosul este folosit la calculul pragului de diametru (`X`), iar `_zLimit` furnizează coordonata `Z` fără un offset suplimentar.

A fost actualizat testul pentru umărul de la Z-40 și adăugat un test de regresie care compară două valori diferite ale adaosului radial. Aceste teste sunt adăugate în sursă, dar nu au fost executate: Flutter SDK nu este disponibil în mediul de lucru. Corecția nu transformă generatorul într-un CAM validat și nu reprezintă certificare de siguranță.


## Extindere 0.3.1 — build Android și clarificare G76 Haas

- A fost adăugat workflow-ul `.github/workflows/build-android.yml`: generează folderul Android dacă lipsește, execută `pub get`, `analyze`, `test`, construiește APK release și publică artefactul. Workflow-ul este configurat, dar nu a fost rulat în această sesiune.
- README-ul explică acum că arhiva sursă nu include folderele native `android/` și `windows/`; acestea sunt generate cu Flutter CLI sau de workflow-urile CI.
- Comentariile și documentația pentru `M24` au fost corectate: documentația Haas definește M24 ca dezactivare a șanfrenului la ieșirea din G76/G92, nu ca un M-code arbitrar specific mașinii. Comportamentul este modal și trebuie corelat cu setările 95/96.
- Documentația Haas descrie G76 cu `K` ca înălțime a filetului pe rază, `D` ca adâncime a primei treceri, `F` ca pas/lead, `A` ca unghi al vârfului și `P1`–`P4` ca metode de așchiere. Generatorul rămâne limitat la o configurație fixă `A60 P1`; nu deduce automat metoda potrivită pentru orice filet.

Surse oficiale Haas consultate:
- G76, parametri și setările 95/96: https://legacy-aem.haascnc.com/content/haascnc/en/service/codes-settings.type%3Dgcode.machine%3Dlathe.value%3DG76.html
- M23/M24, activare/dezactivare șanfren filet: https://www.haascnc.com/service/codes-settings.type%3Dmcode.machine%3Dlathe.value%3DM23.html
- Recomandări pentru A/P la G76: https://legacy-aem.haascnc.com/content/haascnc/en/service/troubleshooting-and-how-to/troubleshooting/lathe-chatter---troubleshooting.html

Nici build-ul Android, nici build-ul Windows și nici testele Flutter nu au fost executate local sau în GitHub Actions în această sesiune.

## Revizia 0.3.2 – validator static G-code

A fost adăugat `GcodeValidator`, conectat la ecranul rezultatului. Verifică un set limitat de condiții: paranteze de comentariu, axe duplicate în bloc, conflicte G00/G01/G02/G03, M03+M04 simultan, valori F/S nepozitive, G96 fără o limită G50 anterioară, parametri lipsă la G76, G53 fără G00 explicit și lipsa M30/antetului O.

Aceste verificări sunt **statice și incomplete**. Nu validează limitele fizice ale axelor, configurația turelei, geometria sculei/portsculei, prinderea, semifabricatul, sincronizarea axelor, semantica tuturor codurilor M sau coliziunile. Validatorul nu blochează exportul și nu certifică programul ca sigur. Este un filtru inițial, nu un simulator CNC.

Teste adăugate: sintaxă simplă acceptată, conflicte de mișcare, G96 fără G50, parametri G76 lipsă, F negativ, M03/M04 simultan și lipsă M30. Flutter SDK nu este disponibil în mediul de lucru, deci testele nu au fost executate aici.
