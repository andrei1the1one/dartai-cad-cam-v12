#!/usr/bin/env python3
import csv, sqlite3, uuid
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
DB=ROOT/'database'/'dartai_global_cnc.sqlite'
con=sqlite3.connect(DB)
con.executescript((ROOT/'database'/'schema_v3.sql').read_text())
def rows(name):
    with (ROOT/'catalogs'/name).open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
for r in rows('manufacturers_seed.csv'):
    con.execute('INSERT OR IGNORE INTO manufacturers(id,name,country_code,website_url,verification_status) VALUES(?,?,?,?,?)',(r['id'],r['name'],r['country_code'],r['website_url'],r['verification_status']))
for r in rows('machine_families_seed.csv'):
    con.execute('INSERT OR IGNORE INTO machine_families(id,manufacturer_id,family_name,primary_technology,machine_class,official_family_url,verification_status,notes) VALUES(?,?,?,?,?,?,?,?)',(r['id'],r['manufacturer_id'],r['family_name'],r['primary_technology'],r['machine_class'],r['official_family_url'],r['verification_status'],r['notes']))
# Exact model names are deliberately limited to recognizable catalog examples; option packages remain unknown.
models=[
('haas_st20y','ST-20Y','current-family-example','https://www.haascnc.com/machines/lathes/st/models/st-20y.html'),
('haas_ds30y','DS-30Y','legacy-project-profile','https://www.haascnc.com/'),
('haas_vf2','VF-2','family-example','https://www.haascnc.com/'),
('haas_umc750','UMC-750','family-example','https://www.haascnc.com/'),
('mazak_qt200','QUICK TURN 200','family-example','https://www.mazak.com/'),
('mazak_integrex_i','INTEGREX i-series','family-example','https://www.mazak.com/'),
('dmg_nlx2500','NLX 2500','family-example','https://www.dmgmori.com/'),
('dmg_dmu50','DMU 50','family-example','https://www.dmgmori.com/'),
('okuma_genos_l250','GENOS L250','family-example','https://www.okuma.com/'),
('okuma_genos_m560','GENOS M560','family-example','https://www.okuma.com/'),
('dn_puma2600','PUMA 2600','family-example','https://www.dn-solutions.com/'),
('dn_dnm4500','DNM 4500','family-example','https://www.dn-solutions.com/'),
('victor_a26y','Vturn A26Y','legacy-project-profile','https://www.victor-taiwan.com/'),
('victor_vcenter','Vcenter series','family-example','https://www.victor-taiwan.com/'),
('makino_a51nx','a51nx','family-example','https://www.makino.com/'),
('hermle_c32','C 32','family-example','https://www.hermle.com/'),
('citizen_l20','L20','family-example','https://www.citizenmachinery.co.jp/'),
('citizen_b12','B12','family-example','https://www.citizenmachinery.co.jp/'),
('star_sr20','SR-20','family-example','https://www.star-m.jp/'),
('tornos_deco10','DECO 10','family-example','https://www.tornos.com/'),
('index_g200','G200','family-example','https://www.index-group.com/'),
('hardinge_t42','T42','family-example','https://www.hardinge.com/'),
('hurco_vm10i','VM10i','family-example','https://www.hurco.com/'),
('hyundai_wia_l230','L230','family-example','https://www.hyundai-wia.com/'),
('matsuura_mx330','MX-330','family-example','https://www.matsuura.co.jp/')]
family_map={r['id']:r['manufacturer_id'] for r in rows('machine_families_seed.csv')}
model_to_family={
'haas_st20y':'haas_st','haas_ds30y':'haas_ds','haas_vf2':'haas_vf','haas_umc750':'haas_umc',
'mazak_qt200':'mazak_qt','mazak_integrex_i':'mazak_integrex','dmg_nlx2500':'dmg_nlx','dmg_dmu50':'dmg_dmu',
'okuma_genos_l250':'okuma_genos_l','okuma_genos_m560':'okuma_genos_m','dn_puma2600':'dn_puma','dn_dnm4500':'dn_dnm',
'victor_a26y':'victor_vturn','victor_vcenter':'victor_vcenter','makino_a51nx':'makino_a','hermle_c32':'hermle_c',
'citizen_l20':'citizen_cincom','citizen_b12':'citizen_cincom','star_sr20':'star_sb','tornos_deco10':'tornos_deco',
'index_g200':'index_g','hardinge_t42':'hardinge_gt','hurco_vm10i':'hurco_vm','hyundai_wia_l230':'hyundai_l','matsuura_mx330':'matsuura_mx'}
for mid,mname,gen,url in models:
    fid=model_to_family[mid]
    con.execute('INSERT OR IGNORE INTO machine_models(id,family_id,model_name,generation_label,official_model_url,verification_status) VALUES(?,?,?,?,?,?)',(mid,fid,mname,gen,url,'needs_primary_source_review'))
# Controller families as discovery candidates, not compatibility claims.
controllers=[('fanuc_0i','FANUC','0i','turning'),('fanuc_30i','FANUC','30i/31i','multi'),('siemens_828d','Siemens','SINUMERIK 828D','multi'),('siemens_840d','Siemens','SINUMERIK 840D sl','multi'),('haas_ngc','Haas','NGC','multi'),('mazatrol_smooth','Mazak','MAZATROL Smooth','multi'),('okuma_osp','Okuma','OSP-P','multi'),('hurco_winmax','Hurco','WinMax','multi')]
for cid,brand,fam,scope in controllers:
    con.execute('INSERT OR IGNORE INTO controllers(id,controller_family,controller_model,technology_scope,verification_status) VALUES(?,?,?,?,?)',(cid,brand,fam,scope,'needs_primary_source_review'))
# Existing project profiles are carried forward as discovery records only; no controller-machine pairing is asserted here.
for vid,mid,name in [('variant_haas_ds30y_unknown','haas_ds30y','configuration unknown'),('variant_victor_a26y_unknown','victor_a26y','configuration unknown'),('variant_haas_st20y_unknown','haas_st20y','configuration unknown')]:
    con.execute('INSERT OR IGNORE INTO machine_variants(id,model_id,variant_name,configuration_status,notes) VALUES(?,?,? ,?,?)',(vid,mid,name,'unknown','Carried-forward project profile. Confirm serial number, options, exact controller generation, axis travel, spindle/turret and OEM documentation before use.'))
con.commit()
print('manufacturers',con.execute('select count(*) from manufacturers').fetchone()[0])
print('families',con.execute('select count(*) from machine_families').fetchone()[0])
print('models',con.execute('select count(*) from machine_models').fetchone()[0])
print('variants',con.execute('select count(*) from machine_variants').fetchone()[0])
print('controllers',con.execute('select count(*) from controllers').fetchone()[0])
con.close()
