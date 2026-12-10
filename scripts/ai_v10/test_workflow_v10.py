import unittest
from workflow_v10 import build_workflow, SCHEMA
BASE={"job_id":"V10-001","drawing_approved":True,"workholding_confirmed":True,"tooling_reviewed":True,"setup_reviewed":True,"stock_geometry_confirmed":True,"fixture_geometry_confirmed":True,"collision_simulation_passed":True,"independent_program_review":True,"dry_run_approved":True,"material":{"id":"aisi4140","grade_confirmed":True,"datasheet_verified":True},"machine":{"id":"haas_ds30y","controller":"Haas NGC","configuration_confirmed":True,"oem_evidence_attached":True,"supported_processes":["turning"],"verified_axes":["X","Z"],"travel_limits_verified":True,"kinematics_verified":True},"features":[{"id":"od1","type":"turned_od","required_axes":["X","Z"],"dimensions_confirmed":True}],"tools":[{"id":"cnmg","process":"turning","verified":True,"machine_id":"haas_ds30y"}]}
class V10Tests(unittest.TestCase):
 def test_valid_plan_remains_review_only(self):
  r=build_workflow(BASE); self.assertEqual(r['schema'],SCHEMA); self.assertEqual(r['status'],'ready_for_independent_release_review'); self.assertFalse(r['nc_generation_allowed']); self.assertFalse(r['production_release_allowed'])
 def test_missing_setup_gate_blocks_release(self):
  j={**BASE,'setup_reviewed':False}; self.assertIn('setup_reviewed',build_workflow(j)['missing_inputs'])
 def test_unverified_axis_blocks(self):
  j={**BASE,'features':[{'id':'p','type':'turned_od','required_axes':['X','Y']} ]}; self.assertEqual(build_workflow(j)['status'],'blocked')
 def test_unmatched_tool_requires_candidate(self):
  j={**BASE,'tools':[]}; self.assertEqual(build_workflow(j)['operations'][0]['status'],'tooling_candidate_required')
 def test_unsupported_process_blocks(self):
  j={**BASE,'features':[{'id':'p','type':'milled_pocket'}]}; self.assertEqual(build_workflow(j)['status'],'blocked')
 def test_unknown_feature_blocks(self):
  j={**BASE,'features':[{'id':'p','type':'teleport'}]}; self.assertTrue(build_workflow(j)['blocking_errors'])
 def test_missing_stock_and_collision_gate(self):
  j={**BASE,'stock_geometry_confirmed':False,'collision_simulation_passed':False}; r=build_workflow(j); self.assertIn('stock_geometry_confirmed',r['missing_inputs']); self.assertIn('collision_simulation_passed',r['missing_inputs'])
 def test_multi_feature_sequence(self):
  j={**BASE,'features':BASE['features']+[{'id':'groove','type':'groove','required_axes':['X','Z'],'dimensions_confirmed':True}]}; self.assertEqual([x['sequence'] for x in build_workflow(j)['operations']],[1,2,3])
if __name__=='__main__': unittest.main()
