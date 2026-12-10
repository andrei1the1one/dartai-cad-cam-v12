#!/usr/bin/env python3
"""DartAi v3.2 profile-driven NC preview engine. Not a certified postprocessor."""
from __future__ import annotations
import json, math, re
from pathlib import Path
from typing import Any
AXES=("X","Y","Z","A","B","C","U","V","W")
CODE_RE=re.compile(r"^(?:G|M)\d{1,3}(?:\.\d+)?$",re.I)
class NcGenerationError(ValueError): pass

def fmt(v:float,decimals:int=3)->str:
    if not isinstance(v,(int,float)) or not math.isfinite(v): raise NcGenerationError("Valoare numerică invalidă sau ne-finită.")
    s=f"{float(v):.{decimals}f}".rstrip("0").rstrip(".")
    return "0" if s in ("","-0") else s

class NcProgramGeneratorV32:
    REQUIRED={"rapid","linear","spindle_cw","spindle_ccw","spindle_stop","coolant_on","coolant_off","program_end","arc_cw","arc_ccw","plane_xy","plane_xz","plane_yz","tool_comp_left","tool_comp_right","tool_comp_cancel","tool_length_on","tool_length_cancel","drill_cycle","peck_drill_cycle","cycle_cancel"}
    PLANE={"G17":("X","Y","I","J"),"G18":("X","Z","I","K"),"G19":("Y","Z","J","K")}
    def __init__(self,profile:dict[str,Any]): self.p=profile; self._validate_profile()
    @classmethod
    def from_file(cls,path:str|Path): return cls(json.loads(Path(path).read_text(encoding="utf-8")))
    def _validate_profile(self):
        p=self.p
        for k in ("profile_id","machine","controller","units","axes","code_map"):
            if k not in p: raise NcGenerationError(f"Profil incomplet: lipsește {k}.")
        if p["units"] not in ("mm","inch") or not isinstance(p["axes"],dict) or not p["axes"]: raise NcGenerationError("Unități sau axe invalide.")
        for a,s in p["axes"].items():
            if a not in AXES or not isinstance(s,dict) or not isinstance(s.get("enabled"),bool): raise NcGenerationError(f"Configurație invalidă pentru axa {a}.")
            if s["enabled"]:
                lo,hi=s.get("min"),s.get("max")
                if not isinstance(lo,(int,float)) or not isinstance(hi,(int,float)) or not math.isfinite(lo) or not math.isfinite(hi) or lo>=hi: raise NcGenerationError(f"Limite invalide pentru axa {a}.")
        missing=self.REQUIRED-set(p["code_map"])
        if missing: raise NcGenerationError("Lipsesc mapări G/M: "+", ".join(sorted(missing)))
        for name,code in p["code_map"].items():
            if not isinstance(code,str) or not CODE_RE.fullmatch(code.upper()): raise NcGenerationError(f"Cod invalid în maparea {name}: {code!r}.")
        if p.get("decimals",3) not in range(0,7): raise NcGenerationError("Precizie zecimală invalidă.")
    def _c(self,name):
        try: return self.p["code_map"][name].upper()
        except KeyError: raise NcGenerationError(f"Comanda {name} nu este mapată.")
    def _axis(self,a,v):
        a=a.upper()
        if a not in AXES or a not in self.p["axes"] or not self.p["axes"][a].get("enabled"): raise NcGenerationError(f"Axa {a} nu este activată în profil.")
        s=self.p["axes"][a]
        if not isinstance(v,(int,float)) or not math.isfinite(v): raise NcGenerationError(f"Valoare invalidă pentru {a}.")
        if v<s["min"] or v>s["max"]: raise NcGenerationError(f"Axa {a}={v} depășește limitele [{s['min']}, {s['max']}].")
        return f"{a}{fmt(v,self.p.get('decimals',3))}"
    def _coords(self,coords):
        if not isinstance(coords,dict) or not coords: raise NcGenerationError("Mișcarea nu are coordonate.")
        return " ".join(self._axis(a,v) for a,v in coords.items())
    def generate(self,job:dict[str,Any])->dict[str,Any]:
        if not re.fullmatch(r"\d{1,5}",str(job.get("program_number",""))): raise NcGenerationError("Numărul programului trebuie să conțină 1-5 cifre.")
        moves=job.get("moves")
        if not isinstance(moves,list) or not moves: raise NcGenerationError("Programul nu conține operații.")
        offset=job.get("work_offset","G54")
        if offset not in self.p.get("work_offsets",[]): raise NcGenerationError("Originea de lucru nu este permisă de profil.")
        dec=self.p.get("decimals",3); unit=self._c("units_mm" if self.p["units"]=="mm" else "units_inch")
        lines=["%",f"O{job['program_number']} (DARTAI V3.2 PREVIEW)",f"{unit} {self._c('absolute')} {self._c('plane_xy')} {self._c('feed_mode')} {self._c('cancel_comp')} {self._c('cycle_cancel')}",offset]
        tool=job.get("tool",1)
        if not isinstance(tool,int) or not 1<=tool<=999: raise NcGenerationError("Număr sculă invalid.")
        lines.append(f"T{tool:02d}")
        rpm=job.get("spindle_rpm",500)
        if not isinstance(rpm,(int,float)) or rpm<=0 or rpm>self.p.get("max_rpm",0): raise NcGenerationError("Turația lipsește sau depășește limita profilului.")
        lines.append(f"S{int(rpm)} {self._c('spindle_cw')}")
        if job.get("coolant",True): lines.append(self._c("coolant_on"))
        current={}
        for i,m in enumerate(moves,1):
            if not isinstance(m,dict): raise NcGenerationError(f"Operație invalidă la indexul {i}.")
            kind=m.get("type")
            if kind in ("rapid","linear"):
                coords=m.get("axes",{}); words=self._coords(coords)
                if kind=="rapid": lines.append(f"{self._c('rapid')} {words}")
                else:
                    f=m.get("feed")
                    if not isinstance(f,(int,float)) or f<=0 or f>self.p.get("max_feed",0): raise NcGenerationError(f"Avans invalid la operația {i}.")
                    lines.append(f"{self._c('linear')} {words} F{fmt(f,dec)}")
                current.update({a.upper():float(v) for a,v in coords.items()})
            elif kind=="arc":
                direction=m.get("direction"); plane=m.get("plane","G17").upper()
                if direction not in ("cw","ccw") or plane not in self.PLANE: raise NcGenerationError("Arc invalid: direcție sau plan neacceptat.")
                u,v,iu,iv=self.PLANE[plane]; end=m.get("axes",{}); center=m.get("center_offsets",{})
                if u not in end or v not in end or iu not in center or iv not in center: raise NcGenerationError(f"Arcul {plane} necesită coordonate {u}/{v} și offseturi {iu}/{iv}.")
                if u not in current or v not in current: raise NcGenerationError("Arcul necesită poziție inițială cunoscută în plan.")
                ru,rv=float(center[iu]),float(center[iv]); r0=math.hypot(ru,rv); r1=math.hypot(float(end[u])-current[u]-ru,float(end[v])-current[v]-rv); tol=float(self.p.get("arc_radius_tolerance",0.02))
                if r0<=0 or abs(r0-r1)>tol: raise NcGenerationError(f"Arc geometric invalid: diferență raze {abs(r0-r1):.4f} > toleranță {tol}.")
                f=m.get("feed")
                if not isinstance(f,(int,float)) or f<=0 or f>self.p.get("max_feed",0): raise NcGenerationError("Avans arc invalid.")
                plane_code=self._c({"G17":"plane_xy","G18":"plane_xz","G19":"plane_yz"}[plane]); lines.append(plane_code)
                lines.append(f"{self._c('arc_cw' if direction=='cw' else 'arc_ccw')} {self._coords(end)} {iu}{fmt(ru,dec)} {iv}{fmt(rv,dec)} F{fmt(f,dec)}")
                current.update({a.upper():float(vv) for a,vv in end.items()})
            elif kind in ("drill_cycle","peck_drill_cycle"):
                x,y,z,r,f=(m.get(k) for k in ("x","y","z","r","feed")); q=m.get("peck")
                vals=(x,0 if y is None else y,z,r,f)
                if not all(isinstance(v,(int,float)) and math.isfinite(v) for v in vals) or f<=0 or f>self.p.get("max_feed",0): raise NcGenerationError("Parametri invalizi pentru ciclul de găurire.")
                if kind=="peck_drill_cycle" and (not isinstance(q,(int,float)) or not math.isfinite(q) or q<=0): raise NcGenerationError("Adâncimea Q pentru găurire în pași trebuie să fie pozitivă.")
                words=[self._axis("X",x)]
                if self.p["axes"].get("Y",{}).get("enabled"): words.append(self._axis("Y",vals[1]))
                words += [self._axis("Z",z),f"R{self._axis('Z',r)[1:]}"]
                lines.append(self._c("plane_xy"))
                if kind=="peck_drill_cycle": words.append(f"Q{fmt(q,dec)}")
                words.append(f"F{fmt(f,dec)}")
                lines.append(f"{self._c('drill_cycle' if kind=='drill_cycle' else 'peck_drill_cycle')} {' '.join(words)}")
                lines.append(self._c("cycle_cancel")); current.update({"X":float(x),"Z":float(z)})
            elif kind=="tool_comp":
                side=m.get("side"); reg=m.get("register")
                if side not in ("left","right") or not isinstance(reg,int) or not 1<=reg<=999: raise NcGenerationError("Compensarea necesită side left/right și registru D valid.")
                lines.append(f"{self._c('tool_comp_left' if side=='left' else 'tool_comp_right')} D{reg}")
            elif kind=="tool_comp_cancel": lines.append(self._c("tool_comp_cancel"))
            elif kind=="tool_length":
                reg=m.get("register")
                if not isinstance(reg,int) or not 1<=reg<=999: raise NcGenerationError("Compensarea lungimii necesită registru H valid.")
                lines.append(f"{self._c('tool_length_on')} H{reg}")
            elif kind=="tool_length_cancel": lines.append(self._c("tool_length_cancel"))
            else: raise NcGenerationError(f"Tip operație neacceptat: {kind!r}.")
        if job.get("coolant",True): lines.append(self._c("coolant_off"))
        lines += [self._c("spindle_stop"),self._c("program_end"),"%"]
        qualified=bool(self.p.get("production_release",False) and self.p.get("qualification_evidence") and self.p.get("postprocessor_id"))
        return {"program":"\n".join(lines)+"\n","machine":self.p["machine"],"controller":self.p["controller"],"enabled_axes":[a for a,s in self.p["axes"].items() if s.get("enabled")],"status":"production_candidate" if qualified else "simulation_preview_only","production_export_allowed":qualified,"warnings":([] if qualified else ["PREVIEW NUMAI: profilul demonstrativ nu este calificat pentru producție.","Verifică geometria arcelor, ciclurile, codurile G/M, registrele, cinematica, sculele, prinderea și postprocesorul OEM pe utilajul exact."])}
