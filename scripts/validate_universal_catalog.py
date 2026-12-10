#!/usr/bin/env python3
import json, pathlib, sys
p=pathlib.Path(__file__).resolve().parents[1]
data=json.loads((p/'config/postprocessor_catalog.json').read_text())
ids=[x['id'] for x in data['entries']]
assert len(ids)==len(set(ids)), 'duplicate postprocessor id'
assert {'haas_ds30y','victor_vturn_a26y_fanuc'} <= set(ids)
allowed={'integrated','external_engine','adapter_required','machine_specific'}
for x in data['entries']:
    assert x['status'] in allowed, x['id']
    assert x['technologies'] and x['controller_families'], x['id']
print(f"OK: {len(ids)} profiles; {sum(x['status']=='integrated' for x in data['entries'])} integrated emitters; no duplicates")
