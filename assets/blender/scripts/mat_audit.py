"""UNSEALED PowerRoom kit UV and surface audit (#071). Read-only: kit .blend files are library-loaded, never saved.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup --python assets/blender/scripts/mat_audit.py
Writes assets/blender/materials/uv_audit_v071.json: per uploaded mesh (roblox_asset_manifest.json) its UV layout,
overlap, hidden area, hard-edge treatment, the estimated texel density of a unique bake, and the proposed delivery path.
"""

import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_bake as B  # noqa: E402
import mat_lib as M  # noqa: E402

FAMILIES = ["Junctionbox", "Transformer", "Switchgear", "Pilaster", "Cabletray", "Pipe", "Lamp"]
WALL = {"Kit_JunctionBox", "Kit_BreakerSurround", "Kit_CableTray_WallBracket", "Kit_Pilaster_16"}

# mesh -> (delivery, map set, mesh ID). "keep" = the uploaded mesh stays (tiling box UVs suit a MaterialVariant,
# subject to the MeshPart UV-scale test R-c in #072); "new" = UVs change, so a new private upload is needed.
PLAN = {
    "JunctionBox_Body": ("SurfaceAppearance TintMask", "bake JunctionBox_v071", "new"),
    "JunctionBox_Trim": ("SurfaceAppearance TintMask", "bake JunctionBox_v071", "new"),
    "JunctionBox_Labels": ("SurfaceAppearance", "L8 atlas: legends, load schedule", "new"),
    "JunctionBox_Warning": ("SurfaceAppearance", "L8 atlas: warning plate", "new"),
    "Transformer_Body": ("SurfaceAppearance TintMask", "bake Transformer (T1 and T2 share it)", "new"),
    "Transformer_Wear": ("MaterialVariant", "L6 dark rust on CorrodedMetal", "keep"),
    "Transformer_Face": ("SurfaceAppearance", "L8 atlas: nameplate", "new"),
    "Transformer_Porcelain": ("built-in SmoothPlastic", "none in the pilot", "keep"),
    "Switchgear_Body": ("SurfaceAppearance TintMask", "bake Switchgear (4 tints)", "new"),
    "Switchgear_Trim": ("SurfaceAppearance TintMask", "bake Switchgear trim (P2)", "new"),
    "Switchgear_Face": ("SurfaceAppearance", "L8 atlas: ID plates and dial", "new"),
    "BreakerSurround_Surround": ("built-in Metal", "none in the pilot (hazard stripes optional)", "keep"),
    "BreakerSurround_Label": ("SurfaceAppearance", "L8 atlas: MAIN BREAKER", "new"),
    "BreakerSurround_Hasp": ("MaterialVariant", "L7 bare steel", "keep"),
    "Pilaster_16_Shaft": ("MaterialVariant", "L1 formwork concrete", "keep"),
    "Pilaster_16_Band": ("MaterialVariant", "L2 painted band", "keep"),
    "Pilaster_16_Shoe": ("MaterialVariant", "L7 bare steel", "keep"),
    "Lamp_Cage_Housing": ("built-in Metal", "small bake deferred (P3)", "keep"),
    "Lamp_Cage_Lens": ("built-in Neon/Glass", "unchanged (emissive power state is code, deferred)", "keep"),
    "Lamp_Fluorescent_Housing": ("built-in Metal", "small bake deferred (P3)", "keep"),
    "Lamp_Fluorescent_Lens": ("built-in Neon/Glass", "unchanged", "keep"),
}
TILING_GALV = ("MaterialVariant", "L7 galvanised steel", "keep")
CABLES = ("built-in Rubber", "none", "keep")


def hard_edges(bm):
    """Hard edges (dihedral > 45 deg) by length, and how much of that length sits next to a narrow bevel face (< 0.1 studs)."""
    def narrow(f):
        a = f.calc_area()
        p = f.calc_perimeter()
        return p > 0 and 2 * a / p < 0.05  # inradius-like width proxy: width ~ 2A/P for thin strips

    total = bev = 0.0
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        ang = e.calc_face_angle(0.0)
        if ang > math.radians(45):
            ln = e.calc_length()
            total += ln
            bev += ln if any(narrow(f) for f in e.link_faces) else 0.0
    return round(total, 2), round(bev / total, 3) if total else None


def box_overlap(bm, uv, res=128):
    """Fraction of the UV area covered more than once (world-scale box UVs overlap by design)."""
    tris = []
    for f in bm.faces:
        pts = [lp[uv].uv.copy() for lp in f.loops]
        tris += [(pts[0], pts[k], pts[k + 1]) for k in range(1, len(pts) - 1)]
    lo = np.min([[p.x, p.y] for t in tris for p in t], 0)
    hi = np.max([[p.x, p.y] for t in tris for p in t], 0)
    span = max(hi - lo) + 1e-6
    norm = [tuple(((p.x - lo[0]) / span, (p.y - lo[1]) / span) for p in t) for t in tris]
    count, _ = B.raster(norm, res)
    cov = (count > 0).sum()
    return round(float((count > 1).sum() / max(cov, 1)), 3), [round(float(v), 2) for v in lo], [round(float(v), 2) for v in hi]


def main():
    man = json.load(open(os.path.join(M.ROOT, "assets", "blender", "kit", "roblox_asset_manifest.json")))
    uploaded = {f"{a.replace('Kit_', '')}_{m}": v["mesh_id"] for a, d in man["assets"].items() for m, v in d["meshes"].items()}
    rows = {}
    for fam in FAMILIES:
        with bpy.data.libraries.load(os.path.join(B.KIT, f"Kit_{fam}.blend"), link=False) as (src, dst):
            dst.collections = [c for c in src.collections if c.startswith("Kit_")]
        for col in dst.collections:
            col.hide_viewport = False
            bpy.context.scene.collection.children.link(col)
            objs = [o for o in col.objects if o.type == "MESH"]
            trees = B.asset_trees(objs)
            mount = "wall" if col.name in WALL else "floor"
            for o in objs:
                key = o.name.replace("Kit_", "")
                if key not in uploaded:
                    continue
                bm = bmesh.new()
                bm.from_mesh(o.data)
                bm.normal_update()
                uv = bm.loops.layers.uv.active
                area = sum(f.calc_area() for f in bm.faces)
                hid = B.hidden_faces(bm, mount, trees)
                hidden = sum(f.calc_area() for f in bm.faces if f.index in hid)
                ov, lo, hi = box_overlap(bm, uv)
                hl, bevf = hard_edges(bm)
                vis = max(area - hidden, 1e-6)
                est = {s: round(s * math.sqrt(0.62 / vis), 1) for s in (512, 1024)}  # 62 % packing measured on JunctionBox
                plan = PLAN.get(key) or (CABLES if key.endswith("_Cables") else TILING_GALV)
                rows[key] = {"mesh_id": uploaded[key], "tris": sum(len(f.verts) - 2 for f in bm.faces), "uv_layers": len(o.data.uv_layers),
                             "uv_range": [lo, hi], "box_uv_overlap_frac": ov, "area_studs2": round(area, 2),
                             "hidden_frac": round(hidden / area, 3), "hard_edge_len": hl, "hard_edge_bevelled_frac": bevf,
                             "unique_bake_px_per_stud_est": est, "suitable_for_unique_bake_as_is": ov == 0 and lo[0] >= 0 and hi[0] <= 1,
                             "delivery": plan[0], "maps": plan[1], "mesh_id_after": plan[2]}
                bm.free()
    keep = [k for k, v in rows.items() if v["mesh_id_after"] == "keep"]
    new = [k for k, v in rows.items() if v["mesh_id_after"] == "new"]
    out = {"source": "assets/blender/kit/Kit_<Family>.blend (library load, unchanged); 31 uploaded meshes",
           "summary": {"meshes": len(rows), "keep_mesh_id": len(keep), "new_upload": len(new), "new": new,
                       "any_unique_layout_as_is": any(v["suitable_for_unique_bake_as_is"] for v in rows.values())},
           "meshes": rows}
    M.write_json(os.path.join(M.ROOT, "assets", "blender", "materials", "uv_audit_v071.json"), out)
    print("AUDIT", json.dumps(out["summary"]))
    for k, v in rows.items():
        print("AUDIT", k, v["tris"], "ov", v["box_uv_overlap_frac"], "hid", v["hidden_frac"], "bev", v["hard_edge_bevelled_frac"],
              "est", v["unique_bake_px_per_stud_est"], v["mesh_id_after"])


if __name__ == "__main__":
    main()
