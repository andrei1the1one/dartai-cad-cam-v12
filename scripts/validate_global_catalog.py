#!/usr/bin/env python3
import json, sqlite3, sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
json_path=root/'assets/catalogs/global_cnc_catalog.json'
db_path=root/'assets/catalogs/global_cnc_database.sqlite'
data=json.loads(json_path.read_text(encoding='utf-8'))
con=sqlite3.connect(db_path)
expected={'manufacturers':29,'families':37,'models':26,'variants':8,'controllers':49,'axes':16,'sources':16,'evidence':46}
for key,n in expected.items():
 actual=data['counts'].get(key)
 if actual != n or len(data[key]) != n: raise SystemExit(f'FAIL {key}: expected {n}, JSON count={actual}, rows={len(data[key])}')
for table,key in [('manufacturers','manufacturers'),('machine_families','families'),('machine_models','models'),('machine_variants','variants'),('controllers','controllers'),('machine_axes','axes'),('sources','sources'),('source_evidence','evidence')]:
 n=con.execute(f'SELECT COUNT(*) FROM {table}').fetchone()[0]
 if n != expected[key]: raise SystemExit(f'FAIL SQLite {table}: {n}')
ids={m['id'] for m in data['models']}
for v in data['variants']:
 if v['model_id'] not in ids: raise SystemExit(f"FAIL orphan variant {v['id']}")
 if not isinstance(v.get('axes'),list): raise SystemExit(f"FAIL axes missing {v['id']}")
# Guard against the catalog accidentally being treated as an NC-capable machine list.
if any(m.get('catalog_status')!='discovery_only' for m in data['models']): raise SystemExit('FAIL catalog status policy')
if con.execute('PRAGMA integrity_check').fetchone()[0] != 'ok': raise SystemExit('FAIL SQLite integrity')
print('GLOBAL CNC CATALOG VALID:', ', '.join(f'{k}={v}' for k,v in expected.items()))
