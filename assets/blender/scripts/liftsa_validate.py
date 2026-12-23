"""#076B gate: rebuilds every mesh and requires identical FBX content; checks openings, camera depth, lever and screen visibility.

  blender -b --factory-startup --python assets/blender/scripts/liftsa_validate.py
Writes assets/blender/kit/validation_liftsa_076.json and upload_inventory_076B.json (proposal, nothing uploaded).
All checks are offline geometry; they do not replace the engine camera, prompt and two-client tests.
"""

import glob
import json
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402
import liftsa_build as L  # noqa: E402
import mat_lib as M  # noqa: E402
import mat_validate as V  # noqa: E402

# colliders read from the place (centre, size): only those the new meshes dress. Walls are the planes of ROOM.
COLLIDERS = [((x, -92, z), (.8, 16, .8)) for x, z in ((-9.6, 2.4), (9.6, 2.4), (-9.6, 21.6), (9.6, 21.6), (-6.3, 2.4), (6.3, 2.4), (-9.6, 12), (9.6, 12), (0, 21.6))]
COLLIDERS += [((s * 9.6, y, 12), (.3, h, 19.2)) for s in (-1, 1) for y, h in ((-98.25, 3.5), (-93, .3), (-89, .3))]
COLLIDERS += [((0, y, 21.6), (19.2, h, .3)) for y, h in ((-98.25, 3.5), (-93, .3), (-89, .3))]
COLLIDERS += [((s * 7.95, y, 2.4), (3.3, h, .3)) for s in (-1, 1) for y, h in ((-98.25, 3.5), (-93, .3), (-89, .3))]
COLLIDERS += [((-8.2, -95.5, 3.1), (1.2, 1.8, .8)), ((-9.5, -98.5, -11), (4.08, 3, 3.1)), ((-9.5, -95.8, -11), (3.07, 2.4, 2.68)), ((9.6, -98, -10.5), (3, 4, 2.6)),
              ((9.8, -98.8, -6), (2.46, 2.4, 2.46)), ((16.4, -98, -128), (1.5, 4, 3)), ((14, -98.25, -133.7), (8, 3.5, .6)), ((14, -94, -133.7), (8, 5, .2)),
              ((10.3, -98.25, -131.7), (.6, 3.5, 4)), ((10.3, -94, -133.7), (.4, 5, .4)), ((16.9, -98.5, -132), (2, 3, 2.6)), ((0, -89.6, -110), (10, .8, 1))]
COLLIDERS += [((-17.3, -96.75, z), (1.4, 6.5, 1.8)) for z in (-125, -126.9, -128.8, -130.7, -132.6)] + [((s * 4.6, -95, -110), (.8, 10, 1)) for s in (-1, 1)]
COLLIDERS += [((0, -101, z), (40, 2, d)) for z, d in ((5, 40), (-125, 52))]  # floors
COLLIDERS += [((0, -62, -1), (28, 44, 2)), ((0, -70, 25), (28, 60, 2)), ((-19, -93, -129), (2, 14, 14))] + [((s * 13, -70, 11), (2, 60, 26)) for s in (-1, 1)]
# walkable volumes no placed bounding box may enter: (min, max)
CLEAR = {"corridor doorway": ((-5, -100, -16), (5, -90, -2)), "car gate": ((-5.4, -99.8, 1), (5.4, -89.2, 3.6)), "car interior": ((-6, -99.8, 4), (6, -88, 21)),
         "shutter doorway": ((-3.95, -99.8, -112), (3.95, -90.8, -107)), "booth interior": ((10.75, -96, -133.3), (15, -88, -129.5)), "vault arch": ((-6, -99.8, -151), (6, -88, -147)),
         "tunnel door": ((-19, -99.8, -146), (-15, -90, -138)), "terminal approach": ((11, -99.8, -129.4), (15.3, -90, -123))}


def rbx(p):
    return Vector((-p[0], p[2], p[1]))


def placed(o, pos, yaw, scale):
    return Matrix.Translation(rbx(pos)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Diagonal((scale[0], scale[2], scale[1], 1))


def dist(p, c, s):
    return Vector([max(abs(p[i] - c[i]) - s[i] / 2, 0) for i in range(3)]).length


def content():
    return {os.path.basename(p): {n: V.content_hash(f) for n, f in sorted(V.fbx_meshes(p).items())} for p in sorted(glob.glob(os.path.join(L.OUT, "*.fbx")))}


def main():
    before = content()
    L.main()
    after, stats = content(), json.load(open(os.path.join(L.KIT, "stats_liftsa_076.json")))
    fails = list(stats["fails"]) + ([] if before == after else ["FBX content not reproducible"])
    cols = [(rbx(c), Vector((s[0], s[2], s[1]))) for c, s in COLLIDERS]
    depth, verts, faces = {}, [], []
    for room, items in L.LAYOUT.items():
        for name, pos, yaw, *rest in items:
            o = bpy.data.objects["LSA_" + name]
            m = placed(o, pos, yaw, rest[1] if len(rest) > 1 else (1, 1, 1))
            pts = [m @ v.co for v in o.data.vertices]
            faces += [[i + len(verts) for i in p.vertices] for p in o.data.polygons]
            verts += pts
            mn, mx = [min(p[i] for p in pts) for i in range(3)], [max(p[i] for p in pts) for i in range(3)]
            for k, (a, b) in CLEAR.items():
                lo, hi = (min(-a[0], -b[0]), a[2], a[1]), (max(-a[0], -b[0]), b[2], b[1])
                if all(mn[i] < hi[i] - 1e-4 and mx[i] > lo[i] + 1e-4 for i in range(3)) and name != "PitCover":  # flat on the floor, 0.03 high
                    fails.append(f"{name} at {pos} enters: {k}")
            if mn[2] < -89:  # reachable by a standing player's spectator camera: how far its box stands off the nearest collider
                grid = [Vector([mn[i] + (mx[i] - mn[i]) * t / 12 for i, t in enumerate(q)]) for q in
                        ((x, y, z) for x in range(13) for y in range(13) for z in range(13) if 0 in (x, y, z) or 12 in (x, y, z))]
                d = max(min(dist(p, *c) for c in cols) for p in grid if p.z < -89)
                depth[name] = round(max(depth.get(name, 0), d), 3)
    tree = BVHTree.FromPolygons(verts, faces)

    def seen(targets, eyes):
        """share of eye-to-target lines not cut by the new meshes (target pulled 0.06 towards the eye)"""
        n = ok = 0
        for e in eyes:
            for t in targets:
                a, b = rbx(e), rbx(t)
                d = b - a
                n += 1
                ok += tree.ray_cast(a, d.normalized(), d.length - .06)[0] is None
        return round(ok / n, 3)

    eyes_l = [(x / 2, y, z / 2) for x in range(-17, -4) for z in range(9, 20) for y in (-96.5, -95)]
    eyes_t = [(x / 2, y, z / 2) for x in range(17, 28) for z in range(-262, -249) for y in (-96.5, -95)]
    sight = {"lever knob": seen([(-8.2, -93.78, 2.89)], eyes_l), "lever prompt point": seen([(-8.2, -93.856, 2.854)], eyes_l),
             "terminal screen": seen([(15.54, y, z) for y in (-97.8, -97.2, -96.6) for z in (-129, -128, -127)], eyes_t), "terminal lamp": seen([(15.54, -98.4, -129.1)], eyes_t)}
    fails += [f"{k} visible from {v}" for k, v in sight.items() if v < .95]
    inv = {"status": "PROPOSED, not uploaded (#076B upload gate)", "images": {}, "meshes": {s["asset"]: {
        "file": s["fbx"], "sha256": M.sha256(os.path.join(L.ROOT, s["fbx"])), "mesh": s["mesh"], "tris": s["tris"], "size_studs": s["size_rbx"], "placed": s["placed"],
        "material": f"{L.FINISH[s['finish']][0]} / {s['variant'] or 'none'}", "color": s["color"]} for s in stats["assets"]}}
    K.write_json(os.path.join(L.KIT, "upload_inventory_076B.json"), inv)
    out = {"reproducible": before == after, "box_standoff_from_collider": depth, "over_0.19": {k: v for k, v in depth.items() if v > .19}, "sightlines": sight,
           "tris_placed": stats["tris_placed"], "meshes_placed": stats["meshes_placed"], "fbx_content_sha256": after, "fails": fails}
    K.write_json(os.path.join(L.KIT, "validation_liftsa_076.json"), out)
    print("V076", {k: v for k, v in out.items() if k != "fbx_content_sha256"})


if __name__ == "__main__":
    main()
