"""UNSEALED #073 composition: the two approved new asset families (valve, transformer feed cables).

  blender -b --factory-startup --python assets/blender/scripts/comp_build.py

Writes assets/blender/kit/Kit_Composition_073.blend, assets/export/kit_v073/Kit_{Valve,FeedCables}_v073.fbx,
assets/blender/kit/stats_composition_073.json (gate, bounds, hashes), the surface samples for comp_camera.py
(assets/blender/kit/surface_073.json, Roblox coordinates) and review renders. No texture: the meshes carry the kit's
world-scale box UVs (4 studs per unit) and take existing MaterialVariants in Studio.
Roblox (X, Y, Z) = (-x, z, y) of the pivot-relative Blender coordinates; front is -Y, the kit convention.
"""

import hashlib
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "export", "kit_v073")
KIT = os.path.join(ROOT, "assets", "blender", "kit")
SHOTS = os.path.join(ROOT, "docs", "screenshots", "M7_P3_composition_073", "final", "blender")

K.PALETTE["Cast"] = ("Metal", "#484848", 0.40, 0.55, 0.25)  # valve body, lugs: UNS_L7_BareSteel in Studio
K.PALETTE["Wheel"] = ("Metal", "#6A3A32", 0.10, 0.55, 0.20)  # oxide red: UNS_L7_PaintedSteel in Studio
K.PALETTE["Tape"] = ("SmoothPlastic", "#57534A", 0.00, 0.70, 0.10)  # taped-off cable ends

PIVOT = {"Valve": (-30, -89, -80.2), "FeedCables_T1": (-60, -100, -80), "FeedCables_T2": (-48, -100, -100)}


def build_valve(B):
    """Gate valve in line with the Ø0.8 PassagePipe. Pivot: pipe axis at the valve centre. Wheel faces the passage."""
    for s in (-1, 1):
        B.cyl("Cast", (s * 0.60, 0, 0), 0.62, 0.09, axis="X", seg=12)
        B.cyl("Cast", (s * 0.71, 0, 0), 0.62, 0.09, axis="X", seg=12)
        for i in range(6):  # through bolts of each flange pair
            a = math.radians(30 + 60 * i)
            B.box("Cast", (s * 0.655, 0.52 * math.cos(a), 0.52 * math.sin(a)), (0.27, 0.085, 0.085), rot=(math.degrees(a), 0, 0))
    B.lathe("Cast", (0, 0, 0), [(-0.6, 0.43), (-0.42, 0.43), (-0.24, 0.53), (0.24, 0.53), (0.42, 0.43), (0.6, 0.43)], seg=10)
    B.cyl("Cast", (0, -0.58, 0), 0.30, 0.36, axis="Y", seg=10)  # bonnet
    B.cyl("Cast", (0, -0.74, 0), 0.38, 0.10, axis="Y", seg=10)
    for s in (-1, 1):
        B.box("Cast", (s * 0.19, -0.94, 0), (0.07, 0.34, 0.12))  # yoke
    B.cyl("Cast", (0, -1.10, 0), 0.25, 0.07, axis="Y", seg=10)
    B.cyl("Cast", (0, -1.10, 0), 0.045, 0.62, axis="Y", seg=6)  # rising stem
    B.ring("Wheel", (0, -1.26, 0), 0.47, 0.05, axis="Y", seg=14, rseg=5)
    B.cyl("Wheel", (0, -1.24, 0), 0.10, 0.14, axis="Y", seg=8)
    for i in range(4):
        a = math.radians(22 + 90 * i)
        B.box("Wheel", (0.27 * math.cos(a), -1.25, 0.27 * math.sin(a)), (0.38, 0.05, 0.075), rot=(0, -math.degrees(a), 0))


def smooth(points, n):
    """Catmull-Rom through the points, n samples by arc length, closer together where it bends"""
    p = [Vector(q) for q in points]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    dense = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1 : i + 3]
        for k in range(24):
            t = k / 24
            dense.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t**3))
    dense.append(p[-2])
    s = [0.0]
    for i in range(1, len(dense)):
        a, b, c = dense[max(0, i - 2)], dense[i], dense[min(len(dense) - 1, i + 2)]
        turn = (b - a).angle(c - b, 0.0)
        s.append(s[-1] + (b - dense[i - 1]).length + 0.35 * turn)
    out, j = [], 0
    for k in range(n):
        want = s[-1] * k / (n - 1)
        while j < len(s) - 2 and s[j + 1] < want:
            j += 1
        out.append(dense[j].lerp(dense[j + 1], (want - s[j]) / max(1e-9, s[j + 1] - s[j])))
    return out


def local(family, world):
    px, py, pz = PIVOT[family]
    return [(-(x - px), z - pz, y - py) for x, y, z in world]


R = 0.085


def build_t1(B):
    """T1: three insulated feeds, lugged on the bushing studs, rising and laid over the open end of the new tray branch."""
    for i in (-1, 0, 1):
        foot, lane = -60 + i * 1.2, -60 + i * 0.27
        j = (i * 0.09, 0.0, -i * 0.05)  # no two cables hang alike
        w = [(foot, -92.82, -80.3), (foot, -91.7, -80.3 + j[2]), (foot * 0.62 + lane * 0.38 + j[0], -89.5, -80.42),
             (lane + j[0], -87.5, -81.2 + j[2]), (lane, -86.0, -81.86), (lane, -85.22 + abs(i) * 0.03, -81.72),
             (lane, -85.14, -81.2), (lane, -85.3, -80.5), (lane, -85.36, -79.9)]
        pts = smooth(local("FeedCables_T1", w), 18)
        B.tube("Cable", pts, R, seg=8)
        x, y, z = pts[0]
        B.cyl("Cast", (x, y, z + 0.02), 0.115, 0.30, seg=8)


def build_t2(B):
    """T2: the same feeds pulled past the end of the tray, slung over the empty hanger and left hanging, ends taped."""
    tips = {-1: (-46.75, -88.75, -98.95), 0: (-47.15, -89.4, -99.35), 1: (-46.45, -89.1, -99.75)}
    for i in (-1, 0, 1):
        lane = -46.05 + i * 0.27
        tx, ty, tz = tips[i]
        sag = -86.05 - 0.14 * (i + 1)
        w = [(lane, -85.36, -94.5), (lane, -85.3, -95.4), (lane, sag, -97.0), (lane, -85.62, -97.9), (lane, -85.46, -98.2), (lane - 0.02, -85.68, -98.52),
             (lane - 0.08, -86.5, -98.78), (0.5 * (lane + tx), -87.6, 0.3 * -98.72 + 0.7 * tz), (tx, ty, tz)]
        pts = smooth(local("FeedCables_T2", w), 20)
        B.tube("Cable", pts, R, seg=8)
        d = (pts[-1] - pts[-2]).normalized()
        B.tube("Tape", [pts[-1] - d * 0.30, pts[-1] + d * 0.02, pts[-1] + d * 0.10], 0.108, seg=8)


def samples(o, pivot, step=0.15):
    me = o.data
    me.calc_loop_triangles()
    out = set()
    for t in me.loop_triangles:
        a, b, c = (me.vertices[i].co for i in t.vertices)
        n = max(1, math.ceil(max((a - b).length, (b - c).length, (c - a).length) / step))
        for i in range(n + 1):
            for j in range(n + 1 - i):
                q = a + (b - a) * (i / n) + (c - a) * (j / n)
                out.add((round(pivot[0] - q.x, 2), round(pivot[1] + q.z, 2), round(pivot[2] + q.y, 2)))
    return sorted(out)


scene = K.reset()
stats, surface, objs = {}, {}, {}
for family, build, budget in (("Valve", build_valve, 850), ("FeedCables_T1", build_t1, 1000), ("FeedCables_T2", build_t2, 1150)):
    B = K.Builder(family)
    col = bpy.data.collections.new(family)
    scene.collection.children.link(col)
    build(B)
    objs[family] = B.finalize(col)
    stats[family] = K.asset_report(family, objs[family], budget)
    stats[family]["roblox_pivot"] = PIVOT[family]
    # what Studio needs: centre (from the pivot) and size of each mesh, in Roblox axes
    for o, p in zip(objs[family], stats[family]["parts"]):
        mn, mx = K.bounds([o])
        p["size"] = [round(mx.x - mn.x, 4), round(mx.z - mn.z, 4), round(mx.y - mn.y, 4)]
        p["centre"] = [round(-(mn.x + mx.x) / 2 + PIVOT[family][0], 4), round((mn.z + mx.z) / 2 + PIVOT[family][1], 4),
                       round((mn.y + mx.y) / 2 + PIVOT[family][2], 4)]
        surface[o.name] = samples(o, PIVOT[family])
fails = [f for s in stats.values() for f in s["fails"]]

K.studio(scene)
bpy.data.objects["Preview_Floor"].hide_render = True  # these are seen from below
for family, views in (("Valve", [("front", 35, -25), ("side", 80, 5)]), ("FeedCables_T1", [("front", 30, -15)]), ("FeedCables_T2", [("front", -60, -20)])):
    for f, group in objs.items():
        for o in group:
            o.hide_render = f != family
    K.render_views(scene, objs[family], SHOTS, family, views, res=420)
for o in scene.objects:  # render helpers out, so the saved file and the FBX selection hold the meshes only
    o.hide_render = False
for name, families in (("Valve", ["Valve"]), ("FeedCables", ["FeedCables_T1", "FeedCables_T2"])):
    group = [o for f in families for o in objs[f]]
    path = os.path.join(OUT, f"Kit_{name}_v073.fbx")
    K.export_fbx(group, path)
    expect = {p["name"]: (p["tris"], *(([round(v, 3) for v in b]) for b in K.bounds([bpy.data.objects[p["name"]]])))
              for f in families for p in stats[f]["parts"]}
    chk = K.check_fbx(path, expect)
    fails += chk["problems"]
    stats[f"fbx_{name}"] = {"path": os.path.relpath(path, ROOT).replace("\\", "/"), "bytes": os.path.getsize(path),
                            "sha256": hashlib.sha256(open(path, "rb").read()).hexdigest(), "reimport": chk}
stats["fails"] = fails
K.write_json(os.path.join(KIT, "stats_composition_073.json"), stats)
K.write_json(os.path.join(KIT, "surface_073.json"), surface)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KIT, "Kit_Composition_073.blend"))

print("RESULT", {k: (v["tris"], v["size"], [(p["name"], p["tris"], p["centre"], p["size"], p["uv_studs_per_unit"]) for p in v["parts"]]) for k, v in stats.items() if "tris" in v}, "FAILS", fails)
