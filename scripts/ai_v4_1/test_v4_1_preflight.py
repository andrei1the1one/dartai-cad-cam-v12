import sys, tempfile, unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from cad_exchange_v4_1 import parse_dxf, inspect_cad
from kinematics_preflight_v4_1 import validate_kinematics, collision_screen

class V41Tests(unittest.TestCase):
 def test_dxf_line_and_circle_extract(self):
  d='0\\nSECTION\\n2\\nENTITIES\\n0\\nLINE\\n10\\n1\\n20\\n2\\n11\\n3\\n21\\n4\\n0\\nCIRCLE\\n10\\n5\\n20\\n6\\n40\\n2\\n0\\nENDSEC\\n0\\nEOF\\n'.replace('\\n','\n')
  with tempfile.TemporaryDirectory() as td:
   p=Path(td)/'part.dxf'; p.write_text(d); r=parse_dxf(p)
  self.assertEqual(r['status'],'geometry_extracted_review_required'); self.assertEqual(len(r['entities']),2)
 def test_unknown_axis_blocks(self):
  r=validate_kinematics({'verified_axes':['X','Z'],'axis_limits':{'X':{'min':-10,'max':10}}},[{'Y':2}])
  self.assertEqual(r['status'],'blocked'); self.assertTrue(r['blocking_errors'])
 def test_travel_limit_blocks(self):
  r=validate_kinematics({'verified_axes':['X'],'axis_limits':{'X':{'min':-5,'max':5}}},[{'X':6}])
  self.assertEqual(r['status'],'blocked')
 def test_missing_travel_limits_warn(self):
  r=validate_kinematics({'verified_axes':['A']},[{'A':30}]); self.assertTrue(r['warnings']); self.assertFalse(r['blocking_errors'])
 def test_aabb_overlap_detected(self):
  a={'x_min':0,'x_max':2,'y_min':0,'y_max':2,'z_min':0,'z_max':2}; b={'x_min':1,'x_max':3,'y_min':1,'y_max':3,'z_min':1,'z_max':3}
  self.assertTrue(collision_screen(a,b)['aabb_overlap'])
 def test_aabb_disjoint_is_not_certified_collision_free(self):
  a={'x_min':0,'x_max':1,'y_min':0,'y_max':1,'z_min':0,'z_max':1}; b={'x_min':2,'x_max':3,'y_min':2,'y_max':3,'z_min':2,'z_max':3}
  r=collision_screen(a,b); self.assertFalse(r['aabb_overlap']); self.assertIsNone(r['collision_free'])
 def test_stl_metadata_only(self):
  with tempfile.TemporaryDirectory() as td:
   p=Path(td)/'mesh.stl'; p.write_text('solid x\nendsolid x\n'); r=inspect_cad(p)
  self.assertEqual(r['format'],'STL'); self.assertEqual(r['status'],'mesh_detected_kernel_import_required')

if __name__=='__main__': unittest.main()
