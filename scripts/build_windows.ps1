$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter SDK is required.' }
if (-not (Test-Path 'windows')) { flutter create --platforms=windows --project-name dartai_cad_cam --org com.dartai . }
flutter pub get
python scripts/rebuild_global_catalog_sqlite.py
python scripts/validate_catalogs.py
python scripts/validate_global_catalog.py
python scripts/validate_universal_catalog.py
flutter analyze
flutter test
flutter build windows --release
Write-Host "Windows build: $PWD\build\windows\x64\runner\Release\dartai_cad_cam.exe"
