$ErrorActionPreference = "Stop"
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw "Flutter SDK nu este instalat sau nu este în PATH."
}
flutter create --platforms=android,windows --project-name dartai_cad_cam --org com.dartai .
if ($LASTEXITCODE -ne 0) { throw "flutter create a eșuat." }
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get a eșuat." }
flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze a eșuat." }
flutter test
if ($LASTEXITCODE -ne 0) { throw "flutter test a eșuat." }
