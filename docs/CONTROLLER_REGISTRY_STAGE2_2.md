# DartAi CAD/CAM 2.2.0 — Controller & Machine Intelligence (Stage 2)

## Livrat în această etapă

- Registru offline cu 49 de înregistrări de controlere/familii și variante comerciale.
- Familii incluse: FANUC (0i, 16i/18i/21i legacy, 30i/31i/32i-B Plus, 500i-A), Siemens (810D, 828D, 840D sl, ONE), MAZATROL (Matrix, SmoothG, SmoothEz, SmoothAi), Okuma OSP-P300/OSP-P500, Mitsubishi (M800V/M80V/M700V/M70V/E80/E70), HEIDENHAIN (TNC 620/640/TNC7), Haas NGC/CHC și Syntec 6/21/22 ca intrări candidate.
- Metadate pentru moduri de programare, domeniu tehnologic, dependență de producătorul mașinii și starea dovezilor.
- Cerințe obligatorii pentru postprocesare: model controler, versiune software, producător/model/serie utilaj, cinematică/axe, M-code-uri și program de test aprobat.
- Extensii SQLite: `controller_dialect_profiles`, `controller_generation_aliases`, `controller_post_requirements`.
- Interfață offline în ecranul Utilaje, căutare după producător/familie/model și detalii de proveniență.
- Teste automate pentru unicitatea ID-urilor, metadate de proveniență și fail-closed policy.

## Politică de identificare și validare

Un nume de familie nu identifică suficient un controler instalat. Sufixele, software-ul CNC, opțiunile, ladder/PLC-ul OEM, cinematica, codurile M și configurația fizică pot schimba dialectul executabil. Intrările `pending` sunt doar candidate de catalog. Intrările `accepted` atestă doar existența familiei ori caracteristicile descrise de sursa indicată; nu atestă potrivirea pe un utilaj.

**Rezultat audit:** 49 de înregistrări de controler; 16 surse în baza combinată (12 surse noi de etapă și surse istorice); 29 de înregistrări de familie cu dovezi acceptate; 20 în așteptare; 0 perechi controler–mașină verificate fizic; 0 postprocesoare validate pe utilaj în această etapă.

## Surse OEM principale

- FANUC: https://www.fanucamerica.com/products/series/0i-f-plus ; https://www.fanuc.eu/ro-ro/sisteme-cnc-totul-sub-control
- Siemens: https://www.siemens.com/ro-ro/products/sinumerik/one/ ; manual 828D/840D sl: https://cache.industry.siemens.com/dl/files/367/109748367/att_922976/v1/840Dsl_828D_universal_op_man_0517_en-US.pdf
- Mazak: https://www.mazakeu.ro/tehnologie/tehnologia-smooth
- Okuma: https://www.okuma.com/cnc-controls ; https://www.okuma.com/cnc-osp-p300
- Mitsubishi Electric: https://www.mitsubishielectric-cnc.com/manuals/
- HEIDENHAIN: https://www.heidenhain.com/products/cnc-controls-and-digital-readouts/cnc-controls/tnc7 ; https://www.heidenhain.com/products/cnc-controls-and-digital-readouts/cnc-controls/tnc-640
- Haas: https://www.haascnc.com/content/dam/haascnc/assets/seriesflyers/20.01_control_4_pager.pdf

Syntec și generațiile istorice marcate `pending` nu au fost promovate la dovezi OEM acceptate. Datele se completează numai după verificarea documentației primare.

## Limitări

- Nu s-a implementat un postprocesor nou în această etapă.
- Nu există simulare cinematică universală și nu s-a demonstrat compatibilitatea NC pentru aceste familii.
- Catalogul nu autorizează generarea NC. Posturile existente rămân limitate și necertificate industrial.
- APK/EXE nu au fost construite în acest mediu; Flutter/Dart SDK nu este disponibil pentru rularea `flutter test` sau build.
