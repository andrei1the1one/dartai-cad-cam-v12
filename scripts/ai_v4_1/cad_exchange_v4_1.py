#!/usr/bin/env python3
"""Conservative CAD intake for DartAi v4.1. DXF subset parser; STEP/STL are identified, not kernel-translated."""
from __future__ import annotations
import json, math, struct
from pathlib import Path
from typing import Any

SUPPORTED_DXF = {"LINE", "CIRCLE", "ARC", "LWPOLYLINE", "POINT"}

def parse_dxf(path: str | Path) -> dict[str, Any]:
    text = Path(path).read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()
    if len(lines) % 2: lines = lines[:-1]
    pairs = [(lines[i].strip(), lines[i+1].strip()) for i in range(0, len(lines), 2)]
    entities=[]; i=0; in_entities=False; unsupported=[]
    while i < len(pairs):
        code,value=pairs[i]
        if code=="2" and value.upper()=="ENTITIES": in_entities=True; i+=1; continue
        if in_entities and code=="0" and value.upper()=="ENDSEC": break
        if in_entities and code=="0":
            kind=value.upper(); j=i+1; chunk=[]
            while j<len(pairs) and pairs[j][0]!="0": chunk.append(pairs[j]); j+=1
            if kind in SUPPORTED_DXF:
                def vals(c): return [v for k,v in chunk if k==str(c)]
                def first(c, default=None):
                    v=vals(c); return v[0] if v else default
                ent={"type":kind}
                try:
                    if kind=="LINE": ent.update(start=[float(first(10,0)),float(first(20,0)),float(first(30,0))],end=[float(first(11,0)),float(first(21,0)),float(first(31,0))])
                    elif kind in ("CIRCLE","ARC"):
                        ent.update(center=[float(first(10,0)),float(first(20,0)),float(first(30,0))],radius=float(first(40,0)))
                        if kind=="ARC": ent.update(start_deg=float(first(50,0)),end_deg=float(first(51,0)))
                    elif kind=="POINT": ent["point"]=[float(first(10,0)),float(first(20,0)),float(first(30,0))]
                    else:
                        xs=vals(10); ys=vals(20); ent["vertices"]=[[float(x),float(y)] for x,y in zip(xs,ys)]; ent["closed"]=(int(first(70,0)) & 1)==1
                        if len(ent["vertices"])<2: raise ValueError("polyline has fewer than 2 vertices")
                    entities.append(ent)
                except (TypeError,ValueError) as e: unsupported.append({"entity":kind,"reason":str(e)})
            else: unsupported.append({"entity":kind,"reason":"entity type outside v4.1 DXF subset"})
            i=j; continue
        i+=1
    if not entities: return {"schema":"dartai.cad_import.v4_1","format":"DXF","status":"rejected_no_supported_geometry","entities":[],"unsupported":unsupported,"units":"unknown","operator_review_required":True}
    return {"schema":"dartai.cad_import.v4_1","format":"DXF","status":"geometry_extracted_review_required","entities":entities,"unsupported":unsupported,"units":"unknown","operator_review_required":True,"limitations":["DXF units are not inferred","bulges, splines, blocks, dimensions and constraints are not solved","all dimensions require operator confirmation"]}

def inspect_cad(path: str | Path) -> dict[str, Any]:
    p=Path(path); ext=p.suffix.lower()
    if ext==".dxf": return parse_dxf(p)
    if ext==".stl":
        data=p.read_bytes(); binary=False; triangles=0
        if len(data)>=84:
            n=struct.unpack_from('<I',data,80)[0]
            binary=(84+50*n)==len(data)
            if binary: triangles=n
        if not binary:
            try: triangles=sum(1 for line in data.decode('utf-8',errors='ignore').splitlines() if line.strip().lower().startswith('facet normal'))
            except Exception: pass
        return {"schema":"dartai.cad_import.v4_1","format":"STL","status":"mesh_detected_kernel_import_required","binary":binary,"triangle_count":triangles,"operator_review_required":True,"limitations":["STL is a tessellated mesh, not a dimensioned parametric solid","units and design intent are not encoded"]}
    if ext in (".step", ".stp"):
        raw=p.read_text(encoding='utf-8',errors='replace')
        return {"schema":"dartai.cad_import.v4_1","format":"STEP","status":"step_file_identified_kernel_import_required","entity_count":raw.count(');'),"operator_review_required":True,"limitations":["STEP geometry is not tessellated or measured by this intake adapter","requires validated CAD kernel bridge and topology checks"]}
    raise ValueError(f"Unsupported CAD extension: {ext}")

def main():
    import argparse
    ap=argparse.ArgumentParser(); ap.add_argument('file'); ap.add_argument('--output',required=True); a=ap.parse_args()
    result=inspect_cad(a.file); Path(a.output).write_text(json.dumps(result,indent=2),encoding='utf-8'); print(result['status'])
if __name__=='__main__': main()
