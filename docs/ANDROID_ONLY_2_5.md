# DartAi CAD/CAM 2.5.0 — Android-only release

## Scope

- Target platform: Android only. CI creates Android platform scaffolding and builds a release APK; no Windows, macOS, Linux, iOS or web build jobs are included.
- App version: `2.5.0+25`.
- CAM previews are now bound to the existing Manufacturing Job IR operation IDs and exact tool IDs. A diameter mismatch or missing/duplicate operation preview blocks continuation to postprocessing.
- Added a discrete 2.5D height-field stock-removal simulator for milling previews. It reports changed cells, samples outside the stock envelope and samples below the configured stock bottom.
- Added an Android CAM workspace accessible from the app-bar route button.
- Removed the desktop-only `sqflite_common_ffi` dependency and desktop database initialization paths.

## Simulation limits

The simulator is a bounded, discrete height-field approximation, not a solid B-rep or machine-kinematic simulation. It does not model holder geometry, fixtures, chuck jaws, axes, rotary motion, machine travel, tool deflection or controller behavior. It must not be used as proof of collision-free machining.

No new NC postprocessor is added. Existing Haas DS-30Y and Victor Vturn A26Y/FANUC 0i-TF emitters retain their earlier limited scope and qualification state. CAM preview moves are not executable NC. The v2.3 postprocessor qualification gate remains mandatory.

## Android build

```bash
flutter create --platforms=android --project-name dartai_cad_cam --org com.dartai .
flutter pub get
python scripts/validate_catalogs.py
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

Run `bash scripts/build_android.sh` to perform the full Android build. The current packaging environment does not have Flutter/Dart installed; APK generation and Flutter tests are therefore not claimed as executed here. CI is configured to run all of the above and upload the release APK.
