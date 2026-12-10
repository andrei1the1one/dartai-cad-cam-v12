# DartAi CAD/CAM 2.5.0 — Android-only

**Flutter · Android only · Romanian + English · local-first**

DartAi is an extensible manufacturing workflow app. This release targets Android only; no desktop, iOS or web build is maintained in this branch.

## Stage 2.5

- CAM preview binding to Manufacturing Job IR operation IDs and exact tool IDs.
- Tool-diameter consistency checks and blocking of missing, duplicate or mismatched operation previews.
- Discrete 2.5D height-field stock-removal simulation for milling previews.
- Android CAM workspace entry point.
- Android-only CI pipeline and APK release artifact.
- Rebuilt the global CNC SQLite catalog from the bundled JSON because the SQLite file in the v2.4 source export was empty (0 bytes).

## Android build

```bash
flutter create --platforms=android --project-name dartai_cad_cam --org com.dartai .
flutter pub get
python scripts/validate_catalogs.py
python scripts/validate_global_catalog.py
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

Or run `bash scripts/build_android.sh` for the complete automated flow.

## CAM and safety boundaries

The stock-removal model is a discrete 2.5D height-field approximation. It is not a solid B-rep, full machine simulation or collision detector. It excludes holders, fixtures, chuck jaws, rotary kinematics, travel limits and controller behavior. No new NC postprocessor is included. The inherited Haas DS-30Y and Victor Vturn A26Y/FANUC 0i-TF emitters remain limited and unverified on physical machines. CAM previews are not executable NC. Production use requires exact machine setup, qualified postprocessor, independent simulation and controlled operator-approved dry-run.

See `docs/ANDROID_ONLY_2_5.md`, `docs/CAM_ENGINE_2_5.md` and `docs/BUILD_STATUS_2_5_0.md`.
