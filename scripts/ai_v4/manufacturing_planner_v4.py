#!/usr/bin/env python3
"""DartAi v4 deterministic, evidence-aware manufacturing process planner.

Produces a reviewable operation proposal, never machine-ready NC or cutting data.
"""
from __future__ import annotations
from dataclasses import dataclass, asdict
from typing import Any
import json

SCHEMA = "dartai.manufacturing_plan.v4"

FEATURE_RULES: dict[str, tuple[tuple[str, str, str], ...]] = {
    "turned_od": (("facing", "turning", "CNMG/DNMG roughing or finishing insert"),),
    "turned_id": (("spot_or_bore_pilot_review", "turning", "boring bar matched to bore geometry"),),
    "external_thread": (("threading", "turning", "threading insert matching pitch/profile"),),
    "internal_thread": (("internal_threading", "turning", "internal threading tool matched to pitch"),),
    "groove": (("grooving", "turning", "grooving insert matched to width/depth"),),
    "milled_pocket": (("pocket_milling", "milling", "end mill matched to pocket geometry"),),
    "drilled_hole": (("drilling", "drilling", "drill matched to diameter/depth/material"),),
    "contour_2d": (("contour_milling", "milling", "end mill matched to contour"),),
    "laser_profile": (("profile_cutting", "laser", "OEM-approved laser process/nozzle"),),
    "wire_edm_profile": (("wire_cutting", "wire_edm", "wire/electrode and OEM process setup"),),
    "additive_geometry": (("layer_build", "additive", "qualified material/process profile"),),
}

@dataclass
class Operation:
    sequence: int
    feature_id: str
    operation: str
    technology: str
    tool_requirement: str
    tool_match: str
    status: str
    rationale: str


def plan_job(job: dict[str, Any]) -> dict[str, Any]:
    errors: list[str] = []
    missing: list[str] = []
    warnings: list[str] = []
    operations: list[Operation] = []
    material = job.get("material") or {}
    machine = job.get("machine") or {}
    features = job.get("features") or []
    tools = job.get("tools") or []

    if not isinstance(material, dict) or not material.get("id"):
        missing.append("material.id")
    if not material.get("grade_confirmed", False):
        missing.append("material.grade_confirmed")
    if not isinstance(machine, dict) or not machine.get("id"):
        missing.append("machine.id")
    if not machine.get("controller"):
        missing.append("machine.controller")
    if not machine.get("configuration_confirmed", False):
        missing.append("machine.configuration_confirmed")
    if not isinstance(features, list) or not features:
        missing.append("features")
        features = []
    if not isinstance(tools, list):
        errors.append("tools trebuie să fie o listă.")
        tools = []

    supported = set(machine.get("supported_processes", [])) if isinstance(machine, dict) else set()
    known_axes = set(machine.get("verified_axes", [])) if isinstance(machine, dict) else set()
    if machine.get("requested_axes"):
        for axis in machine["requested_axes"]:
            if axis not in known_axes:
                errors.append(f"Axa {axis} solicitată nu este confirmată în profilul exact al utilajului.")

    for idx, feature in enumerate(features, 1):
        if not isinstance(feature, dict) or not feature.get("type"):
            errors.append(f"Caracteristica {idx} nu are type valid.")
            continue
        feature_type = feature["type"]
        rules = FEATURE_RULES.get(feature_type)
        if not rules:
            errors.append(f"Caracteristică necunoscută: {feature_type}.")
            continue
        for operation, technology, requirement in rules:
            if technology not in supported:
                errors.append(f"Utilajul selectat nu declară tehnologia necesară: {technology} ({feature_type}).")
                status = "blocked_machine_capability"
                match = "none"
            else:
                candidates = [t for t in tools if isinstance(t, dict) and t.get("process") == technology]
                verified = [t for t in candidates if t.get("verified", False) and t.get("machine_id") == machine.get("id")]
                if verified:
                    status, match = "candidate_tool_verified_for_machine", str(verified[0].get("id"))
                elif candidates:
                    status, match = "tool_candidate_requires_engineer_verification", str(candidates[0].get("id"))
                    warnings.append(f"Scula {match} nu este calificată pentru utilajul selectat.")
                else:
                    status, match = "tool_missing", "none"
                    missing.append(f"tool_for:{feature_type}")
            operations.append(Operation(len(operations) + 1, str(feature.get("id", f"feature_{idx}")), operation,
                                        technology, requirement, match, status,
                                        "Operație propusă pe baza tipului caracteristicii; confirmă geometria, toleranțele și prinderea."))

    if not material.get("datasheet_verified", False):
        warnings.append("Fișa tehnică a materialului nu este verificată; nu se propun parametri de așchiere.")
    if not machine.get("oem_evidence_attached", False):
        warnings.append("Lipsesc dovezile OEM pentru configurația exactă a utilajului.")
    if not job.get("drawing_approved", False):
        missing.append("drawing_approved")
    if not job.get("workholding_confirmed", False):
        missing.append("workholding_confirmed")

    blocked = bool(errors or missing or any(o.status == "blocked_machine_capability" for o in operations))
    return {
        "schema": SCHEMA,
        "status": "blocked_pending_inputs" if blocked else "engineering_review_required",
        "source_job_id": job.get("job_id"),
        "operations": [asdict(o) for o in operations],
        "missing_inputs": sorted(set(missing)),
        "blocking_errors": errors,
        "warnings": sorted(set(warnings)),
        "process_parameters": None,
        "nc_generation_allowed": False,
        "production_release_allowed": False,
        "required_reviews": ["desen și toleranțe", "material/grad și stare", "utilaj/controler/opțiuni OEM",
                             "prindere și origine", "scule și ansambluri", "simulare independentă", "dry-run controlat"],
        "decision": "human_engineering_review_required",
    }


def main() -> None:
    import argparse
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("job", help="JSON job input")
    p.add_argument("--output", required=True)
    a = p.parse_args()
    with open(a.job, encoding="utf-8") as f:
        job = json.load(f)
    result = plan_job(job)
    with open(a.output, "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    print(result["status"])

if __name__ == "__main__":
    main()
