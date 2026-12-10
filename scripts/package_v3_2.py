from pathlib import Path
import zipfile
root=Path(__file__).resolve().parents[1]
out_zip=Path('/mnt/data/DartAi_CAD_CAM_v3.2.0_ANDROID_UNIVERSAL_CNC.zip')
out_txt=Path('/mnt/data/DartAi_CAD_CAM_v3.2.0_ANDROID_SOURCE.txt')
exclude_parts={'.git','__pycache__','.dart_tool','build'}
files=[]
for p in root.rglob('*'):
    if not p.is_file(): continue
    rel=p.relative_to(root)
    if any(part in exclude_parts for part in rel.parts): continue
    if p.suffix.lower() in {'.pyc','.so','.a','.o','.class','.jar','.apk','.aab'}: continue
    files.append(p)
files.sort()
with zipfile.ZipFile(out_zip,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=8) as z:
    for p in files:
        z.write(p,Path('DartAi_CAD_CAM_v3.2.0')/p.relative_to(root))
with out_txt.open('w',encoding='utf-8') as f:
    f.write('DARTAI CAD/CAM v3.2.0 — SOURCE BUNDLE\n')
    f.write('Text-source export. Binary assets are included in ZIP where applicable.\n')
    f.write(f'Files included: {len(files)}\n\n')
    for p in files:
        try: text=p.read_text(encoding='utf-8')
        except (UnicodeDecodeError, OSError): continue
        f.write('\n'+'='*88+'\nFILE: '+str(p.relative_to(root))+'\n'+'='*88+'\n')
        f.write(text)
        if not text.endswith('\n'): f.write('\n')
print(f'ZIP={out_zip} bytes={out_zip.stat().st_size} files={len(files)}')
print(f'TXT={out_txt} bytes={out_txt.stat().st_size}')
