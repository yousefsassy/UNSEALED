# Builds Listener_Rigged.blend from the approved Listener.blend: shared UV atlas, original baked albedo,
# rigid armature (one bone per segment, meshes bone-parented, no skinning). Never saves over the source.
# Run: blender -b assets/blender/Listener.blend --python assets/blender/scripts/listener_rig.py -- \
#        assets/blender/Listener_Rigged.blend assets/textures/Listener_Albedo.png <review_dir>
# The albedo is composited in numpy from four Cycles EMIT bake passes (flat colour, position, AO, cavity/joint),
# so every procedural layer is plain, reproducible code below (fixed seeds). No lighting is baked.
import bpy, bmesh, math, sys, os, json
import numpy as np
from mathutils import Vector as V, Matrix

args = sys.argv[sys.argv.index("--") + 1:]
OUT_BLEND, OUT_PNG, REVIEW = args[0], args[1], args[2]
RES = 1024
os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
os.makedirs(REVIEW, exist_ok=True)

sc = bpy.data.scenes["Listener"]
for w in bpy.context.window_manager.windows:
    w.scene = sc
sc.render.fps = 30
CRE = sorted(bpy.data.collections["Listener_Creature"].objects, key=lambda o: o.name)
JC = bpy.data.collections["Articulation_Reference_NotExported"]
JOINTS = {o.name: dict(pivot=o.location.copy(), part0=o["part0"], part1=o["part1"], motor6d=o["motor6d"]) for o in JC.objects}
ROOT_PIVOT = V((0, 0, 4.5))  # HumanoidRootPart centre: 3x4x2 collider, HipHeight 2.5
rep = {}

def select_only(objs, active):
    bpy.ops.object.mode_set(mode="OBJECT") if bpy.context.object and bpy.context.object.mode != "OBJECT" else None
    for o in bpy.context.view_layer.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = active

# ---------------------------------------------------------------- 1. UV atlas (one shared 0-1 space)
def unwrap(selected_only=False):
    select_only(CRE, CRE[0])
    bpy.ops.object.mode_set(mode="EDIT")
    if not selected_only:
        bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(30 if selected_only else 58), island_margin=0.0, area_weight=0.0,
                             correct_aspect=True, scale_to_bounds=False)
    rep["uv_slivers"] = sum(1 for o in CRE for p in o.data.polygons if p.area < 5e-4)
    for o in CRE:  # sliver faces (< 0.0005 stud^2, mirror-seam micro quads) join a neighbour's island, never their own
        bm = bmesh.from_edit_mesh(o.data)
        uvl = bm.loops.layers.uv.active
        for f in bm.faces:
            if f.calc_area() >= 5e-4:
                continue
            nf = next((g for e in f.edges for g in e.link_faces if g is not f and g.calc_area() >= 5e-4), None)
            if nf is None:
                continue
            for l in f.loops:
                src = min(nf.loops, key=lambda m: (m.vert.co - l.vert.co).length)
                l[uvl].uv = src[uvl].uv.copy()
        bmesh.update_edit_mesh(o.data)
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=0.0025, shape_method="CONCAVE")
    bpy.ops.object.mode_set(mode="OBJECT")

def uv_metrics():
    """Texel density per mesh, coverage and overlaps, by rasterising every UV triangle at RES (pixel centres)."""
    tris, own, dens = [], [], {}
    for o in CRE:
        me = o.data
        me.calc_loop_triangles()
        uv = me.uv_layers["UVMap"].data
        ua = wa = 0.0
        for t in me.loop_triangles:
            a, b, c = (uv[l].uv for l in t.loops)
            tris.append((a.x, a.y, b.x, b.y, c.x, c.y))
            own.append((o.name, t.polygon_index))
            ua += abs((b - a).cross(c - a)) / 2
            wa += t.area
        dens[o.name] = round(math.sqrt(ua / wa) * RES, 1)  # px per stud
    T = np.array(tris) * RES
    owner = np.full((RES, RES), -1, np.int32)
    over = np.zeros((RES, RES), bool)
    bad = set()
    eps = 1e-4
    for k, (x0, y0, x1, y1, x2, y2) in enumerate(T):
        xa, xb = int(max(0, math.floor(min(x0, x1, x2)))), int(min(RES - 1, math.ceil(max(x0, x1, x2))))
        ya, yb = int(max(0, math.floor(min(y0, y1, y2)))), int(min(RES - 1, math.ceil(max(y0, y1, y2))))
        d = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if xb < xa or yb < ya or abs(d) < 1e-12:
            continue
        px, py = np.meshgrid(np.arange(xa, xb + 1) + 0.5, np.arange(ya, yb + 1) + 0.5)
        l0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) / d
        l1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) / d
        inside = (l0 > eps) & (l1 > eps) & (1 - l0 - l1 > eps)
        sub = owner[ya:yb + 1, xa:xb + 1]
        hit = inside & (sub >= 0)
        if hit.any():
            over[ya:yb + 1, xa:xb + 1] |= hit
            bad.add(own[k])
            bad.update(own[i] for i in np.unique(sub[hit]))
        sub[inside] = k
    inb = T.min() >= -1e-6 and T.max() <= RES + 1e-6
    v = list(dens.values())
    return dict(px_per_stud=dens, density_spread=round(max(v) / min(v), 3), coverage=round(float((owner >= 0).mean()), 3),
                overlap_px=int(over.sum()), in_0_1=bool(inb), uv_tris=len(T)), bad

unwrap()
for attempt in range(3):  # a folded chart: re-split only its overlapping faces, then repack everything
    m, bad = uv_metrics()
    rep.setdefault("uv_overlap_history", []).append(m["overlap_px"])
    if not bad:
        break
    for o in CRE:
        sel = {pi for n, pi in bad if n == o.name}
        for p in o.data.polygons:
            p.select = p.index in sel
    unwrap(selected_only=True)
rep["uv"], _bad = uv_metrics()
rep["uv_overlap_faces"] = sorted(_bad)

# ---------------------------------------------------------------- 2. joint proximity attribute (darker joints)
CHILD_PIVOTS = {}
for j in JOINTS.values():
    CHILD_PIVOTS.setdefault(j["part0"], []).append(j["pivot"])
    CHILD_PIVOTS.setdefault(j["part1"], []).append(j["pivot"])
for o in CRE:
    me = o.data
    a = me.attributes.get("joint_prox") or me.attributes.new("joint_prox", "FLOAT", "POINT")
    piv = CHILD_PIVOTS.get(o.name, [])
    for v, d in zip(me.vertices, a.data):
        dist = min(((v.co - p).length for p in piv), default=9)
        d.value = max(0.0, 1 - dist / 0.42) ** 1.6

# ---------------------------------------------------------------- 3. flat render (before) for the comparison
for r in ("Rig_Neutral", "Rig_Backlit", "Rig_Facility", "Rig_Containment"):
    bpy.data.collections[r].hide_render = r != "Rig_Neutral"
JC.hide_render = True
bpy.data.collections["Scale_Reference_NotExported"].hide_render = True

def shoot(cam, path, res):
    sc.camera = bpy.data.objects[cam]
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.resolution_percentage = 100
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True, scene=sc.name)

def closecam(name, pos, tgt, lens):
    cam = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    sc.collection.objects.link(cam)
    cam.location = V(pos)
    cam.rotation_euler = (V(tgt) - V(pos)).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    return cam

CLOSE = [closecam("Tmp_CloseRibs", (2.2, -3.4, 6.6), (0.1, 0.0, 6.1), 45),
         closecam("Tmp_CloseLimb", (2.6, -2.6, 2.6), (0.9, -0.1, 2.4), 45)]
for cam in ("Cam_34", "Cam_Front"):
    shoot(cam, f"{REVIEW}/flat_{cam}.png", (600, 900))
for cam in CLOSE:
    shoot(cam.name, f"{REVIEW}/flat_{cam.name}.png", (700, 700))

# ---------------------------------------------------------------- 4. bake passes (Cycles EMIT)
FLAT = {m.name: tuple(next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value)[:3]
        for m in {s.material for o in CRE for s in o.material_slots}}
KIND = {n: ("dark" if "Slate" in n else "tendon" if "Tendon" in n else "bone") for n in FLAT}
rep["flat_linear"] = {k: [round(c, 4) for c in v] for k, v in FLAT.items()}
eng = sc.render.engine
try:
    sc.render.engine = "CYCLES"
except TypeError as e:
    raise SystemExit(f"no Cycles: {e}")
sc.cycles.device = "CPU"
sc.render.bake.margin = 4  # ~2.5 px island gaps: 4 px extend covers them without reaching far
sc.render.bake.margin_type = "EXTEND"
sc.render.bake.use_clear = True
sc.render.bake.target = "IMAGE_TEXTURES"
pres = bpy.data.collections["Presentation_NotExported"]
pres.hide_render = True  # floor and lights never occlude the bake

def pass_image(name):
    im = bpy.data.images.new(name, RES, RES, alpha=True, float_buffer=True)
    im.colorspace_settings.name = "Non-Color"
    return im

def bake_pass(name, build, samples):
    im = pass_image(name)
    for m in FLAT:
        mat = bpy.data.materials[m]
        nt = mat.node_tree
        out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output)
        em = nt.nodes.new("ShaderNodeEmission")
        em.inputs["Strength"].default_value = 1.0
        build(nt, em, m)
        old = [l for l in nt.links if l.to_node == out and l.to_socket.name == "Surface"]
        keep = old[0].from_socket if old else None
        for l in old:
            nt.links.remove(l)
        nt.links.new(em.outputs[0], out.inputs["Surface"])
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = im
        nt.nodes.active = tex
        mat["_tmp"] = [em.name, tex.name] + ([keep.node.name, keep.name] if keep else [])
    sc.cycles.samples = samples
    select_only(CRE, CRE[0])
    bpy.ops.object.bake(type="EMIT")
    for m in FLAT:  # restore the flat material exactly
        mat = bpy.data.materials[m]
        nt = mat.node_tree
        t = mat["_tmp"]
        out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output)
        for nn in [x for x in nt.nodes if x.name in t[:2] or x.get("_tmp_node")]:
            nt.nodes.remove(nn)
        if len(t) > 2:
            nt.links.new(nt.nodes[t[2]].outputs[t[3]], out.inputs["Surface"])
        del mat["_tmp"]
    a = np.empty(RES * RES * 4, np.float32)
    im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(RES, RES, 4)

def tag(n):
    n["_tmp_node"] = True
    return n

def b_flat(nt, em, m):
    em.inputs["Color"].default_value = (*FLAT[m], 1)

def b_pos(nt, em, m):
    g = tag(nt.nodes.new("ShaderNodeNewGeometry"))
    nt.links.new(g.outputs["Position"], em.inputs["Color"])

def b_ao(nt, em, m):
    ao = tag(nt.nodes.new("ShaderNodeAmbientOcclusion"))
    ao.samples = 16
    ao.only_local = False
    ao.inputs["Distance"].default_value = 0.35
    nt.links.new(ao.outputs["AO"], em.inputs["Color"])

def b_cav(nt, em, m):
    g = tag(nt.nodes.new("ShaderNodeNewGeometry"))
    at = tag(nt.nodes.new("ShaderNodeAttribute"))
    at.attribute_type = "GEOMETRY"
    at.attribute_name = "joint_prox"
    cc = tag(nt.nodes.new("ShaderNodeCombineColor"))
    nt.links.new(g.outputs["Pointiness"], cc.inputs[0])
    nt.links.new(at.outputs["Fac"], cc.inputs[1])
    nt.links.new(cc.outputs[0], em.inputs["Color"])

P_FLAT = bake_pass("_flat", b_flat, 4)
P_POS = bake_pass("_pos", b_pos, 1)
P_AO = bake_pass("_ao", b_ao, 64)
P_CAV = bake_pass("_cav", b_cav, 4)

# ---------------------------------------------------------------- 5. composite (linear), fixed-seed value noise
def vnoise(p, seed):
    """Vectorised 3D value noise in [-1, 1] (trilinear, smoothstep), deterministic per seed."""
    rng = np.random.default_rng(seed)
    perm = rng.permutation(256)
    vals = rng.uniform(-1, 1, 256)
    i = np.floor(p).astype(np.int64)
    f = p - i
    f = f * f * (3 - 2 * f)
    def h(dx, dy, dz):
        return vals[perm[(perm[(perm[(i[:, 0] + dx) & 255] + i[:, 1] + dy) & 255] + i[:, 2] + dz) & 255]]
    x0 = h(0, 0, 0) * (1 - f[:, 0]) + h(1, 0, 0) * f[:, 0]
    x1 = h(0, 1, 0) * (1 - f[:, 0]) + h(1, 1, 0) * f[:, 0]
    x2 = h(0, 0, 1) * (1 - f[:, 0]) + h(1, 0, 1) * f[:, 0]
    x3 = h(0, 1, 1) * (1 - f[:, 0]) + h(1, 1, 1) * f[:, 0]
    y0 = x0 * (1 - f[:, 1]) + x1 * f[:, 1]
    y1 = x2 * (1 - f[:, 1]) + x3 * f[:, 1]
    return y0 * (1 - f[:, 2]) + y1 * f[:, 2]

def fbm(p, seed, octaves=4):
    s, amp, tot = 0.0, 1.0, 0.0
    for o in range(octaves):
        s = s + amp * vnoise(p * (2 ** o), seed + o)
        tot += amp
        amp *= 0.5
    return s / tot

def sstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

mask = P_FLAT[..., 3] > 0.5
flat = P_FLAT[..., :3][mask]
pos = P_POS[..., :3][mask].astype(np.float64)
ao = P_AO[..., 0][mask]
pt = P_CAV[..., 0][mask]
jp = P_CAV[..., 1][mask]
names = list(FLAT)
dist = np.stack([np.abs(flat - np.array(FLAT[n])).sum(1) for n in names], 1)
kind = np.array([KIND[n] for n in names])[dist.argmin(1)]
c = flat.astype(np.float64).copy()

macro = fbm(pos * 0.8, 11)
tint = fbm(pos * 0.5 + 7.3, 21)
stain = sstep(0.18, 0.55, fbm(pos * 1.6 + 3.1, 31))
mineral = sstep(0.30, 0.62, fbm(pos * 4.5 + 9.7, 41, 5))
grain = vnoise(pos * np.array([7.0, 7.0, 1.3]), 51) * 0.6 + vnoise(pos * np.array([16.0, 16.0, 3.0]), 52) * 0.4
pits = sstep(0.55, 0.75, vnoise(pos * 34.0, 61))
fib = vnoise(pos * np.array([14.0, 14.0, 2.0]), 71)
cav = np.clip((0.5 - pt) * 7, 0, 1)
edge = np.clip((pt - 0.5) * 7, 0, 1)
DARK = np.array(FLAT[next(n for n in names if KIND[n] == "dark")])

bone, dark, ten = kind == "bone", kind == "dark", kind == "tendon"
warm, cool = np.array([1.05, 1.0, 0.93]), np.array([0.95, 0.98, 1.03])
t = (tint * 0.5 + 0.5)[:, None]
c[bone] *= (warm * (1 - t[bone]) + cool * t[bone]) * (1 + 0.15 * macro[bone])[:, None]
c[bone] *= (1 + 0.05 * grain[bone])[:, None]
c[bone] = c[bone] * (1 - 0.6 * stain[bone, None]) + c[bone] * np.array([0.78, 0.73, 0.66]) * 0.6 * stain[bone, None]
chalk = np.array([0.30, 0.29, 0.265])  # pale mineral crust (sRGB ~150,148,140)
mw = (0.48 * mineral * (0.5 + 0.5 * edge))[bone, None]
c[bone] = c[bone] * (1 - mw) + chalk * mw
c[bone] *= (1 - 0.16 * pits[bone])[:, None]
c[dark] *= (1 + 0.08 * macro[dark] + 0.05 * grain[dark])[:, None]
c[dark] = c[dark] * (1 - 0.12 * mineral[dark, None]) + chalk * 0.45 * 0.12 * mineral[dark, None]
grey = c[ten].mean(1, keepdims=True)
c[ten] = c[ten] * 0.7 + grey * 0.3  # desaturated dried tendon
c[ten] *= (1 + 0.10 * fib[ten] + 0.05 * macro[ten])[:, None]
c *= (1 - 0.40 * cav)[:, None] * (1 + 0.10 * edge * (kind != "dark"))[:, None]
c *= (0.42 + 0.58 * np.clip(ao, 0, 1))[:, None]
jw = (0.55 * jp * (kind != "dark"))[:, None]
c = c * (1 - jw) + DARK * 0.95 * jw
c = np.clip(c, 0, 1)

def to_srgb(x):
    return np.where(x <= 0.0031308, 12.92 * x, 1.055 * np.power(x, 1 / 2.4) - 0.055)

img = np.zeros((RES, RES, 4), np.float32)
img[..., 3] = 1.0
fill = to_srgb(np.array(FLAT[next(n for n in names if KIND[n] == "bone")]))
img[..., :3] = fill  # unused texels: neutral bone, never black, so mip/bilinear bleed stays invisible
img[..., :3][mask] = to_srgb(c)
alb = bpy.data.images.new("Listener_Albedo", RES, RES, alpha=False)
alb.colorspace_settings.name = "sRGB"
alb.pixels.foreach_set(img.ravel())
alb.filepath_raw = os.path.abspath(OUT_PNG)
alb.file_format = "PNG"
alb.save()
alb.source = "FILE"
alb.filepath = bpy.path.relpath(os.path.abspath(OUT_PNG), start=os.path.dirname(os.path.abspath(OUT_BLEND)))
alb.reload()
rep["albedo"] = dict(path=OUT_PNG, res=RES, mean_srgb_bone=[round(float(x) * 255) for x in to_srgb(c[bone]).mean(0)],
                     mean_srgb_all=[round(float(x) * 255) for x in to_srgb(c).mean(0)],
                     p5_p95_luma=[round(float(np.percentile(to_srgb(c).mean(1), q)) * 255) for q in (5, 95)],
                     texel_kinds={k: int((kind == k).sum()) for k in ("bone", "dark", "tendon")})

# ---------------------------------------------------------------- 6. one material per mesh (Roblox: one SurfaceAppearance)
sc.render.engine = eng
pres.hide_render = False
mat = bpy.data.materials.new("Listener_SurfaceAppearance_Albedo")
mat.use_nodes = True
nt = mat.node_tree
bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
tx = nt.nodes.new("ShaderNodeTexImage")
tx.image = alb
tx.interpolation = "Linear"
nt.links.new(tx.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.85
bsdf.inputs["Metallic"].default_value = 0.0
for o in CRE:
    o.data.materials.clear()
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.material_index = 0
for n in FLAT:
    bpy.data.materials[n].use_fake_user = False
for cam in ("Cam_34", "Cam_Front"):
    shoot(cam, f"{REVIEW}/tex_{cam}.png", (600, 900))
for cam in CLOSE:
    shoot(cam.name, f"{REVIEW}/tex_{cam.name}.png", (700, 700))
    bpy.data.objects.remove(cam)

# ---------------------------------------------------------------- 7. rigid armature
coll = bpy.data.collections.get("Listener_Rig") or bpy.data.collections.new("Listener_Rig")
if coll.name not in sc.collection.children:
    sc.collection.children.link(coll)
arm_data = bpy.data.armatures.new("Listener_Rig")
arm = bpy.data.objects.new("Listener_Rig", arm_data)
coll.objects.link(arm)
arm_data.display_type = "OCTAHEDRAL"
arm.show_in_front = True

by_child = {j["part1"]: (jn, j) for jn, j in JOINTS.items()}
TAILS = {"Listener_Pelvis": V((0, 0.42, 4.98)), "Listener_Stump": V((0.12, 0.10, 8.33)),
         "Listener_Hand_L": V((1.15, -0.45, 1.90)), "Listener_Hand_R": V((-1.15, -0.45, 1.90)),
         "Listener_Foot_L": V((0.60, -0.60, 0.05)), "Listener_Foot_R": V((-0.60, -0.60, 0.05))}
CHILD_OF = {}
for jn, j in JOINTS.items():
    CHILD_OF.setdefault(j["part0"], []).append(j["part1"])
bones = [("HumanoidRootPart", V((0, 0, 2.5)), V((0, 0, 6.5)), None),
         ("Listener_Pelvis", ROOT_PIVOT, TAILS["Listener_Pelvis"], "HumanoidRootPart")]
order = ["Listener_Pelvis"]
i = 0
while i < len(order):
    for ch in sorted(CHILD_OF.get(order[i], [])):
        jn, j = by_child[ch]
        kids = CHILD_OF.get(ch, [])
        tail = TAILS.get(ch) or JOINTS[by_child[kids[0]][0]]["pivot"]
        bones.append((ch, j["pivot"], tail, j["part0"]))
        order.append(ch)
    i += 1

select_only([arm], arm)
bpy.ops.object.mode_set(mode="EDIT")
for name, head, tail, parent in bones:
    eb = arm_data.edit_bones.new(name)
    eb.head, eb.tail = head, tail
    eb.align_roll(V((0, -1, 0)))  # local Z toward the creature's front wherever the bone direction allows
    eb.use_deform = False
    eb.use_connect = False
    if parent:
        eb.parent = arm_data.edit_bones[parent]
bpy.ops.object.mode_set(mode="OBJECT")
for name, head, tail, parent in bones:
    b = arm_data.bones[name]
    if name == "HumanoidRootPart":
        b["role"] = "Humanoid root collider 3x4x2, HipHeight 2.5, never animated"
        continue
    jn, j = (("Joint_Root", dict(motor6d="Root", part0="HumanoidRootPart")) if name == "Listener_Pelvis"
             else by_child[name])
    b["motor6d"] = j["motor6d"]
    b["part0"] = j["part0"]
    b["pivot_blender"] = list(head)
    b["pivot_roblox"] = [-head.x, head.z, head.y]
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"

for o in CRE:  # rigid bone parenting, world transform unchanged (identity)
    b = arm_data.bones[o.name]
    o.parent = arm
    o.parent_type = "BONE"
    o.parent_bone = o.name
    o.matrix_parent_inverse = (arm.matrix_world @ b.matrix_local @ Matrix.Translation((0, b.length, 0))).inverted()
    o.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()
rep["rest_identity"] = all(max(abs(x) for r in (o.matrix_world - Matrix.Identity(4)) for x in r) < 1e-5 for o in CRE)

hrp = bpy.data.objects.new("HumanoidRootPart_Proxy_NotExported", bpy.data.meshes.new("HRP_Proxy"))
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(3, 2, 4), verts=bm.verts)  # Roblox 3x4x2 (X, Y up, Z) = Blender (3, 2, 4)
bmesh.ops.translate(bm, vec=(0, 0, 4.5), verts=bm.verts)
bm.to_mesh(hrp.data)
bm.free()
hrp.display_type = "WIRE"
hrp.hide_render = True
nx = bpy.data.collections.get("Rig_Reference_NotExported") or bpy.data.collections.new("Rig_Reference_NotExported")
if nx.name not in sc.collection.children:
    sc.collection.children.link(nx)
nx.objects.link(hrp)

rep["bones"] = [dict(name=n, parent=p, head=[round(x, 3) for x in h], tail=[round(x, 3) for x in t]) for n, h, t, p in bones]
rep["tris"] = sum(len(o.data.polygons) and sum(len(p.vertices) - 2 for p in o.data.polygons) for o in CRE)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(OUT_BLEND), compress=True, relative_remap=True)
print("RIG_REPORT " + json.dumps(rep, default=str))
