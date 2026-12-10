#!/usr/bin/env python3
"""DartAi v10 engineering workflow orchestrator. Proposal/review only; never emits NC."""
from __future__ import annotations
from dataclasses import dataclass, asdict
from typing import Any
import json

SCHEMA = "dartai.engineering_workflow.v10"
AXES = set("XYZABCUVW")
FEATURES = {
 "turned_od": ("rough_turning", "finish_turning"),
 "turned_id": ("pilot_bore_review", "boring"),
 "facing": ("facing",), "groove": ("grooving",),
 "external_thread": ("external_threading",), "internal_thread": ("internal_threading",),
 "drilled_hole": ("spot_drill_review", "drilling"),
 "milled_pocket": ("rough_pocket_milling", "finish_pocket_milling"),
 "contour_2d": ("contour_milling",), "surface_3d": ("surface_milling",),
 "laser_profile": ("laser_profile_cutting",), "plasma_profile": ("plasma_profile_cutting",),
 "wire_edm_profile": ("wire_edm_cutting",), "additive_geometry": ("qualified_layer_build",),
}
PROCESS = {
 "rough_turning":"turning", "finish_turning":"turning", "pilot_bore_review":"turning", "boring":"turning",
 "facing":"turning", "grooving":"turning", "external_threading":"turning", "internal_threading":"turning",
 "spot_drill_review":"drilling", "drilling":"drilling", "rough_pocket_milling":"milling", "finish_pocket_milling":"milling",
 "contour_milling":"milling", "surface_milling":"milling", "laser_profile_cutting":"laser", "plasma_profile_cutting":"plasma",
 "wire_edm_cutting":"wire_edm", "qualified_layer_build":"additive"}
@dataclass
class Step:
    sequence:int; feature_id:str; operation:str; process:str; status:str; tool_candidates:list[str]; notes:list[str]

def build_workflow(job:dict[str,Any])->dict[str,Any]:
    errors=[]; missing=[]; warnings=[]; steps=[]
    material=job.get('material') if isinstance(job.get('material'),dict) else {}
    machine=job.get('machine') if isinstance(job.get('machine'),dict) else {}
    features=job.get('features') if isinstance(job.get('features'),list) else []
    tools=job.get('tools') if isinstance(job.get('tools'),list) else []
    checks={
      'job_id':bool(job.get('job_id')), 'drawing_approved':job.get('drawing_approved') is True,
      'material_id':bool(material.get('id')), 'material_grade_confirmed':material.get('grade_confirmed') is True,
      'material_evidence':material.get('datasheet_verified') is True,
      'machine_id':bool(machine.get('id')), 'controller':bool(machine.get('controller')),
      'machine_configuration':machine.get('configuration_confirmed') is True,
      'machine_oem_evidence':machine.get('oem_evidence_attached') is True,
      'workholding':job.get('workholding_confirmed') is True,
      'tooling_review':job.get('tooling_reviewed') is True,
      'setup_reviewed':job.get('setup_reviewed') is True,
    }
    missing.extend(k for k,v in checks.items() if not v)
    if not features: errors.append('No manufacturing features supplied.')
    supported=set(machine.get('supported_processes') or [])
    verified_axes=set(machine.get('verified_axes') or [])
    for i,f in enumerate(features,1):
      if not isinstance(f,dict) or f.get('type') not in FEATURES:
        errors.append(f'Feature {i}: unknown or malformed feature type.'); continue
      fid=str(f.get('id') or f'feature_{i}')
      for op in FEATURES[f['type']]:
        proc=PROCESS[op]; status='ready_for_engineering_review'; notes=[]
        if proc not in supported:
          status='blocked_machine_capability'; errors.append(f'{fid}: machine capability for {proc} is not confirmed.')
        requested=set(f.get('required_axes') or [])
        if not requested.issubset(AXES):
          status='blocked_unknown_axis'; errors.append(f'{fid}: unsupported axis identifier.')
        elif not requested.issubset(verified_axes):
          status='blocked_unverified_axis'; errors.append(f'{fid}: required axes are not verified: {sorted(requested-verified_axes)}')
        matches=[t for t in tools if isinstance(t,dict) and t.get('process')==proc and t.get('verified') is True and t.get('machine_id')==machine.get('id')]
        if not matches:
          if status.startswith('ready'): status='tooling_candidate_required'
          notes.append('No verified tool assembly matched to this exact machine.')
        if not f.get('dimensions_confirmed',False): notes.append('Feature dimensions require operator confirmation.')
        steps.append(asdict(Step(len(steps)+1,fid,op,proc,status,[str(t.get('id')) for t in matches],notes)))
    if job.get('stock_geometry_confirmed') is not True: missing.append('stock_geometry_confirmed')
    if job.get('fixture_geometry_confirmed') is not True: missing.append('fixture_geometry_confirmed')
    if job.get('collision_simulation_passed') is not True: missing.append('collision_simulation_passed')
    if job.get('independent_program_review') is not True: missing.append('independent_program_review')
    if job.get('dry_run_approved') is not True: missing.append('dry_run_approved')
    if not machine.get('travel_limits_verified',False): warnings.append('Machine travel limits are not evidenced.')
    if not machine.get('kinematics_verified',False): warnings.append('Machine kinematics are not verified; multi-axis planning is blocked.')
    blocked=bool(errors) or any(x['status'].startswith('blocked') for x in steps)
    ready=not blocked and not missing and all(x['status']=='ready_for_engineering_review' for x in steps)
    return {'schema':SCHEMA,'job_id':job.get('job_id'),'status':'ready_for_independent_release_review' if ready else ('blocked' if blocked else 'engineering_review_required'),
      'checks':checks,'operations':steps,'missing_inputs':sorted(set(missing)),'blocking_errors':errors,'warnings':warnings,
      'nc_generation_allowed':False,'production_release_allowed':False,
      'release_note':'v10 is an engineering workflow and verification gate. It does not create certified machine-ready NC.'}

def main():
 import argparse
 ap=argparse.ArgumentParser(); ap.add_argument('job_json'); ap.add_argument('--output'); a=ap.parse_args()
 result=build_workflow(json.loads(open(a.job_json,encoding='utf-8').read()))
 out=json.dumps(result,indent=2,ensure_ascii=False)
 if a.output: open(a.output,'w',encoding='utf-8').write(out+'\n')
 else: print(out)
if __name__=='__main__': main()
