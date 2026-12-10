import json, unittest
from pathlib import Path
from dedicated_turning_posts import HaasDs30yV33Post, VictorVturnA26yV33Post, PostError
ROOT=Path(__file__).resolve().parents[2]; CFG=ROOT/'config'/'nc_v3_3'
def load(name): return json.loads((CFG/name).read_text(encoding='utf-8'))
def test_profile(p):
    p=json.loads(json.dumps(p))
    for a,(lo,hi) in {'X':(-250,250),'Z':(-500,500)}.items(): p['axes'][a].update(enabled=True,min=lo,max=hi)
    return p
class DedicatedPostTests(unittest.TestCase):
    def test_haas_preview_only(self):
        r=HaasDs30yV33Post(test_profile(load('haas_ds30y_preview.json'))).generate_preview({'program_number':'3301','tool':2,'tool_offset':2,'spindle_rpm':800,'moves':[{'type':'rapid','axes':{'X':40,'Z':2}},{'type':'linear','axes':{'X':30,'Z':-20},'feed':0.2}]})
        self.assertIn('G00 X40 Z2',r['program']); self.assertIn('G01 X30 Z-20 F0.2',r['program']); self.assertFalse(r['production_export_allowed'])
    def test_victor_preview_only(self):
        r=VictorVturnA26yV33Post(test_profile(load('victor_vturn_a26y_preview.json'))).generate_preview({'program_number':'3302','spindle_rpm':900,'moves':[{'type':'rapid','axes':{'X':50,'Z':3}}]})
        self.assertIn('O3302',r['program']); self.assertEqual(r['status'],'simulation_preview_only')
    def test_unverified_default_axes_blocked(self):
        with self.assertRaisesRegex(PostError,'dezactivată/necalificată'):
            HaasDs30yV33Post(load('haas_ds30y_preview.json')).generate_preview({'program_number':'1','spindle_rpm':500,'moves':[{'type':'rapid','axes':{'X':10}}]})
    def test_y_blocked_until_limits_verified(self):
        with self.assertRaisesRegex(PostError,'dezactivată/necalificată'):
            VictorVturnA26yV33Post(test_profile(load('victor_vturn_a26y_preview.json'))).generate_preview({'program_number':'1','spindle_rpm':500,'moves':[{'type':'rapid','axes':{'Y':10}}]})
    def test_c_requires_dedicated_index_mapping(self):
        with self.assertRaisesRegex(PostError,'operație de indexare'):
            HaasDs30yV33Post(test_profile(load('haas_ds30y_preview.json'))).generate_preview({'program_number':'1','spindle_rpm':500,'moves':[{'type':'rapid','axes':{'C':90}}]})
    def test_rejects_profile_mismatch(self):
        with self.assertRaisesRegex(PostError,'altui utilaj'): VictorVturnA26yV33Post(load('haas_ds30y_preview.json'))
    def test_rejects_axis_out_of_range(self):
        with self.assertRaisesRegex(PostError,'depășește limitele'):
            HaasDs30yV33Post(test_profile(load('haas_ds30y_preview.json'))).generate_preview({'program_number':'1','spindle_rpm':500,'moves':[{'type':'rapid','axes':{'X':300}}]})
    def test_rejects_nan_feed(self):
        with self.assertRaises(PostError):
            HaasDs30yV33Post(test_profile(load('haas_ds30y_preview.json'))).generate_preview({'program_number':'1','spindle_rpm':500,'moves':[{'type':'linear','axes':{'X':1},'feed':float('nan')}]})
if __name__=='__main__': unittest.main()
