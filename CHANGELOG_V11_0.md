# DartAi CAD/CAM v11.0 — Android

## Noutăți
- CAM: offset interior geometric cu raza frezei pentru poligoane simple convexe.
- CAM: contur 2D cu treceri multiple pe adâncime și calcul estimativ al lungimii de tăiere.
- Interfața CAM permite introducerea vârfurilor XY în formatul `X,Y; X,Y; ...`.
- Validarea respinge contururile concave, degenerative, autointersectate și offset-urile care se prăbușesc.
- Versiune aplicație `11.0.0+1100`.
- GitHub Actions generează APK Android release și îl publică drept Artifact.

## Limite explicite
- Funcția V11.0 acceptă numai poligoane convexe simple; offset-ul concav general nu este implementat.
- Intrarea este plunge vertical; fără rampă, helix sau lead-in/lead-out.
- Nu există compensare de colț reală, model de portsculă, dispozitive, cinematică ori detecție de coliziuni.
- Rezultatul CAM V11.0 este preview geometric, nu G-code validat pentru un utilaj/controller.
- APK-ul nu este precompilat aici; GitHub Actions îl compilează în repository-ul utilizatorului.
