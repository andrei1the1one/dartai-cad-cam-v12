# DartAi CAD/CAM v0.6.0 – Industrial Foundation

Această versiune continuă baza v0.5.0 (nu o rescrie) și adaugă structura de extensie pentru arhitectura industrială.

## Inclus
- Flutter app existent, cu fluxurile de strunjire și postprocesoarele Haas DS-30Y / Victor Vturn A26Y păstrate.
- Registru pentru toate cele 15 tehnologii; numai strunjirea este marcată implementată în CAM la acest moment.
- Stocare SQLite local-first (proiecte, profile mașini, audit events).
- Gateway OpenAI JSON și Ollama local, separat de generatorul determinist.
- Nucleu C++ compilabil prin CMake: sanity check structural minimal pentru comentarii G-code.
- Crate Rust pentru validarea manifestelor de proiect.
- Bootstrap Flutter Android/Windows și CI pentru Flutter, C++ și Rust.

## Limite explicite
- Nu există încă kernel CAM industrial complet pentru 15 tehnologii.
- Registrul tehnologiilor nu înseamnă că postprocesoarele sau generatoarele lor sunt implementate.
- C++ sanity checker și validatorul Dart sunt verificări statice limitate, nu simulare cinematică, coliziune sau certificare.
- FreeCAD / OCCT nu sunt incluse în arhivă și nu sunt încă legate prin ABI. Se vor integra ca dependențe externe versionate, după stabilirea strategiei de licențiere și distribuție.
- Rust crate este separat și nu este încă apelat din Flutter.
- Sincronizarea cloud este doar pregătită arhitectural; nu se face upload automat.
- Android/Windows native runner folders sunt generate cu `scripts/bootstrap_platforms.ps1` deoarece necesită Flutter SDK instalat.
- Build-urile Flutter și Rust nu au putut fi executate în mediul de creare (SDK-urile lipsesc). C++ a fost compilat și testat separat.

## Setup Windows
1. Instalează Flutter stable, Visual Studio 2022 cu Desktop development with C++, Android Studio + Android SDK.
2. Deschide PowerShell în rădăcina proiectului.
3. Rulează `./scripts/bootstrap_platforms.ps1`.
4. Rulează `flutter doctor -v`, `flutter analyze`, `flutter test`.
5. Pentru motorul nativ: `./scripts/build_native.ps1` (necesită CMake și MSVC).
6. Pentru Rust: `cargo test --manifest-path rust/dartai_kernel/Cargo.toml`.

## Principii de siguranță
AI propune; codul CAM determinist calculează; postprocesorul emite dialectul; validatorul raportează; operatorul aprobă. Niciun rezultat nu trebuie tratat ca sigur pentru mașină doar pe baza verificărilor statice.
