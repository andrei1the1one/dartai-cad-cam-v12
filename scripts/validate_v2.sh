#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cmake -S "$ROOT/native" -B "$ROOT/build/native" -DCMAKE_BUILD_TYPE=Release
cmake --build "$ROOT/build/native" --parallel
ctest --test-dir "$ROOT/build/native" --output-on-failure
python3 "$ROOT/scripts/validate_catalogs.py"
python3 "$ROOT/scripts/validate_global_catalog.py"
python3 - "$ROOT" <<'PY'
import json, pathlib, sys
root=pathlib.Path(sys.argv[1])
for p in (root/'docs/CAPABILITY_MATRIX_2_0.json',): json.loads(p.read_text(encoding='utf-8'))
print('OK: v2 capability matrix JSON')
PY
if command -v node >/dev/null 2>&1; then
  node --check "$ROOT/web_preview/preview.js"
  node --check "$ROOT/web_preview/catalog_preview.js"
fi
