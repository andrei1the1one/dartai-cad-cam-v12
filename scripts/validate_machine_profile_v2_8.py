#!/usr/bin/env python3
"""Validate exact-machine onboarding profiles; discovery entries never imply NC readiness."""
import json, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parents[1]
ALLOWED = {'not_started','in_development','bench_tested','machine_simulated','operator_approved','production_released'}
REQUIRED_RELEASE = {'manufacturer','model','technology_family','controller','axes','units','postprocessor_id','builder_documentation_refs','m_code_map_ref','tooling_options'}

def validate(p):
    errors=[]; warnings=[]
    missing=REQUIRED_RELEASE-set(p)
    if missing: errors.append('missing fields: '+', '.join(sorted(missing)))
    for key in ('machine_id','manufacturer','model','technology_family'):
        if not str(p.get(key,'')).strip(): errors.append(f'{key} must be non-empty')
    c=p.get('controller',{})
    for key in ('vendor','model','version'):
        if not str(c.get(key,'')).strip(): errors.append(f'controller.{key} must be non-empty')
    if p.get('units') not in ('metric','imperial'): errors.append('units must be metric or imperial')
    axes=p.get('axes',[])
    if not axes: errors.append('at least one declared axis is required')
    names=set()
    for i,a in enumerate(axes):
        n=a.get('name','')
        if not n or n in names: errors.append(f'axis[{i}] name missing or duplicated')
        names.add(n)
        lim=a.get('limits',{})
        if not isinstance(lim.get('min'),(int,float)) or not isinstance(lim.get('max'),(int,float)) or lim.get('min',0)>=lim.get('max',0): errors.append(f'axis[{i}] requires numeric min < max')
        if a.get('kind') not in ('linear','rotary','robot_joint','external'): errors.append(f'axis[{i}] invalid kind')
    q=p.get('postprocessor_qualification','not_started')
    if q not in ALLOWED: errors.append('invalid postprocessor_qualification')
    if q in ('operator_approved','production_released'):
        for k in ('postprocessor_id','m_code_map_ref','builder_documentation_refs'):
            if not p.get(k): errors.append(f'{k} required at {q}')
        if not p.get('controller',{}).get('version'): errors.append('exact controller version required')
        if not p.get('tooling_options'): errors.append('tooling/options must be documented')
    if q == 'production_released' and not p.get('release_evidence_refs'):
        errors.append('release_evidence_refs required for production_released')
    if q in ('not_started','in_development','bench_tested','machine_simulated'):
        warnings.append('profile is not production released; final NC output must remain blocked')
    return errors,warnings

def main():
    files=sys.argv[1:] or [str(x) for x in (ROOT/'machine_profiles').glob('*.json')]
    if not files: print('No machine profiles found'); return 0
    failed=0
    for f in files:
        p=json.loads(pathlib.Path(f).read_text(encoding='utf-8')); e,w=validate(p)
        print(('FAIL' if e else 'OK  ')+f' {p.get("machine_id",f)}')
        for x in e: print('  ERROR:',x)
        for x in w: print('  BLOCK:',x)
        failed += bool(e)
    return 1 if failed else 0
if __name__=='__main__': raise SystemExit(main())
