#!/usr/bin/env python3
"""Validate DartAi starter catalogs without pretending they are exhaustive."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'assets' / 'catalogs'

def load(name):
    with (BASE / name).open(encoding='utf-8') as f:
        return json.load(f)

def unique(rows, label):
    ids = [row.get('id') for row in rows]
    assert all(isinstance(x, str) and x for x in ids), f'{label}: missing id'
    assert len(ids) == len(set(ids)), f'{label}: duplicate id'

materials = load('materials.json')
tools = load('tools.json')
machines = load('machines.json')
translations = load('translations.json')
sources = load('catalog_sources.json')
assert materials['schema_version'] == tools['schema_version'] == machines['schema_version'] == 1
unique(materials['materials'], 'materials')
unique(tools['tools'], 'tools')
unique(machines['machines'], 'machines')
assert len(materials['materials']) >= 40
assert len(tools['tools']) >= 30
assert len(machines['machines']) >= 20
for m in materials['materials']:
    for key in ('name', 'group', 'standards', 'cutting_data_status', 'requires_grade_confirmation'):
        assert key in m, f"material {m['id']} missing {key}"
    assert m['cutting_data_status'] == 'not_provided'
    assert m.get('source_url') is None or m.get('source_type') == 'user_supplied'
for t in tools['tools']:
    for key in ('name', 'category', 'process', 'manufacturer', 'cutting_data_status'):
        assert key in t, f"tool {t['id']} missing {key}"
    assert t['cutting_data_status'] == 'not_provided'
for m in machines['machines']:
    assert m.get('support_status') in ('integrated_limited', 'machine_specific', 'adapter_required')
    assert m.get('needs_exact_options') is True
assert set(translations) == {'ro', 'en'}
assert translations['ro'].keys() == translations['en'].keys()
assert sources['cutting_tool_manufacturers']
print(f"OK: {len(materials['materials'])} materials, {len(tools['tools'])} tool families, {len(machines['machines'])} machine profiles, bilingual keys={len(translations['ro'])}.")
