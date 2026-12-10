# DartAi CAD/CAM v11.0 — Android release

See `CHANGELOG_4_1_0.md` and `AUDIT_REPORT_4_1_0.md`.

# DartAi CAD/CAM 3.3.0 — Android-only

**Flutter · Android · Romanian + English · local-first**

v3.3.0 continues the existing v3.2 project. It preserves the Android app, v3.2 multi-function NC preview engine, offline AI/evidence workflow, catalogs, native C++ core and previous tests.

## v3.3 incremental scope
- Adds separate Haas DS-30Y / Haas NGC and Victor Vturn A26Y / FANUC 0i-TF turning-post adapter contracts.
- Adds strict machine-profile identity checks and fail-closed axis validation.
- Emits only a restricted X/Z `G00`/`G01` preview when an explicit test profile supplies limits.
- Keeps production NC export disabled. The delivered machine profiles disable all axes until exact machine travel/signs and options are verified.
- C-axis indexing, driven tools, sub-spindle transfer, threading cycles and machine-specific M-codes remain blocked or unimplemented.

See `docs/POSTPROCESSOR_V3_3.md` and `AUDIT_REPORT_3_3_0.md`.

## Android build
```bash
flutter create --platforms=android --project-name dartai_cad_cam --org com.dartai .
flutter pub get
python3 scripts/rebuild_global_catalog_sqlite.py
python3 scripts/validate_catalogs.py
python3 scripts/validate_global_catalog.py
python3 scripts/nc_v3_3/test_dedicated_turning_posts.py
python3 scripts/nc_v3_2/test_nc_program_generator_v3_2.py
python3 scripts/nc_v3_1/test_nc_program_generator_v3_1.py
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

Or run `bash scripts/build_android.sh`.

## Native core validation
```bash
cmake -S native -B build/native -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
```

## Important safety boundary
DartAi v3.3 is not a certified industrial CAD/CAM system. Catalog presence is not proof of machine support. No NC output from the new dedicated adapters is authorized for machine execution. Exact OEM documentation, exact machine options, verified axis data, qualified postprocessors, independent machine-aware simulation and controlled operator-approved dry-run are mandatory before any production release.
