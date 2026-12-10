# DartAi CAD/CAM v10.9.0 — Android / GitHub / AppsGeyser

## Noutăți
- Frezare: strategie de buzunar dreptunghiular 2.5D cu treceri pe adâncime și step-over configurabil.
- EDM cu fir: preview geometric cu două contururi pereche XY și UV, pentru geometrie de bază cu conicitate.
- Workspace CAM: selector între buzunar dreptunghiular și planare raster; simularea height-field existentă este reutilizată pentru frezare.
- Teste de regresie pentru limitele buzunarului, numărul de straturi, perechile XY/UV și închiderea conturului.

## Limite
Traseele sunt preview-uri geometrice, nu programe NC. Buzunarul este limitat la o frontieră dreptunghiulară și nu calculează offset pentru poligoane arbitrare, raze de colț sau intrare elicoidală. Preview-ul EDM nu aplică kerf/gap, wire-lag, tabele tehnologice, flushing sau cinematică. Simularea 2.5D nu certifică absența coliziunilor.

## Build
Încarcă întregul conținut al arhivei GitHub într-un repository și rulează workflow-ul Android din GitHub Actions. APK-ul este produs numai dacă toate verificările și build-ul Flutter trec.
