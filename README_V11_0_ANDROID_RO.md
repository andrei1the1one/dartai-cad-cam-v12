# DartAi CAD/CAM v11.0 — Android APK prin GitHub Actions

## Compilare în aplicația GitHub
1. Descarcă și dezarhivează arhiva `DartAi_CAD_CAM_v11.0_Android_GitHub.zip`.
2. În GitHub creează un repository nou și încarcă **conținutul** arhivei în rădăcina repository-ului (nu un folder suplimentar în interior).
3. Deschide fila **Actions** și activează workflows dacă GitHub solicită acest lucru.
4. Rulează workflow-ul `DartAi CAD/CAM v11.0 — Android APK` cu **Run workflow**, sau fă push pe `main`/`master`.
5. Așteaptă terminarea jobului `android-check-build` cu status verde.
6. Deschide rularea finalizată și descarcă Artifact-ul `DartAi-CAD-CAM-v11.0-Android-APK`.
7. Dezarhivează artifact-ul; fișierul `app-release.apk` este pachetul instalabil.

## Cerințe
- Repository GitHub cu Actions permise.
- Workflow-ul generează automat structura Android cu Flutter stable.
- APK-ul este universal (nu split pe ABI).

## Verificare și siguranță
Workflow-ul execută validările Python, `dart format`, `flutter analyze`, `flutter test` și apoi `flutter build apk --release`. Dacă o etapă eșuează, APK-ul nu este publicat ca artifact. Nu instala și nu utiliza programe NC pe utilaje reale fără verificare pe simulatorul controllerului, postprocesor calificat și procedura de dry-run.
