"""#075B gate: rebuilds every new map and mesh and requires identical output; checks memory, camera depth and sign sightlines.

  blender -b --factory-startup --python assets/blender/scripts/corridor_validate.py
Writes assets/blender/kit/validation_corridors_075B.json. Map checks (integrity, OpenGL, seams) run inside the builders.
"""

import glob
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import corridor_build as C  # noqa: E402
import kit_lib as K  # noqa: E402
import mat_field  # noqa: E402
import mat_lib as M  # noqa: E402
import mat_tile  # noqa: E402
import mat_validate as V  # noqa: E402

SETS = ("L1D_DampConcrete", "L9_AgedSteamPipe", "L10_FieldAtlas")


def state():
    maps = {os.path.basename(p): M.sha256(p) for s in SETS for p in sorted(glob.glob(os.path.join(M.LIB, s, "*.png")))}
    fbx = {}
    for p in sorted(glob.glob(os.path.join(C.OUT, "*.fbx"))):
        fbx[os.path.basename(p)] = {n: V.content_hash(f) for n, f in sorted(V.fbx_meshes(p).items())}
    return maps, fbx


def sign_visible(sign_z, width, eye_x, eye_z=-14.0):
    """Share of a west-wall (x -6) sign seen from the lift past the 1-deep pilasters at z -20, -28 .. -60 (1.2 wide)."""
    seen = 0
    for i in range(101):
        z = sign_z + width * (i / 100 - 0.5)
        ok = True
        for pz in range(-20, -61, -8):
            for edge in (pz + 0.6, pz - 0.6):  # the ray's x at each pilaster corner must be inside the corridor (x > -5)
                if z < edge < eye_z and eye_x + (-6 - eye_x) * (edge - eye_z) / (z - eye_z) < -5:
                    ok = False
        seen += ok
    return round(seen / 101, 2)


def main():
    before = state()
    for s in SETS[:2]:
        mat_tile.build(s)
    mat_field.main()
    C.main()
    after = state()
    stats = json.load(open(os.path.join(C.KIT, "stats_corridors_075B.json")))
    reps = {s: json.load(open(os.path.join(M.LIB, s, "report.json"))) for s in SETS}
    mb = {s: round(r["gpu_bytes_est"]["compressed"] / 2 ** 20, 2) for s, r in reps.items()}
    raw = round(sum(r["gpu_bytes_est"]["uncompressed_rgba8"] for r in reps.values()) / 2 ** 20, 1)
    parts = {p["name"]: p for a in stats["assets"] for p in a["parts"]}
    depth = {n: round(p["size_rbx"][2] / 2 - p["centre_rbx"][2], 3) for n, p in parts.items() if n.startswith(("OpenCabinet", "GaugeBoard"))}
    signs = {f"eye x {x}": {"mockup sign (z -32, 5.6 wide)": sign_visible(-32, 5.6, x), "new sign + arrow (z -33.4, 3.9 wide)": sign_visible(-33.4, 3.9, x)} for x in (-3, 0, 3)}
    fails = list(stats["fails"]) + [f for r in reps.values() for f in r["fails"]]
    fails += ["maps not reproducible"] if before[0] != after[0] else []
    fails += ["FBX content not reproducible"] if before[1] != after[1] else []
    fails += ["texture memory over 8 MB"] if sum(mb.values()) > 8 else []
    fails += [f"{n} deeper than the 1.0 collider + 0.19" for n, d in depth.items() if n.startswith("OpenCabinet") and d > 1.19]
    fails += ["gauge face deeper than 0.19"] if depth["GaugeBoard_Face"] > 0.19 else []
    out = {"texture_MB_est": mb, "texture_MB_est_total": round(sum(mb.values()), 2), "texture_MB_if_uncompressed": raw, "front_depth_from_wall": depth,
           "sign_visible_from_lift": signs, "tris": {a["asset"]: a["tris"] for a in stats["assets"]}, "map_sha256": after[0], "fbx_content_sha256": after[1],
           "fbx_sha256": {os.path.basename(p): M.sha256(p) for p in sorted(glob.glob(os.path.join(C.OUT, "*.fbx")))}, "fails": fails}
    K.write_json(os.path.join(C.KIT, "validation_corridors_075B.json"), out)
    print("V075B", {k: out[k] for k in ("texture_MB_est", "texture_MB_est_total", "texture_MB_if_uncompressed", "front_depth_from_wall", "sign_visible_from_lift", "tris", "fails")})


if __name__ == "__main__":
    main()
