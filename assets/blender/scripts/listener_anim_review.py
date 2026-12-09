# Measures and renders the Listener clips on Listener_Rigged.blend. Never saves.
# Run: blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_anim_review.py -- \
#        <out_dir> [measure,frames,rig,hero]
# measure: every frame of every clip -> envelopes, foot contact and slip, intersections (every 2nd frame), joint gaps.
# frames:  PNG frames (3/4 + side ortho) for GIF previews and contact sheets; locomotion gets a floor scrolling at
#          the authored gameplay speed, so any foot slip is visible.
# rig:     rest-pose renders plus projected joint and bone positions (JSON) for the hierarchy diagram.
# hero:    textured renders in the four lighting rigs.
import bpy, math, sys, os, json
import numpy as np
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view

args = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(args[0])  # Blender resolves bare relative render paths against the drive root
MODES = args[1].split(",") if len(args) > 1 else ["measure", "frames", "rig", "hero"]
os.makedirs(OUT, exist_ok=True)
sc = bpy.data.scenes["Listener"]
for w in bpy.context.window_manager.windows:
    w.scene = sc
arm = bpy.data.objects["Listener_Rig"]
CRE = sorted(bpy.data.collections["Listener_Creature"].objects, key=lambda o: o.name)
PARENT = {b.name: b.parent.name for b in arm.data.bones if b.parent and b.parent.name != "HumanoidRootPart"}
PIV = {b.name: b.head_local.copy() for b in arm.data.bones}
CLIPS = [a.name for a in bpy.data.actions if "roblox" in a]
META = {a.name: json.loads(a["roblox"]) for a in bpy.data.actions if "roblox" in a}
CO = {o.name: np.array([v.co for v in o.data.vertices]) for o in CRE}
POLYS = {o.name: [list(p.vertices) for p in o.data.polygons] for o in CRE}
for r in ("Rig_Neutral", "Rig_Backlit", "Rig_Facility", "Rig_Containment"):
    bpy.data.collections[r].hide_render = r != "Rig_Neutral"
bpy.data.collections["Articulation_Reference_NotExported"].hide_render = True
bpy.data.collections["Scale_Reference_NotExported"].hide_render = True
sc.render.resolution_percentage = 100

def set_clip(name):
    arm.animation_data.action = bpy.data.actions[name]

def wverts(o):
    M = np.array(o.matrix_world)
    return CO[o.name] @ M[:3, :3].T + M[:3, 3]

def short(n):
    return n.replace("Listener_", "")

rep = {}
if "measure" in MODES:
    def collisions():
        W = {o.name: wverts(o) for o in CRE}
        T = {n: BVHTree.FromPolygons([V(v) for v in W[n]], POLYS[n]) for n in W}
        res = {}
        names = list(W)
        for i, a in enumerate(names):
            for b in names[i + 1:]:
                pairs = T[a].overlap(T[b])
                if not pairs:
                    continue
                if PARENT.get(b) == a or PARENT.get(a) == b:
                    child = b if PARENT.get(b) == a else a
                    piv = np.array(bpy.data.objects[child].matrix_world @ PIV[child])
                    far = [1 for i2, j2 in pairs
                           if np.linalg.norm(W[a][POLYS[a][i2]].mean(0) - piv) > 0.32
                           or np.linalg.norm(W[b][POLYS[b][j2]].mean(0) - piv) > 0.32]
                    if far:
                        res[f"{short(a)}~{short(b)} beyond 0.32 of joint"] = len(far)
                else:
                    res[f"{short(a)}~{short(b)}"] = len(pairs)
        return res

    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    rep["rest_collisions"] = collisions()
    for clip in CLIPS:
        set_clip(clip)
        m = META[clip]
        n = round(m["length"] * m["fps"])
        speed = m["authored_speed"]
        env = dict(lateral=0, front=0, rear=0, radial=0, top=0, bottom=9, radial_by="", front_by="", rear_by="")
        feet = {s: dict(min_z=9, contact_frames=0, slip_max=0.0, slip_sum=0.0, slip_n=0, front=0, rear=0) for s in "LR"}
        hands = dict(lateral=0, radial=0, front=0, top=0)
        gaps = 0.0
        coll = {}
        prev = {}
        for f in range(n + 1):
            sc.frame_set(f)
            for o in CRE:
                w = wverts(o)
                r = np.hypot(w[:, 0], w[:, 1])
                nm = short(o.name)
                if r.max() > env["radial"]:
                    env["radial"], env["radial_by"] = float(r.max()), nm
                if -w[:, 1].min() > env["front"]:
                    env["front"], env["front_by"] = float(-w[:, 1].min()), nm
                if w[:, 1].max() > env["rear"]:
                    env["rear"], env["rear_by"] = float(w[:, 1].max()), nm
                env["lateral"] = max(env["lateral"], float(np.abs(w[:, 0]).max()))
                env["top"] = max(env["top"], float(w[:, 2].max()))
                env["bottom"] = min(env["bottom"], float(w[:, 2].min()))
                if "Hand" in nm:
                    hands["lateral"] = max(hands["lateral"], float(np.abs(w[:, 0]).max()))
                    hands["radial"] = max(hands["radial"], float(r.max()))
                    hands["front"] = max(hands["front"], float(-w[:, 1].min()))
                    hands["top"] = max(hands["top"], float(w[:, 2].max()))
                if "Foot" in nm:
                    s = nm[-1]
                    ft = feet[s]
                    ft["min_z"] = min(ft["min_z"], float(w[:, 2].min()))
                    ft["front"] = max(ft["front"], float(-w[:, 1].min()))
                    ft["rear"] = max(ft["rear"], float(w[:, 1].max()))
                    c = w[:, 2] < 0.03
                    if c.any():
                        ft["contact_frames"] += 1
                    if s in prev and f > 0:
                        pc = prev[s][1] & c
                        if pc.any():  # floor moves +Y at the gameplay speed relative to the in-place body
                            v = (w[pc] - prev[s][0][pc]) * m["fps"] - np.array([0, speed, 0])
                            sp = np.linalg.norm(v, axis=1)
                            ft["slip_max"] = max(ft["slip_max"], float(sp.max()))
                            ft["slip_sum"] += float(sp.mean()) / m["fps"]
                            ft["slip_n"] += 1
                    prev[s] = (w, c)
            for ch, par in PARENT.items():  # a rigid rotation about the shared pivot can never open a gap
                pc = bpy.data.objects[ch].matrix_world @ PIV[ch]
                pp = bpy.data.objects[par].matrix_world @ PIV[ch]
                gaps = max(gaps, (pc - pp).length)
            if f % 2 == 0:
                for k, v in collisions().items():
                    coll.setdefault(k, []).append(f)
        r2 = lambda d: {k: (round(v, 3) if isinstance(v, float) else v) for k, v in d.items()}
        for s in "LR":
            ft = feet[s]
            ft["slip_mean_per_frame"] = round(ft.pop("slip_sum") / max(ft.pop("slip_n"), 1), 4)
        rep[clip] = dict(envelope=r2(env), hands=r2(hands), feet={s: r2(feet[s]) for s in "LR"},
                         joint_gap_max=round(gaps, 6),
                         collisions={k: dict(frames=len(v), first=v[0], last=v[-1]) for k, v in coll.items()},
                         frames_checked=n + 1, collision_frames_checked=n // 2 + 1)

def cam(name, pos, tgt, lens=50, ortho=None):
    c = bpy.data.objects.get(name) or bpy.data.objects.new(name, bpy.data.cameras.new(name))
    if c.name not in sc.collection.objects:
        sc.collection.objects.link(c)
    c.location = V(pos)
    c.rotation_euler = (V(tgt) - V(pos)).to_track_quat("-Z", "Y").to_euler()
    c.data.lens = lens
    if ortho:
        c.data.type, c.data.ortho_scale = "ORTHO", ortho
    c.data.clip_end = 500
    return c

def shoot(c, path, res):
    sc.camera = c
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True, scene=sc.name)

if "frames" in MODES:
    C34 = cam("Tmp_A34", (8.2, -9.6, 6.2), (0, -0.4, 4.0), lens=42)
    CSIDE = cam("Tmp_ASide", (14, -0.4, 4.4), (0, -0.4, 4.4), ortho=11.0)
    floor = bpy.data.objects.get("Preview_Floor")
    # scrolling floor: dark checker 1 x 1 studs, keyed to move +Y at the clip's gameplay speed
    me = bpy.data.meshes.new("Tmp_Scroll")
    me.from_pydata([(-6, -60, 0.002), (6, -60, 0.002), (6, 60, 0.002), (-6, 60, 0.002)], [], [(0, 1, 2, 3)])
    scroll = bpy.data.objects.new("Tmp_Scroll", me)
    sc.collection.objects.link(scroll)
    mat = bpy.data.materials.new("Tmp_Checker")
    mat.use_nodes = True
    nt = mat.node_tree
    ck = nt.nodes.new("ShaderNodeTexChecker")
    ck.inputs["Scale"].default_value = 1.0
    ck.inputs["Color1"].default_value = (0.05, 0.05, 0.05, 1)
    ck.inputs["Color2"].default_value = (0.11, 0.11, 0.105, 1)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    nt.links.new(tc.outputs["Object"], ck.inputs["Vector"])
    bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    nt.links.new(ck.outputs["Color"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = 0.9
    me.materials.append(mat)
    PLAN = {"DormantIdle": (2, 1), "Wake": (1, 1), "Listen": (2, 1), "PatrolWalk": (1, 3), "HuntRun": (1, 4),
            "AttackStrike": (1, 1)}  # (frame step, cycles)
    rep["frames"] = {}
    for clip in CLIPS:
        set_clip(clip)
        m = META[clip]
        n = round(m["length"] * m["fps"])
        step, cyc = PLAN.get(clip, (1, 1))
        loco = m["authored_speed"] > 0
        scroll.hide_render = not loco
        if floor:
            floor.hide_render = loco
        total = n * cyc if m["loop"] else n + 1
        d = os.path.join(OUT, "frames", clip)
        os.makedirs(d, exist_ok=True)
        k = 0
        for g in range(0, total, step):
            sc.frame_set(g % n if m["loop"] else g)
            scroll.location.y = (m["authored_speed"] * g / m["fps"]) % 2.0  # checker period 1 stud: wrap every 2
            shoot(C34, f"{d}/a_{k:03d}.png", (420, 560))
            shoot(CSIDE, f"{d}/s_{k:03d}.png", (420, 560))
            k += 1
        rep["frames"][clip] = dict(count=k, step=step, fps=m["fps"] / step)

if "rig" in MODES or "hero" in MODES:
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()

if "rig" in MODES:
    rig = {}
    for nm, c in (("34", cam("Tmp_R34", (7.0, -9.0, 6.0), (0, 0, 4.2), lens=40)),
                  ("side", cam("Tmp_RSide", (13, 0, 4.3), (0, 0, 4.3), ortho=10.0))):
        shoot(c, f"{OUT}/rig_{nm}.png", (700, 900))
        pts = {}
        for b in arm.data.bones:
            h = world_to_camera_view(sc, c, b.head_local)
            t = world_to_camera_view(sc, c, b.tail_local)
            pts[b.name] = dict(head=[h.x, h.y], tail=[t.x, t.y], parent=b.parent.name if b.parent else None,
                               motor6d=b.get("motor6d", ""))
        hb = [world_to_camera_view(sc, c, V((x, y, z))) for x in (-1.5, 1.5) for y in (-1, 1) for z in (2.5, 6.5)]
        rig[nm] = dict(points=pts, hrp=[[p.x, p.y] for p in hb], res=[700, 900])
    json.dump(rig, open(f"{OUT}/rig_points.json", "w"))

if "hero" in MODES:
    set_clip("Listen")
    sc.frame_set(0)
    for r in ("Rig_Neutral", "Rig_Facility", "Rig_Containment", "Rig_Backlit"):
        for r2 in ("Rig_Neutral", "Rig_Backlit", "Rig_Facility", "Rig_Containment"):
            bpy.data.collections[r2].hide_render = r2 != r
        shoot(bpy.data.objects["Cam_Hero"], f"{OUT}/hero_{r}.png", (600, 800))

print("ANIMREVIEW_REPORT " + json.dumps(rep))
