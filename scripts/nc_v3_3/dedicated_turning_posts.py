#!/usr/bin/env python3
"""DartAi v3.3 dedicated turning postprocessor preview contracts.

These adapters deliberately emit only the explicitly configured subset.
They are not OEM-qualified and never authorize production NC release.
"""
from __future__ import annotations
from dataclasses import dataclass
import json, math, re
from pathlib import Path
from typing import Any

class PostError(ValueError):
    pass

@dataclass(frozen=True)
class AxisSpec:
    enabled: bool
    minimum: float | None
    maximum: float | None

class DedicatedTurningPost:
    MACHINE_ID = "abstract"
    REQUIRED_CODES = ("rapid", "linear", "spindle_cw", "spindle_stop", "coolant_on", "coolant_off", "program_end")
    ALLOWED_AXES = frozenset({"X", "Y", "Z", "C"})

    def __init__(self, profile: dict[str, Any]):
        self.profile = profile
        self._validate_profile()

    @classmethod
    def from_file(cls, path: str | Path):
        return cls(json.loads(Path(path).read_text(encoding="utf-8")))

    def _validate_profile(self):
        p = self.profile
        for key in ("profile_id", "machine_id", "machine", "controller", "units", "axes", "code_map", "qualification", "startup_blocks"):
            if key not in p: raise PostError(f"Profil incomplet: {key}")
        if p["machine_id"] != self.MACHINE_ID: raise PostError("Profilul aparține altui utilaj; refuz generarea.")
        if p["units"] not in ("mm", "inch"): raise PostError("Unități neacceptate.")
        if not isinstance(p["axes"], dict): raise PostError("Secțiunea axes trebuie să fie obiect.")
        for axis, spec in p["axes"].items():
            if axis not in self.ALLOWED_AXES or not isinstance(spec, dict): raise PostError(f"Definiție axă invalidă: {axis}")
            if spec.get("enabled"):
                lo, hi = spec.get("min"), spec.get("max")
                if not isinstance(lo,(int,float)) or not isinstance(hi,(int,float)) or not math.isfinite(lo) or not math.isfinite(hi) or lo >= hi:
                    raise PostError(f"Limitele axei {axis} nu sunt confirmate.")
        missing = set(self.REQUIRED_CODES) - set(p["code_map"])
        if missing: raise PostError("Mapări lipsă: " + ", ".join(sorted(missing)))
        for name, code in p["code_map"].items():
            if not isinstance(code,str) or not re.fullmatch(r"(?:G|M)\d{1,3}",code.upper()): raise PostError(f"Cod invalid pentru {name}: {code!r}")
        if p["qualification"].get("production_release") is not False:
            raise PostError("Postprocesorul v3.3 este strict preview; production_release trebuie false.")

    @staticmethod
    def _fmt(value: float) -> str:
        if not isinstance(value,(int,float)) or not math.isfinite(value): raise PostError("Valoare numerică nevalidă sau ne-finită.")
        return f"{value:.3f}".rstrip("0").rstrip(".") or "0"

    def _axis_words(self, axes: dict[str,float]) -> str:
        if not isinstance(axes,dict) or not axes: raise PostError("Mișcarea nu conține axe.")
        words=[]
        for raw_axis,value in axes.items():
            axis=str(raw_axis).upper()
            if axis not in self.ALLOWED_AXES: raise PostError(f"Axa {axis} nu este declarată în acest postprocesor v3.3.")
            if axis == "C": raise PostError("Axa C necesită operație de indexare și mapare OEM dedicată; interpolarea generică este blocată.")
            spec=self.profile["axes"].get(axis)
            if not spec or not spec.get("enabled"): raise PostError(f"Axa {axis} este dezactivată/necalificată în profil.")
            if not isinstance(value,(int,float)) or not math.isfinite(value): raise PostError(f"Valoare invalidă pentru axa {axis}.")
            if value < spec["min"] or value > spec["max"]: raise PostError(f"Axa {axis}={value} depășește limitele profilului.")
            words.append(f"{axis}{self._fmt(float(value))}")
        return " ".join(words)

    def generate_preview(self, job: dict[str,Any]) -> dict[str,Any]:
        if not re.fullmatch(r"\d{1,5}",str(job.get("program_number",""))): raise PostError("Numărul programului trebuie să conțină 1-5 cifre.")
        moves=job.get("moves")
        if not isinstance(moves,list) or not moves: raise PostError("Programul nu conține mișcări.")
        offset=job.get("work_offset","G54")
        if offset not in self.profile.get("work_offsets",[]): raise PostError("Origine de lucru nepermisă de profil.")
        lines=["%",f"O{job['program_number']} (DARTAI V3.3 PREVIEW - {self.profile['machine']})"]
        lines.extend(self.profile["startup_blocks"]); lines.append(offset)
        tool=job.get("tool",1); offset_no=job.get("tool_offset",tool)
        if not isinstance(tool,int) or not isinstance(offset_no,int) or not (1<=tool<=99 and 1<=offset_no<=99): raise PostError("Număr sculă/corecție invalid.")
        lines.append(f"T{tool:02d}{offset_no:02d}")
        rpm=job.get("spindle_rpm")
        if not isinstance(rpm,(int,float)) or not math.isfinite(rpm) or rpm<=0 or rpm>self.profile["max_rpm"]: raise PostError("Turație invalidă sau peste limita profilului.")
        lines.append(f"S{int(rpm)} {self.profile['code_map']['spindle_cw']}")
        if job.get("coolant",False): lines.append(self.profile["code_map"]["coolant_on"])
        for i,move in enumerate(moves,1):
            if not isinstance(move,dict) or move.get("type") not in ("rapid","linear"): raise PostError(f"Tip de mișcare neacceptat la indexul {i}.")
            words=self._axis_words(move.get("axes"))
            if move["type"]=="rapid": lines.append(f"{self.profile['code_map']['rapid']} {words}")
            else:
                feed=move.get("feed")
                if not isinstance(feed,(int,float)) or not math.isfinite(feed) or feed<=0 or feed>self.profile["max_feed"]: raise PostError(f"Avans invalid la mișcarea {i}.")
                lines.append(f"{self.profile['code_map']['linear']} {words} F{self._fmt(float(feed))}")
        if job.get("coolant",False): lines.append(self.profile["code_map"]["coolant_off"])
        lines.extend([self.profile["code_map"]["spindle_stop"],self.profile["code_map"]["program_end"],"%"])
        return {"program":"\n".join(lines)+"\n","machine":self.profile["machine"],"controller":self.profile["controller"],
            "enabled_axes":[a for a,s in self.profile["axes"].items() if s.get("enabled")],"status":"simulation_preview_only",
            "production_export_allowed":False,"qualification":self.profile["qualification"],
            "warnings":["PREVIEW ONLY: profilul v3.3 nu este calificat OEM.",
                "Y este blocată până la confirmarea curselor și semnelor axei. C, sculele antrenate și codurile M specifice rămân blocate până la mapare OEM.",
                "Nu executa programul pe CNC; verifică manualul OEM, simularea independentă și dry-run-ul controlat."]}

class HaasDs30yV33Post(DedicatedTurningPost):
    MACHINE_ID="haas_ds30y"

class VictorVturnA26yV33Post(DedicatedTurningPost):
    MACHINE_ID="victor_vturn_a26y"
