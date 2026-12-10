#!/usr/bin/env python3
import importlib.util, pathlib, unittest
P=pathlib.Path(__file__).parent/'ai_v2_9'/'ai_copilot_v2_9.py'
s=importlib.util.spec_from_file_location('copilot',P); m=importlib.util.module_from_spec(s); s.loader.exec_module(m)
class AICopilotTests(unittest.TestCase):
 def test_extracts_controller_and_machine_candidates(self):
  r=m.extract_evidence('Machine model ST-20Y, controller HAAS NGC, turning')
  self.assertIn('HAAS NGC',r['controllers']); self.assertTrue(r['model_candidates'])
 def test_axis_values_are_review_required(self):
  r=m.extract_evidence('X axis travel: 200 mm')
  self.assertEqual(r['axis_evidence'][0]['value'],200); self.assertTrue(r['axis_evidence'][0]['needs_review'])
 def test_incomplete_job_blocked(self):
  r=m.plan_job({'drawing_review':'pending'})
  self.assertEqual(r['status'],'blocked_pending_inputs'); self.assertFalse(r['nc_generation_allowed'])
 def test_even_complete_job_never_emits_nc(self):
  j={k:'ok' for k in ['drawing_review','material','machine_profile_id','workholding','tooling']}; j.update(drawing_review='approved',machine_profile_production_released=True,postprocessor_qualified=True,simulation_passed=True,material_grade='AISI 4140')
  r=m.plan_job(j); self.assertFalse(r['nc_generation_allowed'])
 def test_tool_ranking_requires_confirmation(self):
  r=m.rank_tool_candidates([{'tool_id':'T1','material_families':['steel']}],{'family':'steel'},{})
  self.assertTrue(r[0]['requires_engineer_confirmation'])
if __name__=='__main__': unittest.main()
