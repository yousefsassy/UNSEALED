# Review renders, measurements and temporary articulation tests for the Listener. Never saves the .blend.
# Run: blender -b <file.blend> --python assets/blender/scripts/listener_review.py -- <out_dir> <prefix> <mode,...>
# Modes: views (front/side/34/rear, neutral), close (neck + ribcage), light (4 rigs), fp (player-eye 10/20/40),
#        poses (7 temporary poses: renders + envelope + collision report), stats.
# Poses are applied as temporary object matrices (forward kinematics about the joint empties) and reset to
# identity before exit; nothing is keyed or saved.
import bpy, bmesh, math, sys, json, os
from mathutils import Vector as V, Matrix, Euler
from mathutils.bvhtree import BVHTree

args = sys.argv[sys.argv.index("--") + 1:]
OUT, PFX, MODES = args[0], args[1], args[2].split(",")
os.makedirs(OUT, exist_ok=True)
sc = bpy.data.scenes["Listener"]
for w in bpy.context.window_manager.windows:
    w.scene = sc
CRE = [o for o in bpy.data.collections["Listener_Creature"].objects]
JC = bpy.data.collections.get("Articulation_Reference_NotExported") or bpy.data.collections["Listener_Joints_NotExported"]
JP = {o.name: o.location.copy() for o in JC.objects}
RIGS = ["Rig_Neutral", "Rig_Backlit", "Rig_Facility", "Rig_Containment"]
JC.hide_render = True
bpy.data.collections["Scale_Reference_NotExported"].hide_render = True

def rig(name):
    for r in RIGS:
        bpy.data.collections[r].hide_render = (r != name)
    # the backlit doorway geometry only belongs to the backlit rig
    bpy.data.objects["Preview_Floor"].hide_render = False

def shoot(cam, path, res=(900, 1100), lens=None):
    sc.camera = bpy.data.objects[cam] if isinstance(cam, str) else cam
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.resolution_percentage = 100
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True, scene=sc.name)

def tmpcam(name, pos, tgt, lens=50, fov_v=None, ortho=None):
    cam = bpy.data.objects.get(name) or bpy.data.objects.new(name, bpy.data.cameras.new(name))
    if cam.name not in sc.collection.objects:
        sc.collection.objects.link(cam)
    cam.location = V(pos)
    cam.rotation_euler = (V(tgt) - V(pos)).to_track_quat("-Z", "Y").to_euler()
    if fov_v:
        cam.data.sensor_fit = "VERTICAL"
        cam.data.angle = math.radians(fov_v)
    else:
        cam.data.lens = lens
    if ortho:
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
    cam.data.clip_end = 500
    return cam

def world_verts(objs=None):
    out = []
    dg = bpy.context.evaluated_depsgraph_get()
    for o in objs or CRE:
        mw = o.matrix_world
        out += [mw @ v.co for v in o.data.vertices]
    return out

def envelope(objs=None):
    vs = world_verts(objs)
    return dict(top=max(v.z for v in vs), bottom=min(v.z for v in vs),
                half_x=max(abs(v.x) for v in vs), front=-min(v.y for v in vs), back=max(v.y for v in vs),
                radial=max(math.hypot(v.x, v.y) for v in vs))

rep = {}

# ---------------------------------------------------------------- stats
if "stats" in MODES:
    st = {}
    for o in CRE:
        me = o.data
        bm = bmesh.new(); bm.from_mesh(me)
        nonman = sum(1 for e in bm.edges if not e.is_manifold)
        loose = sum(1 for v in bm.verts if not v.link_edges)
        mats = {}
        for f in bm.faces:
            k = o.material_slots[f.material_index].material.name
            mats[k] = mats.get(k, 0) + len(f.verts) - 2
        bm.free()
        me.calc_loop_triangles()
        st[o.name] = dict(tris=sum(len(p.vertices) - 2 for p in me.polygons), verts=len(me.vertices), nonmanifold_edges=nonman,
                          loose_verts=loose, degenerate=sum(1 for t in me.loop_triangles if t.area < 1e-7),
                          origin=list(o.location), rot=list(o.rotation_euler), scale=list(o.scale),
                          smooth=all(p.use_smooth for p in me.polygons), mats=mats, uv=[u.name for u in me.uv_layers])
    rep["stats"] = st
    rep["total_tris"] = sum(v["tris"] for v in st.values())
    rep["envelope_rest"] = envelope()
    rep["shoulders"] = 2 * max(abs(v.x) for v in world_verts([o for o in CRE if "UpperArm" in o.name]) if v.z > 7.2)
    rep["pivots"] = {k: [round(c, 3) for c in v] for k, v in JP.items()}
    rep["joint_meta"] = {o.name: {k: o[k] for k in ("motor6d", "part0", "part1") if k in o} for o in JC.objects}
    rep["materials"] = {m.name: {k: (list(m[k]) if hasattr(m[k], "__len__") and not isinstance(m[k], str) else m[k])
                                 for k in m.keys()} for m in bpy.data.materials if m.name.startswith("Listener_")}
    rep["collections"] = {c.name: [ch.name for ch in c.children] + [o.name for o in c.objects][:3]
                          for c in [sc.collection] + list(sc.collection.children_recursive)}
    rep["scenes"] = [s.name for s in bpy.data.scenes]

# ---------------------------------------------------------------- views
if "views" in MODES:
    rig("Rig_Neutral")
    for cam in ("Cam_Front", "Cam_Side", "Cam_34", "Cam_Rear"):
        shoot(cam, f"{OUT}/{PFX}_{cam}.png", res=(600, 900))

if "close" in MODES:
    rig("Rig_Neutral")
    shoot(tmpcam("Tmp_Neck", (1.9, -2.9, 8.6), (0, -0.1, 7.95), lens=85), f"{OUT}/{PFX}_neck34.png", res=(800, 800))
    shoot(tmpcam("Tmp_NeckS", (3.4, -0.1, 8.1), (0, -0.05, 7.95), lens=85), f"{OUT}/{PFX}_neckside.png", res=(800, 800))
    shoot(tmpcam("Tmp_RibF", (0.9, -5.2, 6.3), (0, -0.2, 6.0), lens=50), f"{OUT}/{PFX}_ribfront.png", res=(800, 900))
    shoot("Cam_Ribs", f"{OUT}/{PFX}_ribs.png", res=(800, 900))
    shoot(tmpcam("Tmp_Hand", (0.2, -3.1, 2.7), (1.32, -0.3, 2.45), lens=70), f"{OUT}/{PFX}_hand.png", res=(700, 800))
    shoot(tmpcam("Tmp_Foot", (2.0, -2.4, 0.9), (0.6, -0.1, 0.45), lens=70), f"{OUT}/{PFX}_foot.png", res=(700, 700))

if "light" in MODES:
    for r in RIGS:
        rig(r)
        shoot("Cam_Hero", f"{OUT}/{PFX}_{r}.png", res=(700, 900))

if "fp" in MODES:  # player eye height 4.6, Roblox default vertical FOV 70
    rig("Rig_Facility")
    for d in (10, 20, 40):
        shoot(tmpcam("Tmp_FP", (0.8, -d, 4.6), (0, 0, 4.6), fov_v=70), f"{OUT}/{PFX}_fp{d}.png", res=(960, 540))

# ---------------------------------------------------------------- temporary articulation
PARENT = {"Chest": ("Pelvis", "Joint_Waist"), "Stump": ("Chest", "Joint_Neck")}
for s in "LR":
    PARENT.update({f"UpperArm_{s}": ("Chest", f"Joint_Shoulder_{s}"), f"Forearm_{s}": (f"UpperArm_{s}", f"Joint_Elbow_{s}"),
                   f"Hand_{s}": (f"Forearm_{s}", f"Joint_Wrist_{s}"), f"Thigh_{s}": ("Pelvis", f"Joint_Hip_{s}"),
                   f"Shin_{s}": (f"Thigh_{s}", f"Joint_Knee_{s}"), f"Foot_{s}": (f"Shin_{s}", f"Joint_Ankle_{s}")})
ORDER = ["Chest", "Stump"] + [f"{p}_{s}" for s in "LR" for p in ("UpperArm", "Forearm", "Hand", "Thigh", "Shin", "Foot")]
# Blender axes, degrees, about the rest joint axes. +X on Chest/Stump bends forward; -X swings a limb forward;
# +X on a shin flexes the knee further; +-Y on an arm is sideways (L: -Y abducts).
POSES = {
    "1_forward_bend": {"Chest": (28, 0, 0), "Stump": (12, 0, 0), "UpperArm_L": (-12, 0, 0), "UpperArm_R": (-12, 0, 0)},
    "2_listening": {"Chest": (14, 8, 10), "Stump": (22, -16, 8), "UpperArm_L": (-6, 0, 0), "Forearm_L": (-24, 0, 0),
                    "Hand_L": (-10, 0, 0), "UpperArm_R": (-6, 4, 0), "Thigh_R": (8, 0, 0), "Shin_R": (6, 0, 0)},
    "3_walk": {"Chest": (6, 0, 5), "Thigh_L": (-25, 0, 0), "Shin_L": (15, 0, 0), "Foot_L": (-8, 0, 0),
               "Thigh_R": (15, 0, 0), "Shin_R": (22, 0, 0), "Foot_R": (12, 0, 0),
               "UpperArm_L": (12, 0, 0), "UpperArm_R": (-12, 0, 0), "Forearm_R": (-10, 0, 0)},
    "4_hunt": {"Chest": (30, 0, -6), "Stump": (15, 0, 0), "Thigh_L": (-40, 0, 0), "Shin_L": (30, 0, 0), "Foot_L": (-15, 0, 0),
               "Thigh_R": (20, 0, 0), "Shin_R": (40, 0, 0), "Foot_R": (15, 0, 0), "UpperArm_L": (-2, 0, 0),
               "Forearm_L": (-8, 0, 0), "UpperArm_R": (8, 0, 0), "Forearm_R": (-6, 0, 0)},
    "5_shoulder_elbow": {"UpperArm_L": (-70, 0, 0), "Forearm_L": (-60, 0, 0), "Hand_L": (-20, 0, 0),
                         "UpperArm_R": (0, 35, 0), "Forearm_R": (-45, 0, 0)},
    "6_knee_ankle": {"Thigh_L": (-50, 0, 0), "Shin_L": (60, 0, 0), "Foot_L": (-30, 0, 0), "Shin_R": (12, 0, 0),
                     "Foot_R": (8, 0, 0)},
    "7_strike_reach": {"Chest": (22, 0, 0), "Stump": (10, 0, 0), "UpperArm_L": (-62, 0, 0), "Forearm_L": (-6, 0, 0),
                       "Hand_L": (-8, 0, 0), "UpperArm_R": (-30, 0, 0), "Forearm_R": (-20, 0, 0),
                       "Thigh_L": (-14, 0, 0), "Shin_L": (10, 0, 0)},
}

def obj(seg):
    return bpy.data.objects["Listener_" + seg]

def apply_pose(p):
    M = {"Pelvis": Matrix.Identity(4)}
    for seg in ORDER:
        par, jn = PARENT[seg]
        c = JP[jn]
        rx, ry, rz = p.get(seg, (0, 0, 0))
        local = Matrix.Translation(c) @ Euler((math.radians(rx), math.radians(ry), math.radians(rz))).to_matrix().to_4x4() \
            @ Matrix.Translation(-c)
        M[seg] = M[par] @ local
    for seg, m in M.items():
        obj(seg).matrix_world = m
    bpy.context.view_layer.update()
    # plant: the lowest foot touches the floor (root follows)
    low = min(v.z for v in world_verts([obj("Foot_L"), obj("Foot_R")]))
    for seg, m in M.items():
        obj(seg).matrix_world = Matrix.Translation((0, 0, -low)) @ m
    bpy.context.view_layer.update()
    return -low

def bvh(o, exclude_center=None, radius=0.0):
    mw = o.matrix_world
    vs = [mw @ v.co for v in o.data.vertices]
    polys = [list(p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs, polys), vs, polys

def overlaps(a, b, ignore=None, r=0.0):
    ta, va, pa = bvh(a)
    tb, vb, pb = bvh(b)
    n = 0
    for i, j in ta.overlap(tb):
        if ignore is not None:
            ca = sum((va[k] for k in pa[i]), V()) / len(pa[i])
            cb = sum((vb[k] for k in pb[j]), V()) / len(pb[j])
            if (ca - ignore).length < r and (cb - ignore).length < r:
                continue
        n += 1
    return n

def collision_report():
    segs = ["Pelvis"] + ORDER
    adj = {(PARENT[s][0], s) for s in ORDER} | {(s, PARENT[s][0]) for s in ORDER}
    res = {}
    for i, a in enumerate(segs):
        for b in segs[i + 1:]:
            if (a, b) in adj:
                jn = PARENT[b][1] if PARENT.get(b, (None,))[0] == a else PARENT[a][1]
                piv = obj(b).matrix_world @ JP[jn] if PARENT.get(b, (None,))[0] == a else obj(a).matrix_world @ JP[jn]
                n = overlaps(obj(a), obj(b), ignore=piv, r=0.32)
                if n:
                    res[f"{a}~{b} (beyond 0.32 of joint)"] = n
            else:
                n = overlaps(obj(a), obj(b))
                if n:
                    res[f"{a}~{b}"] = n
    return res

def reset():
    for o in CRE:
        o.matrix_world = Matrix.Identity(4)
    bpy.context.view_layer.update()

if "poses" in MODES:
    rig("Rig_Neutral")
    rep["rest_collisions"] = collision_report()
    rep["poses"] = {}
    side = tmpcam("Tmp_PoseSide", (11, -0.6, 4.6), (0, -0.6, 4.4), lens=50, ortho=10.5)
    side.data.type = "ORTHO"
    q34 = tmpcam("Tmp_Pose34", (7.5, -8.5, 6.4), (0, -0.6, 4.3), lens=50)
    for name, p in POSES.items():
        lift = apply_pose(p)
        env = envelope()
        hand = envelope([obj("Hand_L"), obj("Hand_R")])
        rep["poses"][name] = dict(drop=round(lift, 3), top=round(env["top"], 2), half_x=round(env["half_x"], 2),
                                  radial=round(env["radial"], 2), front=round(env["front"], 2),
                                  hand_front=round(hand["front"], 2), collisions=collision_report())
        shoot(side, f"{OUT}/{PFX}_pose{name}_side.png", res=(520, 640))
        shoot(q34, f"{OUT}/{PFX}_pose{name}_34.png", res=(520, 640))
    reset()
    rep["neutral_restored"] = all(o.matrix_world == Matrix.Identity(4) for o in CRE)
    rep["tendon_owners"] = {o.name: sum(1 for p in o.data.polygons
                                        if o.material_slots[p.material_index].material.name.endswith("Tendon"))
                            for o in CRE}

print("REVIEW_REPORT " + json.dumps(rep, default=str))
