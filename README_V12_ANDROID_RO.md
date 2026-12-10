# DartAi CAD/CAM v12.0 — Android + WebView (Unificat)

## 1. Compilare APK nativ Flutter (`DartAi CAD/CAM v12.0 — Android APK`)
1. Încarcă integral conținutul arhivei în rădăcina repository-ului GitHub (păstrând `.github/workflows`).
2. Deschide fila **Actions** și rulează `DartAi CAD/CAM v12.0 — Android APK` (sau fă push pe `main`).
3. Workflow-ul reconstruiește cataloagele SQLite, rulează suitele Python și C++, verifică `dart format` / `flutter analyze` / `flutter test` și produce artifact-ul `DartAi-CAD-CAM-v12.0-Android-APK` (`app-release.apk`).

## 2. Compilare APK WebView Capacitor (`Build DartAi WebView APK (Capacitor)`)
- Rulează manual din **Actions → Run workflow** (sau automat la modificări în `www/`, `appsgeyser/`, `package.json`) pentru a obține `DartAi-WebView-debug-apk` cu interfața HTML unificată (`www/index.html` / `appsgeyser/DartAi_CAD_CAM_AppsGeyser.html`).

## Activarea AI în aplicația nativă Flutter
Deschide **AI Copilot → Setări AI** și selectează unul dintre motoare:
- **GGUF integrat pe dispozitiv**: indică o cale către un model GGUF compatibil (nu este inclus în APK).
- **Ollama**: introdu adresa IP LAN a PC-ului cu server Ollama (nu `localhost` pe Android).
- **OpenAI / Anthropic**: introdu cheia API (păstrată în `flutter_secure_storage`).

## Limite importante
Copilotul și modulul WebView nu controlează utilajul și nu certifică programe NC. Nu folosi cod generat de AI sau preview `.txt` direct în producție fără postprocesare calificată, simulare și verificare de către operator.
