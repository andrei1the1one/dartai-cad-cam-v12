#!/usr/bin/env python3
import sqlite3
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'database'/'dartai_global_cnc.sqlite'
c=sqlite3.connect(p)
c.execute('PRAGMA foreign_keys=ON')
assert c.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
assert not c.execute('PRAGMA foreign_key_check').fetchall()
counts={t:c.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in ['manufacturers','machine_families','machine_models','machine_variants','controllers']}
assert counts['manufacturers'] >= 20 and counts['machine_families'] >= 30
assert counts['machine_models'] >= 20
# Fail closed: no seeded row may claim physical-machine verification or NC readiness.
assert c.execute("SELECT COUNT(*) FROM machine_variants WHERE configuration_status='machine_verified'").fetchone()[0] == 0
assert c.execute("SELECT COUNT(*) FROM machine_post_compatibility WHERE compatibility_status='machine_verified'").fetchone()[0] == 0
print('DATABASE VALID')
for k,v in counts.items(): print(f'{k}: {v}')
print('NC readiness: none asserted by seed data')
