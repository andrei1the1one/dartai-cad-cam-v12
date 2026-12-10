#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
command -v flutter >/dev/null 2>&1 || { echo 'Flutter SDK is required.' >&2; exit 127; }
if [ ! -d android ]; then
  flutter create --platforms=android --project-name dartai_cad_cam --org com.dartai .
fi
flutter pub get
python3 scripts/fix_android_plugin_sdk.py
python3 scripts/rebuild_global_catalog_sqlite.py
python3 scripts/validate_catalogs.py
python3 scripts/validate_global_catalog.py
python3 scripts/nc_v3_3/test_dedicated_turning_posts.py
python3 scripts/nc_v3_2/test_nc_program_generator_v3_2.py
python3 scripts/nc_v3_1/test_nc_program_generator_v3_1.py
python3 scripts/test_ai_copilot_v2_9.py
python3 scripts/test_machine_profile_v2_8.py
python3 scripts/ai_v3/test_dartai_ai_v3.py
dart format lib test
flutter analyze
flutter test
flutter build apk --release
printf '\nAPK: %s/build/app/outputs/flutter-apk/app-release.apk\n' "$ROOT"
