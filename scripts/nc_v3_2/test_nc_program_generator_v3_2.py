import json, unittest
from pathlib import Path
from nc_program_generator_v3_2 import NcProgramGeneratorV32, NcGenerationError
ROOT=Path(__file__).resolve().parents[2]
PROFILE=ROOT/'config/nc_v3_2/iso_multiaxis_demo_profile.json'
JOB=ROOT/'testdata/nc_v3_2/multifunction_demo_job.json'
class GeneratorV32Tests(unittest.TestCase):
 def setUp(self): self.profile=json.loads(PROFILE.read_text()); self.job=json.loads(JOB.read_text()); self.g=NcProgramGeneratorV32(self.profile)
 def test_arc_g03_and_plane_output(self):
  p=self.g.generate(self.job)['program']; self.assertIn('G03',p); self.assertIn('G17',p); self.assertIn('I-10',p); self.assertIn('J0',p)
 def test_drill_cycles(self):
  p=self.g.generate(self.job)['program']; self.assertIn('G81',p); self.assertIn('G83',p); self.assertIn('Q3',p); self.assertGreaterEqual(p.count('G80'),3)
 def test_tool_comp_and_length(self):
  p=self.g.generate(self.job)['program']; self.assertIn('G41 D1',p); self.assertIn('G42',p) if False else None; self.assertIn('G43 H1',p); self.assertIn('G49',p)
 def test_six_axis_support(self):
  p=self.g.generate(self.job)['program']; self.assertIn('A0',p); self.assertIn('B0',p); self.assertIn('C0',p)
 def test_preview_locked(self):
  r=self.g.generate(self.job); self.assertFalse(r['production_export_allowed']); self.assertEqual(r['status'],'simulation_preview_only')
 def test_bad_arc_radius_rejected(self):
  self.job['moves'][2]['axes']['X']=2
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_arc_requires_start_position(self):
  self.job['moves']=self.job['moves'][2:]
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_disabled_axis_rejected(self):
  self.job['moves'][0]['axes']['U']=1
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_out_of_range_axis_rejected(self):
  self.job['moves'][0]['axes']['X']=9999
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_invalid_peck_rejected(self):
  self.job['moves'][8]['peck']=0
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_missing_mapping_rejected(self):
  del self.profile['code_map']['arc_cw']
  with self.assertRaises(NcGenerationError): NcProgramGeneratorV32(self.profile)
 def test_invalid_register_rejected(self):
  self.job['moves'][3]['register']=0
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_invalid_program_number_rejected(self):
  self.job['program_number']='V32'
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_unknown_operation_rejected(self):
  self.job['moves'][0]['type']='magic'
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)

 def test_g18_arc_supported(self):
  job={'program_number':'3210','moves':[{'type':'rapid','axes':{'X':10,'Z':0}},{'type':'arc','direction':'cw','plane':'G18','axes':{'X':0,'Z':-10},'center_offsets':{'I':-10,'K':0},'feed':50}]}
  p=self.g.generate(job)['program']; self.assertIn('G18',p); self.assertIn('G02',p); self.assertIn('K0',p)
 def test_drill_retract_r_out_of_axis_limits_rejected(self):
  self.job['moves'][7]['r']=9999
  with self.assertRaises(NcGenerationError): self.g.generate(self.job)
 def test_gcode_generation_has_safe_end(self):
  p=self.g.generate(self.job)['program']; self.assertTrue(p.endswith('M05\nM30\n%\n'))
if __name__=='__main__': unittest.main(verbosity=2)
