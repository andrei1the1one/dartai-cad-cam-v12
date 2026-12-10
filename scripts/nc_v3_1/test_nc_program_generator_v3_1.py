import json, unittest
from pathlib import Path
from nc_program_generator_v3_1 import NcProgramGeneratorV31, NcGenerationError
ROOT=Path(__file__).resolve().parents[2]
PROFILE=ROOT/'config/nc_v3_1/iso_fanuc_demo_profile.json'
JOB=ROOT/'testdata/nc_v3_1/multiaxis_demo_job.json'
class GeneratorTests(unittest.TestCase):
 def setUp(self): self.g=NcProgramGeneratorV31.from_file(PROFILE); self.job=json.loads(JOB.read_text())
 def test_emits_g_and_m_codes(self):
  r=self.g.generate(self.job); self.assertIn('G00',r['program']); self.assertIn('G01',r['program']); self.assertIn('M03',r['program']); self.assertIn('M05',r['program']); self.assertIn('M30',r['program'])
 def test_emits_all_six_axes(self):
  p=self.g.generate(self.job)['program']
  for a in ('X','Y','Z','A','B','C'): self.assertIn(a,p)
 def test_preview_not_production(self):
  r=self.g.generate(self.job); self.assertFalse(r['production_export_allowed']); self.assertEqual(r['status'],'simulation_preview_only')
 def test_disabled_axis_blocked(self):
  self.job['moves'][0]['axes']['U']=1
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_out_of_limits_blocked(self):
  self.job['moves'][0]['axes']['X']=999
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_invalid_feed_blocked(self):
  self.job['moves'][1]['feed']=99999
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_unmapped_arc_not_silently_emitted(self):
  self.job['moves'][0]['type']='arc'
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_invalid_program_number(self):
  self.job['program_number']='ABC'
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_unknown_work_offset_blocked(self):
  self.job['work_offset']='G59.1'
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_missing_code_map_blocked(self):
  p=json.loads(PROFILE.read_text()); del p['code_map']['spindle_stop']
  with self.assertRaises(NcGenerationError): NcProgramGeneratorV31(p)
if __name__=='__main__': unittest.main(verbosity=2)
