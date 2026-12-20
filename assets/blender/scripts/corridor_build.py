"""UNSEALED #075B corridor and tunnel meshes: steam elbows, open maintenance cabinet, gauge board, flat atlas details.

  blender -b --factory-startup --python assets/blender/scripts/corridor_build.py

Writes assets/blender/kit/Kit_Corridors_075B.blend, assets/export/kit_v075/*.fbx and assets/blender/kit/stats_corridors_075B.json.
Conventions: kit_lib.py (1 unit = 1 stud, front -Y, Roblox (X, Y, Z) = (-x, z, y) from the pivot). Solids use world-scale UVs
(4 studs per unit) and existing MaterialVariants plus L9; flat details and gauge faces map into the L10 atlas.
"""

import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402
import mat_field as F  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
OUT, KIT = os.path.join(ROOT, "assets", "export", "kit_v075"), os.path.join(ROOT, "assets", "blender", "kit")
ATLAS = json.load(open(os.path.join(F.OUT, "atlas_layout.json")))
K.PALETTE.update({
    "Steam": ("CorrodedMetal", "#FFFFFF", 0, 0.7, 0), "Shell": ("Metal", "#5C6873", 0, 0.6, 0), "Door": ("Metal", "#5C6873", 0, 0.6, 0),
    "Gear": ("SmoothPlastic", "#1C1D1E", 0, 0.65, 0), "Bare": ("Metal", "#484848", 0, 0.5, 0), "Board": ("Metal", "#3E433D", 0, 0.6, 0),
    "Atlas": ("SmoothPlastic", "#1D1F1E", 0, 0.6, 0)})
VARIANT = {"Steam": "UNS_L9_AgedSteamPipe (new)", "Shell": "UNS_L7_PaintedSteel", "Door": "UNS_L7_PaintedSteel", "Gear": "none",
           "Bare": "UNS_L7_BareSteel", "Board": "UNS_L7_PaintedSteel", "Atlas": "SurfaceAppearance L10_FieldAtlas"}


def elbow(B, deg, R=1.35, r=0.455, seg=14):
    """Butt-welded steam elbow, 0.9 studs: axis enters along +X at the origin and turns to +Y. UV follows the sweep."""
    bead = [0, 0.045 / R, 0.09 / R]  # weld bead near each end (radians)
    a1 = math.radians(deg)
    mid = [bead[2] + (a1 - 2 * bead[2]) * i / (5 if deg > 60 else 3) for i in range(1, 5 if deg > 60 else 3)]
    ang = bead + mid + [a1 - b for b in reversed(bead)]
    bm = B._bm("Steam")
    uv = bm.loops.layers.uv.verify()
    rings = []
    for i, a in enumerate(ang):
        rr = r + (0.035 if i in (1, len(ang) - 2) else 0)
        c, side = Vector((R * math.sin(a), R * (1 - math.cos(a)), 0)), Vector((math.sin(a), -math.cos(a), 0))
        rings.append([bm.verts.new(c + rr * (math.cos(t) * side + math.sin(t) * Vector((0, 0, 1)))) for t in (2 * math.pi * j / seg for j in range(seg))])
    circ, sweep = 2 * math.pi * r / 4 / seg, {}
    for i in range(len(ang) - 1):
        for j in range(seg):
            k = (j + 1) % seg
            f = bm.faces.new((rings[i][j], rings[i + 1][j], rings[i + 1][k], rings[i][k]))
            for lp, (q, s) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))):
                lp[uv].uv = (ang[q] * R / 4, s * circ)
    for ring, flip in ((rings[0], False), (rings[-1], True)):
        f = bm.faces.new(ring[::-1] if flip else ring)
        for lp in f.loops:
            lp[uv].uv = (lp.vert.co.z / 4, (lp.vert.co.x + lp.vert.co.y) / 4)
    bm.normal_update()
    if bm.faces[:][0].normal.dot(bm.faces[:][0].calc_center_median() - Vector((0, 0, 0))) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)


def cabinet(B):
    """Stripped control cabinet. Pivot: back bottom centre, on the wall at floor level. Fits the 3.2 x 6.5 x 1.0 collider of the
    graybox Cabinet. Front opening shows a mounting panel with two dead contactors, a gap where a third was taken out (bare studs),
    a terminal strip, wiring duct, tied cables from the two conduit glands and three lifted leads. No lamp, handle or label."""
    W, H, D, t = 1.6, 6.5, 1.0, 0.07
    B.box_minmax("Shell", (-W, -t, 0), (W, 0, H))
    for s in (-1, 1):
        B.box_minmax("Shell", (s * W, -D, 0), (s * (W - t), -t, H))
        B.box_minmax("Shell", (s * (W - t), -D, 0.3), (s * (W - 0.2), -D + 0.06, H - 0.18))
    B.box_minmax("Shell", (-W + t, -D, H - t), (W - t, -t, H))
    B.box_minmax("Shell", (-W + t, -D, 0.23), (W - t, -t, 0.3))
    B.box_minmax("Shell", (-W + t, -D, 0.0), (W - t, -D + 0.06, 0.23))  # plinth
    B.box_minmax("Shell", (-W + t, -D, H - 0.18), (W - t, -D + 0.06, H - t))
    B.box("Shell", (0, -0.12, 3.45), (2.5, 0.16, 5.1))  # mounting panel
    g = lambda c, s, b=0.0, rot=None: B.box("Gear", c, s, b, rot)  # noqa: E731
    m = lambda c, s, rot=None: B.box("Bare", c, s, 0, rot)  # noqa: E731
    for x in (-0.72, 0.0):  # two of three contactors left
        g((x, -0.40, 4.72), (0.56, 0.40, 0.95), 0.035)
        g((x, -0.63, 4.72), (0.36, 0.10, 0.50))
        for z in (4.15, 5.29):
            m((x, -0.36, z), (0.46, 0.22, 0.16))
    for x in (0.54, 0.90):  # studs and clean busbar stubs of the removed one
        for z in (4.35, 5.09):
            B.cyl("Bare", (x, -0.25, z), 0.04, 0.14, axis="Y", seg=6)
    for i, x in enumerate((-0.16, 0.0, 0.16)):  # tinned bus risers feeding the row
        m((0.72 + x, -0.28, 5.62), (0.09, 0.05, 0.55))
    m((-0.36, -0.28, 5.62), (1.25, 0.05, 0.12))
    m((0, -0.215, 2.75), (2.1, 0.05, 0.14))  # DIN rail with terminal strip, blocks missing on the right
    for i in range(9):
        if i not in (6, 7):
            g((-0.92 + 0.2 * i, -0.33, 2.75), (0.17, 0.22, 0.34 if i % 4 else 0.42))
    m((0, -0.22, 1.35), (1.9, 0.05, 0.16))  # earth bar
    for x in (-0.7, -0.2, 0.3, 0.8):
        B.cyl("Bare", (x, -0.27, 1.35), 0.05, 0.08, axis="Y", seg=6)
    g((1.13, -0.30, 3.3), (0.20, 0.24, 3.9))  # wiring duct right
    g((-0.02, -0.30, 3.45), (2.06, 0.24, 0.18))  # cross duct
    for s in (-1, 1):  # glands under the two conduit drops (local x +-0.8, axis 0.11 off the wall)
        B.cyl("Bare", (s * 0.8, -0.11, H), 0.108, 0.22, seg=8)
    tube = lambda pts, r, seg=5: B.tube("Gear", pts, r, seg=seg)  # noqa: E731
    tube([(-0.8, -0.19, 6.42), (-0.82, -0.2, 6.1), (-1.16, -0.32, 5.7), (-1.18, -0.34, 3.2), (-1.0, -0.36, 2.2), (-0.6, -0.34, 1.9)], 0.10, 6)
    tube([(0.8, -0.19, 6.42), (0.86, -0.22, 6.1), (1.13, -0.3, 5.85), (1.13, -0.3, 5.2)], 0.10, 6)
    for x, z in ((-1.17, 4.9), (-1.18, 3.9)):  # ties
        m((x, -0.34, z), (0.24, 0.24, 0.05))
    for i in range(5):  # tails from the terminal strip
        x = -0.92 + 0.2 * i
        tube([(x, -0.35, 2.6), (x + 0.03, -0.42, 2.35), (x * 0.8 - 0.1, -0.36, 2.0)], 0.028, 4)
    for i, (x, dx, z) in enumerate(((0.50, 0.10, 1.95), (0.72, -0.04, 1.62), (0.90, 0.05, 2.25))):  # lifted, capped leads
        tube([(x, -0.36, 3.36), (x + dx * 0.4, -0.56, 3.1), (x + dx, -0.60, 2.6), (x + dx * 1.3, -0.54, z)], 0.042, 5)
        B.cyl("Gear", (x + dx * 1.3, -0.54, z - 0.05), 0.062, 0.16, seg=5)
    for z in (1.2, 3.25, 5.3):  # hinge barrels on the +x edge
        B.cyl("Bare", (W + 0.01, -D - 0.02, z), 0.05, 0.42, seg=6)


def cabinet_door(B):
    """The same cabinet's door, opened 180 degrees and lying flat: its inner side faces the corridor. Same pivot as the cabinet.
    Depth 1.02..1.18 from the wall, so at most 0.18 in front of the pilaster's collider (rule 0.19)."""
    x0, x1, z0, z1 = 1.66, 4.74, 0.26, 6.38
    B.box_minmax("Door", (x0, -1.07, z0), (x1, -1.02, z1))
    for a, b in (((x0, z0), (x0 + 0.06, z1)), ((x1 - 0.06, z0), (x1, z1)), ((x0 + 0.06, z0), (x1 - 0.06, z0 + 0.06)), ((x0 + 0.06, z1 - 0.06), (x1 - 0.06, z1))):
        B.box_minmax("Door", (a[0], -1.17, a[1]), (b[0], -1.07, b[1]))  # folded return
    for z in (1.75, 4.95):
        B.box_minmax("Door", (x0 + 0.12, -1.11, z - 0.09), (x1 - 0.12, -1.07, z + 0.09))  # stiffener hats
    B.cyl("Door", (x1 - 0.3, -1.125, 3.35), 0.035, 5.5, seg=6)  # lock rod
    for z in (0.9, 3.35, 5.8):
        B.box("Door", (x1 - 0.3, -1.115, z), (0.16, 0.08, 0.14))
    B.box_minmax("Door", (2.35, -1.15, 2.3), (3.75, -1.07, 3.15))  # empty document pocket
    B.box_minmax("Door", (2.47, -1.162, 2.95), (3.63, -1.15, 3.09))
    for i in range(5):  # louvres
        B.box("Door", (3.05, -1.085, 0.72 + 0.15 * i), (1.7, 0.05, 0.07), rot=(-28, 0, 0))


def atlas_face(bm, name, quad):
    """Map a quad (bottom-left, bottom-right, top-right, top-left as seen from the front) onto an atlas region."""
    uv = bm.loops.layers.uv.verify()
    u0, v0, u1, v1 = ATLAS["regions"][name]
    f = bm.faces.new([bm.verts.new(p) for p in quad])
    for lp, c in zip(f.loops, ((u0, v0), (u1, v0), (u1, v1), (u0, v1))):
        lp[uv].uv = c


GAUGES = ((-0.72, "gauge_psi"), (0.0, "gauge_psi"), (0.72, "gauge_temp"))


def gauge_board(B):
    """Three instruments on a small steel board, with impulse lines up to the steam main. Pivot: wall plane, board centre.
    Board and instruments stay within 0.18 of the wall; only the line ends (from 4 studs up) reach out to the tappings of the main (axis 0.75 off the wall, 4.85 above the pivot)."""
    B.box("Board", (0, -0.075, 0), (2.3, 0.05, 2.05), bevel=0.02)
    for x in (-0.85, 0.85):
        B.box("Bare", (x, -0.025, 0), (0.16, 0.05, 2.2))  # wall channels
        for z in (-0.93, 0.93):
            B.cyl("Bare", (x, -0.108, z), 0.045, 0.03, axis="Y", seg=6)
    for x, name in GAUGES:
        c = (x, -0.125, 0.52)
        B.cyl("Bare", c, 0.30, 0.07, axis="Y", seg=14)
        B.ring("Bare", (x, -0.163, 0.52), 0.282, 0.018, axis="Y", seg=14, rseg=3)
        B.box("Bare", (x, -0.11, 0.86), (0.10, 0.08, 0.12))  # socket
        B.tube("Bare", [(x, -0.11, 0.88), (x, -0.11, 3.95), (x, -0.20, 4.28), (x, -0.47, 4.56)], 0.032, seg=5)
        B.box("Bare", (x, -0.11, 1.35), (0.13, 0.12, 0.16))  # isolating cock, closed (lever across the line)
        B.box("Bare", (x + 0.07, -0.165, 1.35), (0.22, 0.02, 0.05))
    B.box("Bare", (0, -0.10, 2.6), (1.75, 0.05, 0.10))  # line clamp
    B.box("Bare", (0, -0.125, -0.06), (0.30, 0.05, 0.08))  # log clip


def gauge_faces(B):
    """Dials, resting needles and the blank log: single-sided faces 0.012 in front of their backing, mapped into L10."""
    bm = B._bm("Atlas")
    uv = bm.loops.layers.uv.verify()
    for x, name in GAUGES:
        u0, v0, u1, v1 = ATLAS["regions"][name]
        r, n, cz = 0.27, 16, 0.52
        f = bm.faces.new([bm.verts.new((x + r * math.cos(2 * math.pi * i / n), -0.172, cz + r * math.sin(2 * math.pi * i / n))) for i in range(n)])
        for lp in f.loops:
            lp[uv].uv = ((u0 + u1) / 2 + (lp.vert.co.x - x) / (2 * r) * (u1 - u0), (v0 + v1) / 2 + (lp.vert.co.z - cz) / (2 * r) * (v1 - v0))
        a = math.radians(225)  # every needle rests at zero: the line is isolated, nothing to read or solve
        d, s = Vector((math.cos(a), 0, math.sin(a))), Vector((math.sin(a), 0, -math.cos(a)))
        c = Vector((x, -0.178, cz))
        atlas_face(bm, "needle", [c - d * 0.05 + s * 0.013, c + d * 0.2 + s * 0.005, c + d * 0.2 - s * 0.005, c - d * 0.05 - s * 0.013])
    atlas_face(bm, "log_sheet", [(-0.33, -0.112, -0.97), (0.33, -0.112, -0.97), (0.33, -0.112, -0.07), (-0.33, -0.112, -0.07)])


def finalize_flat(B, col, name):
    """Atlas-mapped faces keep their own UVs (kit_lib.finalize would box-project them)."""
    bm = B.parts.pop("Atlas")
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bm.normal_update()
    bmesh.ops.reverse_faces(bm, faces=[f for f in bm.faces if f.normal.y > 0])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(K.material("Atlas"))
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    o["roblox_material"], o["roblox_color"] = K.PALETTE["Atlas"][:2]
    return o


def flat_gate(o, regions):
    """Gate for single-sided atlas faces: planar, facing -Y, no loose geometry, every triangle's UVs inside one region."""
    me = o.data
    me.calc_loop_triangles()
    uv, fails, used = me.uv_layers.active.data, [], set()
    for t in me.loop_triangles:
        p = [uv[i].uv for i in t.loops]
        hit = [k for k, (a, b, c, d) in regions.items() if all(a - 1e-5 <= q.x <= c + 1e-5 and b - 1e-5 <= q.y <= d + 1e-5 for q in p)]
        fails += [] if len(hit) == 1 else [f"{o.name}: triangle outside a region"]
        used |= set(hit)
        area = ((p[1] - p[0]).cross(p[2] - p[0])) / 2
        if area <= 0:
            fails.append(f"{o.name}: mirrored or empty UV triangle")
        if t.normal.y > -0.999 or t.area < 1e-6:
            fails.append(f"{o.name}: face not flat to the front")
    ys = [v.co.y for v in me.vertices]
    return {"name": o.name, "tris": len(me.loop_triangles), "regions": sorted(used), "depth": round(max(ys) - min(ys), 4), "fails": fails}


def steam_finalize(B, col, name):
    """Elbow keeps its sweep UVs."""
    bm = B.parts.pop("Steam")
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    me.set_sharp_from_angle(angle=math.radians(50))
    me.materials.append(K.material("Steam"))
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    o["roblox_material"], o["roblox_color"] = K.PALETTE["Steam"][:2]
    return [o]


def main():
    scene = K.reset()
    stats, sheet = [], {}

    def emit(asset, objs, flats, budget, footprint=None):
        rep = K.asset_report(asset, objs, budget, footprint) if objs else {"asset": asset, "tris": 0, "budget": budget, "parts": [], "fails": []}
        for o in flats:
            g = flat_gate(o, ATLAS["regions"])
            rep["tris"] += g["tris"]
            rep["parts"].append(g)
            rep["fails"] += g["fails"]
        rep["meshes"] = len(objs) + len(flats)
        if rep["tris"] > budget:
            rep["fails"].append(f"tris {rep['tris']} > {budget}")
        for p in rep["parts"]:
            o = bpy.data.objects[p["name"]]
            mn, mx = K.bounds([o])
            p["size_rbx"] = [round(mx.x - mn.x, 4), round(mx.z - mn.z, 4), round(mx.y - mn.y, 4)]
            p["centre_rbx"] = [round(-(mn.x + mx.x) / 2, 4), round((mn.z + mx.z) / 2, 4), round((mn.y + mx.y) / 2, 4)]
            p["variant"] = VARIANT[o.data.materials[0].name.rsplit("_", 1)[1]]
        path = os.path.join(OUT, asset + ".fbx")
        K.export_fbx(objs + flats, path)
        exp = {}
        for o in objs + flats:
            o.data.calc_loop_triangles()
            mn, mx = K.bounds([o])
            exp[o.name] = (len(o.data.loop_triangles), list(mn), list(mx))
        rep["fbx"] = os.path.relpath(path, ROOT).replace("\\", "/")
        rep["fbx_check"] = K.check_fbx(path, exp)
        rep["fails"] += rep["fbx_check"]["problems"]
        stats.append(rep)

    def collection(name):
        c = bpy.data.collections.new(name)
        scene.collection.children.link(c)
        return c

    for deg in (90, 45):
        name = f"Kit_SteamElbow{deg}_v075"
        B = K.Builder(f"SteamElbow{deg}")
        elbow(B, deg)
        emit(name, steam_finalize(B, collection(name), f"SteamElbow{deg}"), [], 300)
    name = "Kit_OpenCabinet_v075"
    B, c = K.Builder("OpenCabinet"), collection(name)
    cabinet(B)
    cabinet_door(B)
    emit(name, B.finalize(c), [], 1400, [(-1.62, 4.75), (-1.185, 0.0), (0, 6.62)])
    name = "Kit_GaugeBoard_v075"
    B, c = K.Builder("GaugeBoard"), collection(name)
    gauge_board(B)
    objs = B.finalize(c)
    gauge_faces(B)
    emit(name, objs, [finalize_flat(B, c, "GaugeBoard_Face")], 900, [(-1.16, 1.16), (-0.52, 0.0), (-1.12, 4.62)])
    name = "Kit_FieldDetails_v075"
    c, flats, x = collection(name), [], 0.0
    for region, (w, h) in ATLAS["studs"].items():
        if region in F.OPAQUE:
            continue
        B = K.Builder(region)  # one quad per region on the wall plane; laid out in a row, each centred on its own pivot
        x += w / 2 + 0.5
        atlas_face(B._bm("Atlas"), region, [(x - w / 2, 0, -h / 2), (x + w / 2, 0, -h / 2), (x + w / 2, 0, h / 2), (x - w / 2, 0, h / 2)])
        flats.append(finalize_flat(B, c, "Detail_" + region))
        x += w / 2
    emit(name, [], flats, 24)
    fails = [f for s in stats for f in s["fails"]]
    K.write_json(os.path.join(KIT, "stats_corridors_075B.json"), {"assets": stats, "fails": fails})
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KIT, "Kit_Corridors_075B.blend"))
    for s in stats:
        print("[075B]", s["asset"], s["tris"], "/", s["budget"], {p["name"]: p["tris"] for p in s["parts"]} if s["meshes"] < 6 else s["meshes"], s["fails"])


if __name__ == "__main__":
    main()
