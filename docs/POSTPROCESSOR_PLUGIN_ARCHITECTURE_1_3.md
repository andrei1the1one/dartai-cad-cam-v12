# Universal Postprocessor Plugin Architecture 1.3

## Contract
Fiecare adaptor implementează contractul `MachinePostprocessor` și declară explicit: tehnologii, axe, operații, unități, dialect/version, cerințe de mașină, capabilități și limitări.

## Pipeline
`Drawing/CAD -> reviewed geometry -> Manufacturing Job IR -> technology planner -> neutral toolpath/process plan -> machine kinematics -> controller post -> dialect validator -> simulator -> operator release`.

## Fără fallback periculos
- Nu selecta automat Fanuc doar pentru că un controler este „Fanuc-like”.
- Nu folosi un post de strung pentru freză, laser sau imprimantă 3D.
- Nu presupune că două generații ale aceluiași controler au aceleași cicluri/M-code.
- Nu transforma automat un G-code generic în Ruida/Trocen/TopWisdom sau EZCAD.
- Nu confunda slicer-ul cu postprocesorul CAM subtractiv.

## Import de postprocesor extern
Un post extern poate fi importat numai cu: manifest, hash, sursă, licență, versiune engine, capabilități declarate, fixtures de test și avertismente. Codul executabil extern rulează izolat; nu se execută automat scripturi arbitrare din arhive.

## Licențe
Catalogul de compatibilitate nu acordă dreptul de redistribuire. Fiecare post, motor, dependență și fișier de mașină trebuie să aibă proveniență și licență verificate. GPL/LGPL/Apache/MIT și licențele comerciale au obligații diferite.

## Teste
Un post este `integrated` numai când există emitter compilabil și teste automate. Devine `machine_verified` doar după validarea documentată pe modelul/controlerul/configurația exactă. Această versiune nu introduce un status `machine_verified`.
