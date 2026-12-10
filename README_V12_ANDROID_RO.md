# DartAi CAD/CAM v12.0 — Android + AI

## Compilare APK în GitHub
1. Creează un repository GitHub și încarcă integral conținutul arhivei în rădăcina repository-ului.
2. Păstrează folderul ascuns `.github/workflows`.
3. Deschide fila **Actions** și rulează workflow-ul `DartAi CAD/CAM v12.0 — Android APK` (sau fă push pe `main`).
4. Așteaptă finalizarea jobului `android-check-build`.
5. Descarcă artifact-ul `DartAi-CAD-CAM-v12.0-Android-APK`; în interior se află `app-release.apk`.

## Activarea AI
Deschide **AI Copilot → Setări AI** și selectează unul dintre motoare:
- **GGUF integrat pe dispozitiv**: indică o cale către un model GGUF compatibil. Modelul nu este inclus în APK.
- **Ollama**: introdu URL-ul unui server Ollama accesibil din rețeaua telefonului și numele modelului. Pentru PC folosește adresa IP LAN a PC-ului, nu `localhost`.
- **OpenAI / Anthropic**: introdu cheia API; cheia este păstrată prin Android secure storage. Cererile sunt trimise furnizorului ales.

## Ce poate face copilotul
- răspunde la întrebări tehnice CNC/CAM;
- oferă explicații și liste de verificare;
- primește contextul profilului Haas DS-30Y sau Victor Vturn A26Y;
- păstrează conversația în sesiunea curentă.

## Limite importante
Copilotul nu controlează utilajul și nu certifică programe NC. Nu înlocuiește postprocesarea, validarea, simularea cinematică sau verificarea operatorului. Nu folosi cod generat de AI direct în producție.
