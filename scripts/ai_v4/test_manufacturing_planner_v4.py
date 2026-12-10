import unittest
from manufacturing_planner_v4 import plan_job, SCHEMA

BASE = {
 "job_id":"V4-TEST-01", "drawing_approved":True, "workholding_confirmed":True,
 "material":{"id":"aisi4140","grade_confirmed":True,"datasheet_verified":True},
 "machine":{"id":"haas_ds30y","controller":"Haas NGC","configuration_confirmed":True,
   "oem_evidence_attached":True,"supported_processes":["turning"],"verified_axes":["X","Z"],"requested_axes":["X","Z"]},
 "features":[{"id":"od1","type":"turned_od"},{"id":"th1","type":"external_thread"}],
 "tools":[{"id":"tool1","process":"turning","verified":True,"machine_id":"haas_ds30y"}]
}

class PlannerV4Tests(unittest.TestCase):
 def test_valid_turning_plan_is_review_only(self):
  r=plan_job(BASE)
  self.assertEqual(r['schema'],SCHEMA)
  self.assertEqual(r['status'],'engineering_review_required')
  self.assertEqual(len(r['operations']),2)
  self.assertFalse(r['nc_generation_allowed'])
  self.assertFalse(r['production_release_allowed'])
 def test_unconfirmed_grade_blocks(self):
  j={**BASE,'material':{**BASE['material'],'grade_confirmed':False}}
  self.assertIn('material.grade_confirmed',plan_job(j)['missing_inputs'])
 def test_unknown_axis_blocks(self):
  j={**BASE,'machine':{**BASE['machine'],'requested_axes':['X','Y','Z']}}
  self.assertTrue(any('Axa Y' in e for e in plan_job(j)['blocking_errors']))
 def test_missing_tool_is_reported(self):
  j={**BASE,'tools':[]}
  r=plan_job(j)
  self.assertIn('tool_for:turned_od',r['missing_inputs'])
 def test_unsupported_technology_blocks(self):
  j={**BASE,'features':[{'id':'p1','type':'milled_pocket'}]}
  r=plan_job(j)
  self.assertEqual(r['operations'][0]['status'],'blocked_machine_capability')
  self.assertTrue(r['blocking_errors'])
 def test_unknown_feature_rejected(self):
  j={**BASE,'features':[{'type':'magic_cut'}]}
  self.assertTrue(plan_job(j)['blocking_errors'])
 def test_missing_drawing_and_workholding(self):
  j={**BASE,'drawing_approved':False,'workholding_confirmed':False}
  r=plan_job(j)
  self.assertIn('drawing_approved',r['missing_inputs'])
  self.assertIn('workholding_confirmed',r['missing_inputs'])
 def test_unverified_tool_downgraded(self):
  j={**BASE,'tools':[{'id':'tool1','process':'turning','verified':False,'machine_id':'haas_ds30y'}]}
  self.assertEqual(plan_job(j)['operations'][0]['status'],'tool_candidate_requires_engineer_verification')

if __name__=='__main__': unittest.main()
