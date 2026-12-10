#!/usr/bin/env python3
"""DartAi v2.9 deterministic AI copilot reference engine.
It extracts evidence and proposes structured next steps; it never emits NC code.
"""
from __future__ import annotations
import hashlib, json, re
from pathlib import Path
from typing import Any

AXIS_PATTERNS = {
    'X': r'\bX\s*(?:(?:axis\s*)?(?:travel|stroke)|axis|\+/-|±)?\s*[:=]?\s*(-?\d+(?:[.,]\d+)?)\s*(?:mm)?',
    'Y': r'\bY\s*(?:(?:axis\s*)?(?:travel|stroke)|axis|\+/-|±)?\s*[:=]?\s*(-?\d+(?:[.,]\d+)?)\s*(?:mm)?',
    'Z': r'\bZ\s*(?:(?:axis\s*)?(?:travel|stroke)|axis|\+/-|±)?\s*[:=]?\s*(-?\d+(?:[.,]\d+)?)\s*(?:mm)?',
}
CONTROLLER_HINTS = ['FANUC', 'SINUMERIK', 'HEIDENHAIN', 'MAZATROL', 'OSP', 'HAAS NGC', 'MITSUBISHI', 'SYNTEC', 'GSK', 'LINUXCNC', 'GRBL']
TECH_HINTS = {
 'turning': ['lathe','turning','strung','strunjire'], 'milling': ['milling','frezare','machining center'],
 'wire_edm': ['wire edm','wire-cut','electroeroziune cu fir'], 'laser': ['laser cutting','laser'],
 'additive': ['3d printer','additive manufacturing','imprimare 3d'], 'waterjet': ['waterjet','water jet'],
 'plasma': ['plasma cutting','plasma']}

def read_document(path: str) -> dict[str, Any]:
    p=Path(path); raw=p.read_bytes(); suffix=p.suffix.lower()
    if suffix in ('.txt','.md','.csv','.json','.xml','.yaml','.yml'):
        text=raw.decode('utf-8',errors='replace')
    elif suffix == '.pdf':
        try:
            from pypdf import PdfReader
            text='\n'.join(page.extract_text() or '' for page in PdfReader(str(p)).pages)
        except Exception as e:
            text=''; return {'source':p.name,'sha256':hashlib.sha256(raw).hexdigest(),'text':'','status':'unsupported_or_unreadable_pdf','warning':str(e)}
    else:
        text=''; return {'source':p.name,'sha256':hashlib.sha256(raw).hexdigest(),'text':'','status':'unsupported_format'}
    return {'source':p.name,'sha256':hashlib.sha256(raw).hexdigest(),'text':text,'status':'text_extracted','characters':len(text)}

def extract_evidence(text: str, source: str='user_input') -> dict[str, Any]:
    upper=text.upper(); controllers=[x for x in CONTROLLER_HINTS if x in upper]
    technologies=[k for k,terms in TECH_HINTS.items() if any(t in text.lower() for t in terms)]
    axes=[]
    for axis,pat in AXIS_PATTERNS.items():
        vals=re.findall(pat,text,re.I)
        if vals:
            for v in vals[:3]: axes.append({'axis':axis,'value':float(v.replace(',','.')),'unit':'mm','source':source,'confidence':0.55,'needs_review':True})
    model_matches=re.findall(r'\b(?:ST|DS|VF|UMC|Vturn|NLX|DMG|CTX)[- ]?[A-Z0-9-]{1,12}\b',text,re.I)
    return {'controllers':controllers,'technology_candidates':technologies,'model_candidates':sorted(set(model_matches)),
            'axis_evidence':axes,'source':source,'limitations':['Heuristic extraction only; confirm every value against the OEM manual and machine build sheet.']}

def plan_job(job: dict[str, Any]) -> dict[str, Any]:
    """Produce a safe, explainable manufacturing plan skeleton, not toolpaths or NC."""
    required=['drawing_review','material','machine_profile_id','workholding','tooling']
    missing=[k for k in required if not job.get(k)]
    risks=[]
    if job.get('drawing_review') != 'approved': risks.append('Desenul/cotele nu sunt aprobate de operator.')
    if not job.get('machine_profile_production_released'): risks.append('Profilul utilajului nu este eliberat pentru producție.')
    if not job.get('postprocessor_qualified'): risks.append('Postprocesorul nu este calificat pentru configurația exactă.')
    if not job.get('simulation_passed'): risks.append('Simularea nu are rezultat PASS documentat.')
    if not job.get('material_grade'): risks.append('Lipsă grad exact de material; parametrii de așchiere nu pot fi confirmați.')
    steps=[
      {'stage':'engineering_review','action':'Confirmă desenul, toleranțele, bazele și reviziile','requires_human':True},
      {'stage':'setup_validation','action':'Confirmă utilajul, controlerul, prinderea, sculele și măsurarea','requires_human':True},
      {'stage':'process_planning','action':'Propune succesiunea operațiilor și verifică accesibilitatea','requires_human':True},
      {'stage':'simulation','action':'Rulează simularea cinematică și verificările de coliziune disponibile','requires_human':True},
      {'stage':'postprocessor_validation','action':'Validează postprocesorul pe teste și documentație OEM','requires_human':True},
    ]
    return {'schema':'dartai.ai.job_plan.v2_9','status':'blocked_pending_inputs' if missing or risks else 'plan_ready_for_engineering_review',
      'missing_inputs':missing,'risk_flags':risks,'proposed_steps':steps,'nc_generation_allowed':False,
      'reason':'Acest copilot produce planuri explicabile. Generarea NC este un flux separat, controlat de gate-ul de calificare.'}

def rank_tool_candidates(tools: list[dict], material: dict, machine: dict) -> list[dict]:
    ranked=[]
    for t in tools:
        score=0; reasons=[]
        if t.get('machine_interface') and t.get('machine_interface') in machine.get('tool_interfaces',[]): score+=35; reasons.append('interfață compatibilă')
        if material.get('family') and material['family'] in t.get('material_families',[]): score+=30; reasons.append('familie material declarată')
        if t.get('operation') in machine.get('supported_operations',[]): score+=20; reasons.append('operație declarată')
        if t.get('manufacturer_document_ref'): score+=15; reasons.append('documentație producător referențiată')
        ranked.append({'tool_id':t.get('tool_id'),'score':score,'reasons':reasons,'requires_engineer_confirmation':True})
    return sorted(ranked,key=lambda x:x['score'],reverse=True)

def main():
    import argparse
    ap=argparse.ArgumentParser(); ap.add_argument('--text'); ap.add_argument('--source',default='user_input'); ap.add_argument('--job-json'); args=ap.parse_args()
    if args.job_json: result=plan_job(json.loads(Path(args.job_json).read_text()))
    else: result=extract_evidence(args.text or '',args.source)
    print(json.dumps(result,indent=2,ensure_ascii=False))
if __name__=='__main__': main()
