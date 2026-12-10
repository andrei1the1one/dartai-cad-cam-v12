#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null 2>&1 || { echo "Flutter SDK nu este instalat."; exit 1; }
flutter create --platforms=android,windows --project-name dartai_cad_cam --org com.dartai .
flutter pub get
flutter analyze
flutter test
