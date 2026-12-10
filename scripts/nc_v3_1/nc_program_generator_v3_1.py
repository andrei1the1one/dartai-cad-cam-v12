#!/usr/bin/env python3
"""DartAi NC generator v3.1: profile-driven ISO-style NC preview.

This is a constrained demonstrator, not a universal postprocessor. It emits
only explicitly mapped codes and enabled axes from a machine profile.
"""
from __future__ import annotations
import json, math, re
from pathlib import Path
from typing import Any

AXES = ("X", "Y", "Z", "A", "B", "C", "U", "V", "W")
NUM = re.compile(r"^[+-]?(?:\d+(?:\.\d*)?|\.\d+)$")

class NcGenerationError(ValueError):
    pass

def _fmt(value: float, decimals: int = 3) -> str:
    if not math.isfinite(value):
        raise NcGenerationError("Coordonata/parametrul nu este finit.")
    s = f"{value:.{decimals}f}".rstrip("0").rstrip(".")
    return s if s not in ("", "-0") else "0"

class NcProgramGeneratorV31:
    REQUIRED_CODES = {"rapid", "linear", "spindle_cw", "spindle_ccw", "spindle_stop", "coolant_on", "coolant_off", "program_end"}

    def __init__(self, profile: dict[str, Any]):
        self.p = profile
        self._validate_profile()

    @classmethod
    def from_file(cls, path: str | Path):
        return cls(json.loads(Path(path).read_text(encoding="utf-8")))

    def _validate_profile(self):
        p = self.p
        for key in ("profile_id", "machine", "controller", "units", "axes", "code_map"):
            if key not in p: raise NcGenerationError(f"Profil incomplet: lipsește {key}.")
        if p["units"] not in ("mm", "inch"): raise NcGenerationError("Unități neacceptate.")
        if not isinstance(p["axes"], dict) or not p["axes"]: raise NcGenerationError("Profilul nu declară axe.")
        for axis, spec in p["axes"].items():
            if axis not in AXES: raise NcGenerationError(f"Axă necunoscută: {axis}.")
            if not isinstance(spec, dict) or not isinstance(spec.get("enabled"), bool): raise NcGenerationError(f"Configurație invalidă pentru axa {axis}.")
            if spec["enabled"]:
                lo, hi = spec.get("min"), spec.get("max")
                if not isinstance(lo, (int,float)) or not isinstance(hi, (int,float)) or lo >= hi:
                    raise NcGenerationError(f"Limite invalide pentru axa {axis}.")
        cmap = p["code_map"]
        missing = self.REQUIRED_CODES - set(cmap)
        if missing: raise NcGenerationError("Lipsesc mapări G/M: " + ", ".join(sorted(missing)))
        for name, code in cmap.items():
            if not isinstance(code, str) or not re.fullmatch(r"(?:G|M)\d{1,3}", code.upper()):
                raise NcGenerationError(f"Cod invalid în maparea {name}: {code!r}.")

    def _code(self, name: str) -> str:
        try: return self.p["code_map"][name].upper()
        except KeyError: raise NcGenerationError(f"Comanda {name} nu este mapată pentru acest controler.")

    def _axis_words(self, coords: dict[str, float]) -> str:
        words=[]
        for axis, value in coords.items():
            axis=axis.upper()
            if axis not in AXES or axis not in self.p["axes"] or not self.p["axes"][axis].get("enabled"):
                raise NcGenerationError(f"Axa {axis} nu este activată în profilul mașinii.")
            if not isinstance(value, (int,float)) or not math.isfinite(value):
                raise NcGenerationError(f"Valoare invalidă pentru {axis}.")
            spec=self.p["axes"][axis]
            if value < spec["min"] or value > spec["max"]:
                raise NcGenerationError(f"Axa {axis}={value} depășește limitele profilului [{spec['min']}, {spec['max']}].")
            words.append(f"{axis}{_fmt(float(value), self.p.get('decimals',3))}")
        return " ".join(words)

    def generate(self, job: dict[str, Any]) -> dict[str, Any]:
        if not re.fullmatch(r"\d{1,5}", str(job.get("program_number", ""))):
            raise NcGenerationError("Numărul programului trebuie să conțină 1-5 cifre.")
        moves=job.get("moves")
        if not isinstance(moves,list) or not moves: raise NcGenerationError("Programul nu conține mișcări.")
        lines=["%", f"O{job['program_number']} ({job.get('comment','DARTAI NC PREVIEW')})", self._code("units_mm" if self.p["units"]=="mm" else "units_inch"), self._code("absolute"), self._code("plane"), self._code("feed_mode"), self._code("cancel_comp"), self._code("cancel_cycle")]
        if job.get("work_offset", "G54") not in self.p.get("work_offsets", []):
            raise NcGenerationError("Originea de lucru nu este permisă de profil.")
        lines.append(job.get("work_offset", "G54"))
        if "tool" in job:
            tool=job["tool"]
            if not isinstance(tool,int) or tool<1 or tool>999: raise NcGenerationError("Număr sculă invalid.")
            lines.append(f"T{tool:02d}")
        spindle=job.get("spindle_rpm")
        if spindle is not None:
            if not isinstance(spindle,(int,float)) or spindle<=0 or spindle>self.p.get("max_rpm",0):
                raise NcGenerationError("Turația lipsește sau depășește limita declarată în profil.")
            lines.append(f"S{int(spindle)} {self._code('spindle_cw')}")
        if job.get("coolant",False): lines.append(self._code("coolant_on"))
        for i, move in enumerate(moves,1):
            if not isinstance(move,dict): raise NcGenerationError(f"Mișcare invalidă la indexul {i}.")
            kind=move.get("type")
            if kind not in ("rapid","linear"): raise NcGenerationError(f"Tip mișcare neacceptat: {kind!r}.")
            coords=move.get("axes",{})
            if not isinstance(coords,dict) or not coords: raise NcGenerationError(f"Mișcarea {i} nu are coordonate.")
            words=self._axis_words(coords)
            if kind=="rapid": lines.append(f"{self._code('rapid')} {words}")
            else:
                feed=move.get("feed")
                if not isinstance(feed,(int,float)) or feed<=0 or feed>self.p.get("max_feed",0):
                    raise NcGenerationError(f"Avans invalid la mișcarea {i}.")
                lines.append(f"{self._code('linear')} {words} F{_fmt(float(feed))}")
        if job.get("coolant",False): lines.append(self._code("coolant_off"))
        lines += [self._code("spindle_stop"), self._code("program_end"), "%"]
        qualified=bool(self.p.get("production_release",False) and self.p.get("qualification_evidence"))
        return {"program": "\n".join(lines)+"\n", "machine":self.p["machine"], "controller":self.p["controller"], "enabled_axes":[a for a,s in self.p["axes"].items() if s.get("enabled")], "status":"production_candidate" if qualified else "simulation_preview_only", "production_export_allowed":qualified, "warnings":([] if qualified else ["Profil demonstrativ/necalificat: programul este doar PREVIEW. Nu îl executa pe utilaj.","Verifică manual codurile G/M, limitele, sculele, originea, prinderea și simularea pe utilajul exact."])}
