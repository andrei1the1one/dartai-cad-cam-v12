#!/usr/bin/env python3
"""Rebuild the omitted binary SQLite reference asset from its authoritative JSON read model."""
import json, sqlite3
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
src=ROOT/'assets/catalogs/global_cnc_catalog.json'
dst=ROOT/'assets/catalogs/global_cnc_database.sqlite'
data=json.loads(src.read_text(encoding='utf-8'))
collections={
 'manufacturers':('manufacturers',lambda x:str(x['id'])),
 'machine_families':('families',lambda x:str(x['id'])),
 'machine_models':('models',lambda x:str(x['id'])),
 'machine_variants':('variants',lambda x:str(x['id'])),
 'controllers':('controllers',lambda x:str(x['id'])),
 'machine_axes':('axes',lambda x:f"{x.get('variant_id','')}/{x.get('axis_name','')}"),
 'sources':('sources',lambda x:str(x['id'])),
 'source_evidence':('evidence',lambda x:str(x['id'])),
}
con=sqlite3.connect(dst)
try:
    con.execute('PRAGMA foreign_keys=ON')
    for table,(key,id_fn) in collections.items():
        con.execute(f'DROP TABLE IF EXISTS {table}')
        con.execute(f'CREATE TABLE {table} (id TEXT PRIMARY KEY NOT NULL, payload_json TEXT NOT NULL)')
        rows=[(id_fn(row),json.dumps(row,ensure_ascii=False,sort_keys=True,separators=(',',':'))) for row in data[key]]
        con.executemany(f'INSERT INTO {table}(id,payload_json) VALUES (?,?)',rows)
        con.execute(f'CREATE INDEX idx_{table}_id ON {table}(id)')
    con.commit()
    result=con.execute('PRAGMA integrity_check').fetchone()[0]
    if result!='ok': raise SystemExit(f'SQLite integrity failed: {result}')
finally:
    con.close()
print(f'Rebuilt {dst} from {src}; {sum(len(data[k]) for k,_ in collections.values())} records.')
