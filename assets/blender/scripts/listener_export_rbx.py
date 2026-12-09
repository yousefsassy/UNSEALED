# Local Roblox exports for the Listener. Never saves the .blend and never uploads anything.
# Run: blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_export_rbx.py -- assets/export
# Writes:
#   Listener.fbx                 15 rigid meshes, no armature (the proven M4 import path); one material each
#   Listener_Rig.json            MeshPart rest CFrames, Motor6D Part0/Part1/C0/C1, unit and axis mapping, self-test poses
#   anim/Listener_<Clip>.rbxmx   one KeyframeSequence per clip: every frame a Keyframe, Linear poses, markers
# Mapping: Roblox (x, y, z) = (-x_b, z_b, y_b) (a rotation, det +1); 1 Blender unit = 1 stud. Blender front -Y = Roblox -Z.
# Motor6D: J = CFrame.new(pivot) with world axes at rest; C0 = Part0.CFrame:Inverse() * J, C1 = Part1.CFrame:Inverse() * J.
# Pose.CFrame (= Motor6D.Transform) = J^-1 * (S_parent^-1 * S_child) * J, where S is a segment's world delta from rest.
import bpy, sys, os, json, math
from mathutils import Vector as V, Matrix

OUT = sys.argv[sys.argv.index("--") + 1:][0]
os.makedirs(os.path.join(OUT, "anim"), exist_ok=True)
sc = bpy.data.scenes["Listener"]
for w in bpy.context.window_manager.windows:
    w.scene = sc
arm = bpy.data.objects["Listener_Rig"]
bones = arm.data.bones
CRE = sorted(bpy.data.collections["Listener_Creature"].objects, key=lambda o: o.name)
A = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
Ai = A.inverted()
PARENT = {b.name: b.parent.name for b in bones if b.parent}
ORDER = [b.name for b in bones]  # edit order is parent-first
HRP_CF = Matrix.Translation((0, 4.5, 0))  # HipHeight 2.5 + half of the 4-stud root height

def r(x, n=5):
    return round(x, n) + 0.0

def cf(M):
    """4x4 -> Roblox CFrame components (x, y, z, R00..R22)."""
    return [r(M[0][3]), r(M[1][3]), r(M[2][3])] + [r(M[i][j], 6) for i in range(3) for j in range(3)]

def to_rbx(M):
    return A @ M @ Ai

# ---------------------------------------------------------------- rest parts and joints
arm.animation_data.action = None
for pb in arm.pose.bones:
    pb.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()
center, size = {}, {}
for o in CRE:
    vs = [v.co for v in o.data.vertices]
    mn = V([min(v[i] for v in vs) for i in range(3)])
    mx = V([max(v[i] for v in vs) for i in range(3)])
    center[o.name] = (mn + mx) / 2
    size[o.name] = [r(mx.x - mn.x, 4), r(mx.z - mn.z, 4), r(mx.y - mn.y, 4)]  # Roblox X, Y, Z
PART = {"HumanoidRootPart": HRP_CF}
for o in CRE:
    PART[o.name] = Matrix.Translation(A @ center[o.name])
joints = []
for name in ORDER:
    if name == "HumanoidRootPart":
        continue
    b = bones[name]
    J = Matrix.Translation(A @ b.head_local)
    p0 = PARENT[name]
    joints.append(dict(motor6d=b["motor6d"], part0=p0, part1=name, pivot=[r(x) for x in A @ b.head_local],
                       pivot_blender=[r(x) for x in b.head_local],
                       C0=cf(PART[p0].inverted() @ J), C1=cf(PART[name].inverted() @ J)))
rig = dict(units="1 Blender unit = 1 stud", axes="Roblox (x,y,z) = (-x_b, z_b, y_b); front -Z",
           model_origin="floor centre (0,0,0) = Blender origin", humanoid=dict(RigType="R15", HipHeight=2.5,
           RequiresNeck=False, root="HumanoidRootPart 3x4x2 at (0,4.5,0), the only colliding part"),
           parts={n: dict(cframe=cf(M), size=size.get(n, [3, 4, 2])) for n, M in PART.items()}, joints=joints)

# ---------------------------------------------------------------- clips
STYLE = '<token name="EasingDirection">0</token><token name="EasingStyle">0</token>'  # In, Linear
PRIO = {"Idle": 0, "Movement": 1, "Action": 2, "Action2": 3, "Action3": 4, "Action4": 5, "Core": 1000}
KIDS = {}
for c, p in PARENT.items():
    KIDS.setdefault(p, []).append(c)

def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def sample(f):
    sc.frame_set(f)
    S = {n: (arm.matrix_world @ arm.pose.bones[n].matrix @ bones[n].matrix_local.inverted()) for n in ORDER}
    out = {}
    for n in ORDER:
        if n == "HumanoidRootPart":
            continue
        D = S[PARENT[n]].inverted() @ S[n]
        p = bones[n].head_local
        Tb = Matrix.Translation(-p) @ D @ Matrix.Translation(p)
        out[n] = to_rbx(Tb)
    return out, S

def selftest(S):
    """Expected part CFrames relative to the HumanoidRootPart for a sampled frame (for the Studio proxy check)."""
    return {o.name: cf(HRP_CF.inverted() @ to_rbx(S[o.name]) @ PART[o.name]) for o in CRE}

ref = [0]
def item(cls, props, kids=""):
    ref[0] += 1
    return f'<Item class="{cls}" referent="RBX{ref[0]}"><Properties>{props}</Properties>{kids}</Item>'

def cframe_xml(c):
    tags = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    return '<CoordinateFrame name="CFrame">' + "".join(f"<{t}>{v}</{t}>" for t, v in zip(tags, c)) + "</CoordinateFrame>"

def pose_xml(name, T):
    kids = "".join(pose_xml(k, T) for k in KIDS.get(name, []))
    c = cf(T[name]) if name in T else [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]
    w = 1 if name in T else 0
    return item("Pose", f'<string name="Name">{name}</string>{cframe_xml(c)}{STYLE}<float name="Weight">{w}</float>', kids)

report, compact = {}, {}
rig["selftest"] = {}
for act in [a for a in bpy.data.actions if "roblox" in a]:
    m = json.loads(act["roblox"])
    arm.animation_data.action = act
    n = round(m["length"] * m["fps"])
    marks = {}
    for pm in act.pose_markers:
        marks.setdefault(pm.frame, []).append(pm.name)
    kfs, data = [], []
    maxstep = 0.0
    prev = None
    for f in range(n + 1):
        T, S = sample(f)
        inner = pose_xml("HumanoidRootPart", T)
        for mk in marks.get(f, []):
            inner += item("KeyframeMarker", f'<string name="Name">{esc(mk)}</string><string name="Value"></string>')
        kfs.append(item("Keyframe", f'<string name="Name">Keyframe</string><float name="Time">{r(f / m["fps"])}</float>', inner))
        data.append({k: cf(v) for k, v in T.items()})
        if prev:
            for k in T:
                q0, q1 = prev[k].to_quaternion(), T[k].to_quaternion()
                maxstep = max(maxstep, math.degrees(q0.rotation_difference(q1).angle))
        prev = T
        if f in (0, n // 3, (2 * n) // 3):
            rig["selftest"].setdefault(act.name, {})[str(r(f / m["fps"]))] = selftest(S)
    root = item("KeyframeSequence", f'<string name="Name">Listener_{act.name}</string>'
                f'<bool name="Loop">{"true" if m["loop"] else "false"}</bool><token name="Priority">{PRIO[m["priority"]]}</token>',
                "".join(kfs))
    path = os.path.join(OUT, "anim", f"Listener_{act.name}.rbxmx")
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + root + "</roblox>")
    compact[act.name] = dict(loop=m["loop"], priority=m["priority"], fps=m["fps"], frames=data,
                             markers={str(k): v for k, v in marks.items()})
    report[act.name] = dict(keyframes=n + 1, poses_per_keyframe=len(ORDER), bytes=os.path.getsize(path),
                            max_step_deg=round(maxstep, 2), loop=m["loop"], priority=m["priority"],
                            markers={pm.name: r(pm.frame / m["fps"], 3) for pm in act.pose_markers})
json.dump(rig, open(os.path.join(OUT, "Listener_Rig.json"), "w"), indent=1)
json.dump(compact, open(os.path.join(OUT, "anim", "Listener_Clips.json"), "w"), separators=(",", ":"))

# ---------------------------------------------------------------- FBX (rest pose, meshes only)
arm.animation_data.action = None
for pb in arm.pose.bones:
    pb.matrix_basis = Matrix.Identity(4)
sc.frame_set(0)
bpy.context.view_layer.update()
for o in bpy.context.view_layer.objects:
    o.select_set(o in CRE)
bpy.context.view_layer.objects.active = CRE[0]
fbx = os.path.join(OUT, "Listener.fbx")
bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
                         axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="STRIP",
                         embed_textures=False, use_mesh_modifiers=True, mesh_smooth_type="FACE")
report["fbx"] = dict(path=fbx, bytes=os.path.getsize(fbx), meshes=len(CRE))
print("EXPORT_REPORT " + json.dumps(report))
