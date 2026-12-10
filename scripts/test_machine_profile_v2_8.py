#!/usr/bin/env python3
import importlib.util, pathlib, unittest
P=pathlib.Path(__file__).with_name('validate_machine_profile_v2_8.py')
spec=importlib.util.spec_from_file_location('profile_validator',P); mod=importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
class ProfileTests(unittest.TestCase):
 def setUp(self):
  self.p={'machine_id':'test','manufacturer':'OEM','model':'M1','technology_family':'milling_3axis','controller':{'vendor':'CNC','model':'C1','version':'1.0'},'axes':[{'name':'X','kind':'linear','limits':{'min':-100,'max':100}}],'units':'metric','tooling_options':['tool list pending'],'m_code_map_ref':'','builder_documentation_refs':[],'postprocessor_id':'test-post','postprocessor_qualification':'in_development','release_evidence_refs':[]}
 def test_development_profile_valid_but_blocked(self):
  e,w=mod.validate(self.p); self.assertEqual(e,[]); self.assertTrue(any('blocked' in x for x in w))
 def test_invalid_axis_limits_rejected(self):
  self.p['axes'][0]['limits']={'min':10,'max':10}; e,_=mod.validate(self.p); self.assertTrue(any('min < max' in x for x in e))
 def test_production_requires_evidence(self):
  self.p.update(postprocessor_qualification='production_released',m_code_map_ref='mcode.pdf',builder_documentation_refs=['manual.pdf'],release_evidence_refs=[]); e,_=mod.validate(self.p); self.assertTrue(any('release_evidence_refs' in x for x in e))
 def test_duplicate_axes_rejected(self):
  self.p['axes'].append(dict(self.p['axes'][0])); e,_=mod.validate(self.p); self.assertTrue(any('duplicated' in x for x in e))
if __name__=='__main__': unittest.main()
