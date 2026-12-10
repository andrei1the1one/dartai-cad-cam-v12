import json
import re
from pathlib import Path
from urllib.parse import unquote, urlparse


def patch_gradle(path: Path) -> bool:
    if not path.is_file():
        return False
    text = path.read_text(encoding='utf-8')
    out = []
    changed = False
    for line in text.splitlines(keepends=True):
        new_line = line
        if 'compileSdk' in line:
            new_line = re.sub(r'\b(compileSdk(?:Version)?\s*(?:=|\s)\s*)(2\d|3[0-5])\b', r'\g<1>36', new_line)
            new_line = re.sub(r'\b(compileSdk(?:Version)?\s*\(\s*)(2\d|3[0-5])(\s*\))', r'\g<1>36\g<3>', new_line)
            new_line = re.sub(r'(:\s*)(2\d|3[0-5])\b', r'\g<1>36', new_line)
        if new_line != line:
            changed = True
        out.append(new_line)
    if changed:
        path.write_text(''.join(out), encoding='utf-8')
    return changed


cfg = Path('.dart_tool/package_config.json')
if cfg.is_file():
    data = json.loads(cfg.read_text(encoding='utf-8'))
    for pkg in data.get('packages', []):
        uri = pkg.get('rootUri', '')
        if not uri.startswith('file://'):
            continue
        pkg_dir = Path(unquote(urlparse(uri).path))
        for fn in ('android/build.gradle', 'android/build.gradle.kts'):
            target = pkg_dir / fn
            if patch_gradle(target):
                print(f"Patched compileSdk -> 36 in {pkg.get('name')}: {target}")

for fn in ('android/app/build.gradle', 'android/app/build.gradle.kts'):
    target = Path(fn)
    if patch_gradle(target):
        print(f"Patched compileSdk -> 36 in {target}")
