#!/usr/bin/env python3
"""DartAi v3.0 explainable, evidence-grounded manufacturing intelligence.
Offline reference engine. Suggestions only; never emits machine NC code.
"""
from __future__ import annotations
import hashlib, json, math, re
from pathlib import Path
from typing import Any

SCHEMA = 'dartai.ai.manufacturing_intelligence.v3'
CONTROLLERS = ['FANUC','SINUMERIK','HEIDENHAIN','MAZATROL','OKUMA OSP','HAAS NGC','MITSUBISHI','SYNTEC','GSK','LINUXCNC','GRBL','BECKHOFF','BOSCH REXROTH','NUM']
TECH = {
 'turning':['lathe','turning','strung','strunjire','strung cnc'],
 'milling':['milling','frezare','machining center','centru de prelucrare'],
 'wire_edm':['wire edm','wire-cut','electroeroziune cu fir'],
 'sinker_edm':['sinker edm','die sinking','electroeroziune cu electrod'],
 'laser':['laser cutting','laser'], 'waterjet':['waterjet','water jet','jet de apa'],
 'plasma':['plasma cutting','plasma'], 'additive':['3d printer','additive manufacturing','imprimare 3d']}
DIMENSION = re.compile(r'(?<![A-Z0-9])(?:Ø|DIA\.?\s*)?\s*(\d{1,5}(?:[.,]\d{1,4})?)\s*(MM|CM|IN|INCH)?\b', re.I)
AXIS = re.compile(r'\b([XYZABC])\s*(?:(?:AXIS\s*)?(?:TRAVEL|STROKE)|AXIS)?\s*[:=]?\s*(?:±|\+/-)?\s*(-?\d+(?:[.,]\d+)?)\s*(MM)?\b', re.I)

def sha(data: bytes) -> str: return hashlib.sha256(data).hexdigest()

def ingest_document(path: str) -> dict[str, Any]:
    p=Path(path); raw=p.read_bytes(); ext=p.suffix.lower(); extracted=''; method='none'; warnings=[]
    if ext in {'.txt','.md','.csv','.json','.xml','.yaml','.yml'}:
        extracted=raw.decode('utf-8',errors='replace'); method='utf8_text'
    elif ext=='.pdf':
        try:
            from pypdf import PdfReader
            reader=PdfReader(str(p)); extracted='\n'.join(pg.extract_text() or '' for pg in reader.pages); method='pdf_text_layer'
            if not extracted.strip(): warnings.append('PDF fără strat text; OCR extern necesar.')
        except Exception as e: warnings.append(f'PDF neprelucrat: {type(e).__name__}; instalează pypdf sau furnizează text OCR.')
    elif ext in {'.png','.jpg','.jpeg','.tif','.tiff','.bmp'}:
        try:
            import pytesseract
            from PIL import Image
            extracted=pytesseract.image_to_string(Image.open(p)); method='tesseract_ocr'
        except Exception: warnings.append('OCR indisponibil: imaginea este înregistrată cu hash, dar nu s-a extras text. Necesită Tesseract + Pillow.')
    else: warnings.append(f'Format neacceptat pentru extragere textuală: {ext}')
    return {'source_id':p.name,'sha256':sha(raw),'bytes':len(raw),'format':ext,'method':method,'text':extracted,'characters':len(extracted),'warnings':warnings,'requires_review':True}

def _unit(v: str, unit: str|None) -> tuple[float,str]:
    x=float(v.replace(',','.')); u=(unit or 'mm').lower()
    if u=='cm': return x*10,'mm'
    if u in ('in','inch'): return x*25.4,'mm'
    return x,'mm'

def analyze_evidence(text: str, source_id: str='operator_input') -> dict[str, Any]:
    upper=text.upper(); controllers=[c for c in CONTROLLERS if c in upper]
    tech=[k for k,terms in TECH.items() if any(t in text.lower() for t in terms)]
    axes=[]
    for m in AXIS.finditer(text):
        axes.append({'axis':m.group(1).upper(),'value':float(m.group(2).replace(',','.')),'unit':'mm','source_id':source_id,'confidence':0.55,'status':'candidate_requires_confirmation'})
    dims=[]
    for m in DIMENSION.finditer(text):
        val,unit=_unit(m.group(1),m.group(2)); dims.append({'value':val,'unit':unit,'raw':m.group(0).strip(),'source_id':source_id,'confidence':0.45,'status':'candidate_requires_confirmation'})
    model=re.findall(r'\b(?:ST|DS|VF|UMC|Vturn|NLX|DMG|CTX|INTEGREX|QUICK TURN)[- ]?[A-Z0-9-]{1,14}\b',text,re.I)
    return {'controllers':controllers,'technology_candidates':tech,'machine_model_candidates':sorted(set(model),key=str.upper),'axis_candidates':axes[:100],'dimension_candidates':dims[:300],
      'evidence_count':len(axes)+len(dims)+len(controllers)+len(tech)+len(model),'source_id':source_id,
      'limitations':['Heuristic extraction, not certified drawing interpretation.','Dimension candidates may include notes, tolerances or unrelated numbers.','Every candidate needs human confirmation against controlled OEM/drawing revision.']}

def retrieve_local_context(question: str, documents: list[dict], top_k:int=5) -> list[dict]:
    terms=set(re.findall(r'[a-z0-9]{3,}',question.lower())); ranked=[]
    for d in documents:
        txt=str(d.get('text','')); chunks=re.split(r'(?<=[.!?\n])\s+',txt)
        for i,ch in enumerate(chunks):
            tokens=set(re.findall(r'[a-z0-9]{3,}',ch.lower())); score=len(terms & tokens)
            if score: ranked.append({'source_id':d.get('source_id','unknown'),'chunk_index':i,'text':ch[:700],'lexical_score':score,'requires_source_review':True})
    return sorted(ranked,key=lambda x:(-x['lexical_score'],x['source_id']))[:max(1,min(top_k,20))]

def propose_process(part:dict, machine:dict, material:dict, tools:list[dict]) -> dict:
    risks=[]; missing=[]
    for key in ('geometry_approved','material_grade','machine_profile_id','workholding_confirmed'):
        if not part.get(key): missing.append(key)
    tech=machine.get('technology','unknown'); family=material.get('family','unknown')
    candidates=[]
    for t in tools:
        score=0; why=[]
        if tech in t.get('technologies',[]): score+=30; why.append('tehnologie declarată compatibilă')
        if family in t.get('material_families',[]): score+=25; why.append('familie material declarată')
        if t.get('machine_interface') in machine.get('tool_interfaces',[]): score+=25; why.append('interfață declarată compatibilă')
        if t.get('source_ref'): score+=10; why.append('referință documentară prezentă')
        if t.get('operation') in part.get('operations_needed',[]): score+=10; why.append('operație solicitată')
        candidates.append({'tool_id':t.get('tool_id','unidentified'),'score':score,'reasons':why,'approval':'engineer_review_required'})
    candidates.sort(key=lambda x:-x['score'])
    if not material.get('grade'): risks.append('Gradul exact al materialului lipsește; nu se propun parametri de așchiere.')
    if not machine.get('controller_version'): risks.append('Versiunea controlerului nu este confirmată.')
    if not machine.get('postprocessor_qualified'): risks.append('Postprocesorul nu este calificat pentru configurația exactă.')
    if not part.get('drawing_revision'): risks.append('Revizia desenului nu este identificată.')
    steps=[]
    for stage,action in [('drawing','Confirmă geometria, toleranțele, rugozitatea și revizia desenului.'),('material','Confirmă standardul și gradul materialului din certificat.'),('setup','Confirmă utilajul, prinderea, originea, sculele și măsurarea.'),('process','Revizuiește ordinea operațiilor și accesibilitatea.'),('simulation','Rulează simularea cinematică și verificările de coliziune disponibile.'),('post','Califică postprocesorul pe configurația reală și teste documentate.')]:
        steps.append({'stage':stage,'action':action,'human_approval_required':True})
    return {'status':'blocked_pending_engineering_inputs' if missing or risks else 'engineering_review_ready','missing_inputs':missing,'risk_flags':risks,'tool_candidates':candidates[:10],'proposed_steps':steps,'cutting_parameters':'not_provided_without_verified_grade_and_tool_data','nc_generation_allowed':False}

def validate_kinematics(profile:dict) -> dict:
    axes=profile.get('axes',[]); errors=[]; seen=set()
    for a in axes:
        name=a.get('name')
        if not name or name in seen: errors.append('Axa lipsește sau este duplicată.')
        seen.add(name)
        lo=a.get('min'); hi=a.get('max')
        if not isinstance(lo,(int,float)) or not isinstance(hi,(int,float)) or lo>=hi: errors.append(f'Limite invalide pentru axa {name}.')
        if a.get('unit') not in ('mm','deg'): errors.append(f'Unitate neacceptată pentru axa {name}.')
        if a.get('type') not in ('linear','rotary'): errors.append(f'Tip axă invalid pentru {name}.')
    return {'valid_structure':not errors,'axis_count':len(axes),'errors':errors,'kinematic_simulation':'not_performed','nc_generation_allowed':False}

def build_job_report(drawing_text:str, source_id:str, part:dict, machine:dict, material:dict, tools:list[dict], docs:list[dict]|None=None) -> dict:
    evidence=analyze_evidence(drawing_text,source_id)
    plan=propose_process(part,machine,material,tools)
    return {'schema':SCHEMA,'evidence':evidence,'retrieved_document_context':retrieve_local_context(' '.join([str(part),str(machine),str(material)]),docs or []),'process_proposal':plan,
      'decision':'human_engineering_review_required','nc_generation_allowed':False,'created_by':'DartAi offline deterministic analysis engine v3.0'}

if __name__=='__main__':
 import argparse
 ap=argparse.ArgumentParser(); ap.add_argument('--document',required=True); ap.add_argument('--output'); a=ap.parse_args()
 d=ingest_document(a.document); r=analyze_evidence(d['text'],d['source_id']); result={'document':{k:v for k,v in d.items() if k!='text'},'analysis':r}
 out=json.dumps(result,indent=2,ensure_ascii=False); Path(a.output).write_text(out,encoding='utf-8') if a.output else print(out)
