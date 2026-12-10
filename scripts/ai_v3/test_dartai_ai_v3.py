import sys, unittest, tempfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from dartai_ai_engine_v3 import *
class V3Tests(unittest.TestCase):
 def test_controller_and_technology(self):
  r=analyze_evidence('Haas NGC FANUC lathe strung CNC','manual.pdf'); self.assertIn('HAAS NGC',r['controllers']); self.assertIn('turning',r['technology_candidates'])
 def test_dimension_units(self):
  r=analyze_evidence('Diameter 2.0 IN and length 25 mm'); vals=[x['value'] for x in r['dimension_candidates']]; self.assertIn(50.8,vals); self.assertIn(25.0,vals)
 def test_axis_evidence_review_flag(self):
  r=analyze_evidence('X axis travel 250 mm'); self.assertEqual(r['axis_candidates'][0]['axis'],'X'); self.assertEqual(r['axis_candidates'][0]['status'],'candidate_requires_confirmation')
 def test_process_gate_blocks_nc(self):
  r=propose_process({}, {}, {}, []); self.assertFalse(r['nc_generation_allowed']); self.assertTrue(r['missing_inputs'])
 def test_tool_ranking_is_explainable(self):
  t=[{'tool_id':'T1','technologies':['turning'],'material_families':['steel'],'source_ref':'OEM'}]
  r=propose_process({'geometry_approved':True,'material_grade':'4140','machine_profile_id':'M1','workholding_confirmed':True,'operations_needed':['roughing']},{'technology':'turning','controller_version':'v1','tool_interfaces':[],'postprocessor_qualified':True},{'family':'steel','grade':'4140'},t)
  self.assertEqual(r['tool_candidates'][0]['tool_id'],'T1'); self.assertEqual(r['tool_candidates'][0]['score'],65)
 def test_kinematics_rejects_bad_limits(self):
  r=validate_kinematics({'axes':[{'name':'X','min':10,'max':-10,'unit':'mm','type':'linear'}]}); self.assertFalse(r['valid_structure'])
 def test_local_retrieval_cites_source(self):
  r=retrieve_local_context('maximum spindle speed',[{'source_id':'manual-1','text':'Maximum spindle speed is 6000 rpm. Travel is 200 mm.'}]); self.assertEqual(r[0]['source_id'],'manual-1')
 def test_ingest_hash(self):
  with tempfile.TemporaryDirectory() as td:
   p=Path(td)/'doc.txt'; p.write_text('FANUC'); d=ingest_document(str(p)); self.assertEqual(d['method'],'utf8_text'); self.assertEqual(len(d['sha256']),64)
if __name__=='__main__': unittest.main(verbosity=2)
