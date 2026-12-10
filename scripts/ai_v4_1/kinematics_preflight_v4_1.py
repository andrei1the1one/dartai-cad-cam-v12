#!/usr/bin/env python3
"""Declared-axis/travel and conservative AABB screening. Not a machine simulator."""
from __future__ import annotations
from typing import Any
import json

AXES={"X","Y","Z","A","B","C"}
def validate_kinematics(machine: dict[str,Any], moves: list[dict[str,Any]]) -> dict[str,Any]:
    errors=[]; warnings=[]; declared={str(a).upper() for a in machine.get('verified_axes',[])}
    limits=machine.get('axis_limits',{}) or {}; state={a:0.0 for a in AXES}; checked=0
    for axis in declared:
        if axis not in AXES: errors.append(f"Unknown axis declaration: {axis}")
    for i,move in enumerate(moves,1):
        if not isinstance(move,dict): errors.append(f"Move {i}: invalid record"); continue
        for raw,value in move.items():
            axis=str(raw).upper()
            if axis not in AXES: continue
            if axis not in declared: errors.append(f"Move {i}: axis {axis} is not verified for this exact machine profile"); continue
            try: v=float(value)
            except (TypeError,ValueError): errors.append(f"Move {i}: invalid {axis} coordinate"); continue
            lim=limits.get(axis)
            if not isinstance(lim,dict) or 'min' not in lim or 'max' not in lim:
                warnings.append(f"Axis {axis}: travel limits missing; range cannot be checked")
            elif v<float(lim['min']) or v>float(lim['max']): errors.append(f"Move {i}: {axis}={v} outside declared travel [{lim['min']},{lim['max']}]")
            state[axis]=v; checked+=1
    return {"schema":"dartai.kinematics_preflight.v4_1","status":"blocked" if errors else "review_required","checked_coordinates":checked,"final_position":{a:state[a] for a in sorted(declared) if a in AXES},"blocking_errors":errors,"warnings":sorted(set(warnings)),"simulation_performed":False,"nc_generation_allowed":False}

def aabb_overlap(a: dict[str,float], b: dict[str,float]) -> bool:
    return all(float(a[f'{k}_min']) <= float(b[f'{k}_max']) and float(a[f'{k}_max']) >= float(b[f'{k}_min']) for k in ('x','y','z'))

def collision_screen(tool: dict[str,Any], stock: dict[str,Any]) -> dict[str,Any]:
    required=[f'{a}_{s}' for a in ('x','y','z') for s in ('min','max')]
    for label,obj in [('tool',tool),('stock',stock)]:
        if any(k not in obj for k in required): return {"status":"blocked_missing_envelope","blocking_errors":[f"{label} envelope incomplete"],"collision_free":False,"nc_generation_allowed":False}
        for a in ('x','y','z'):
            if float(obj[f'{a}_min'])>float(obj[f'{a}_max']): return {"status":"blocked_invalid_envelope","blocking_errors":[f"{label} {a} bounds reversed"],"collision_free":False,"nc_generation_allowed":False}
    hit=aabb_overlap(tool,stock)
    return {"status":"potential_interference" if hit else "no_aabb_overlap_detected","collision_free":False if hit else None,"aabb_overlap":hit,"limitations":["AABB screening only; not swept-volume simulation","holders, fixtures, turrets, spindle, work offsets and machine structure are not modeled"],"nc_generation_allowed":False}
