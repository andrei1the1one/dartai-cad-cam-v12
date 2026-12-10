# DartAi CAD/CAM v0.7.0 – Offline AI & Integration Foundation

Această versiune extinde v0.6.0 fără să pretindă că toate tehnologiile sau postprocesoarele sunt deja implementate.

## Noutăți
- `OfflineAiRuntime`: cereri JSON strict locale către Ollama text/vision și endpoint-uri locale compatibile OpenAI.
- `PostprocessorRegistry`: catalog de dialecte uzuale cu status explicit (`integrated`, `externalEngine`, `adapterRequired`, `machineSpecific`).
- `config/postprocessor_catalog.json`: catalog de posturi și familii de control.
- Documentație pentru AI offline, pipeline autonom, interoperabilitate AutoCAD/Fusion, licențe open-source și politică postprocesoare.

## Configurare AI offline
1. Instalează Ollama sau un server local compatibil pe Windows.
2. Descarcă un model text/vision potrivit memoriei sistemului.
3. Configurează URL-ul local, de exemplu `http://127.0.0.1:11434`, și numele modelului.
4. Pentru Android, `127.0.0.1` indică telefonul. Pentru un model rulat pe PC, folosește IP-ul PC-ului în LAN și configurează firewall-ul.
5. Metodele din `OfflineAiRuntime` nu fac fallback către cloud și nu trimit chei API.

Cod exemplu:

```dart
final localAi = OfflineAiRuntime();
final result = await localAi.ollamaVisionJson(
  endpoint: Uri.parse('http://127.0.0.1:11434'),
  model: 'qwen2.5vl:7b',
  prompt: 'Extrage cotele vizibile. Nu deduce cotele lipsă.',
  imageBytes: await File(imagePath).readAsBytes(),
);
```

## Postprocesoare
Catalogul nu reprezintă o colecție de postprocesoare validate. Doar Haas DS-30Y și Victor Vturn A26Y sunt păstrate ca implementări existente în cod. Posturile externe FreeCAD trebuie instalate și testate în mediul lor; posturile `adapter-required` sunt planificate, nu funcționale.

Vezi:
- `docs/OFFLINE_AI_AND_AUTONOMOUS_PIPELINE.md`
- `docs/OPEN_SOURCE_INTEGRATION_MATRIX.md`
- `docs/POSTPROCESSOR_POLICY.md`

## Build și teste
Necesită Flutter SDK și dependențele din `pubspec.yaml`:

```powershell
flutter pub get
flutter analyze
flutter test
```

Pentru Windows:

```powershell
flutter build windows --release
```

Pentru Android:

```powershell
flutter build apk --release
```

În mediul de creare a acestei arhive Flutter SDK nu a fost disponibil; build-urile Android/Windows nu sunt declarate ca executate.

## Limitări și siguranță
- Nu este inclus niciun model AI în arhivă; modelele se descarcă separat, în funcție de hardware și licența modelului.
- OCR offline integrat la nivel de aplicație și runtime nativ Android sunt etape viitoare.
- FreeCAD/OCCT nu sunt încă legate binar în Flutter.
- 15 tehnologii sunt în registru, dar nu toate au CAM kernels implementate.
- „4D” înseamnă prelucrare coordonată pe patru axe și cere cinematică reală.
- Un postprocesor trebuie validat pe modelul mașinii, control, opțiuni și configurație concrete.
- Simularea nu înlocuiește simularea de control și aprobarea operatorului.
