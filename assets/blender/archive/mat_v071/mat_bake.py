"""UNSEALED hero equipment bake (#071): unique UVs, Cycles mask bakes, layered aged paint, SurfaceAppearance maps.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/mat_bake.py -- <Asset> [...]      (Assets: see RECIPES)
Reads assets/blender/kit/Kit_<Family>.blend through a library load (the source file is never written).
Writes versioned candidates only:
  assets/blender/materials/Bake_<Asset>_v071.blend      work file: re-unwrapped copies + preview materials
  assets/textures/bakes/<Asset>_v071/<Asset>_<Part>_{Color,Normal,Roughness,Metalness}.png (+ masks/, clean/)
  assets/export/kit_v071/Kit_<Asset>_v071.fbx           re-unwrapped meshes (not uploaded)
  assets/textures/bakes/<Asset>_v071/report.json        UV, texel density, map checks, memory
Colour = final albedo at the reference tint encoded for TintMask: alpha = how much paint shows; rgb = F / lerp(1, tint, alpha),
so SurfaceAppearance.Color = tint reproduces F exactly and other tints recolour only the paint (docs/MATERIAL_STANDARD.md).
"""

import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402  (read-only reuse: validate, check_fbx)
import mat_lib as M  # noqa: E402
import mat_tile as T  # noqa: E402

KIT = os.path.join(M.ROOT, "assets", "blender", "kit")
VER = "v071"
HIDDEN_SCALE = 0.12  # back faces of wall boxes and undersides of floor units get ~1/8 of the texel density
MARGIN_PX = 10  # island spacing at the output size (bake padding fills half of it on each side)

# Part recipe: tint_ref = proposed SurfaceAppearance.Color; paint = neutral paint linear value before the tint;
# cover = target fraction of the visible texels for each wear layer (percentile thresholds, so results stay predictable).
PAINT = {"paint": 0.25, "grime": 1.0, "dust": 1.0, "chip_cover": 0.012, "rim_cover": 0.03, "rust_cover": 0.006, "streak": 1.0}
RECIPES = {
    "JunctionBox": {"family": "Junctionbox", "collection": "Kit_JunctionBox", "mount": "wall", "px": 1024,
                    "parts": {"Body": PAINT | {"tint_ref": "#989488"},
                              "Trim": PAINT | {"tint_ref": "#686B6E", "chip_cover": 0.02, "rim_cover": 0.04}}},
    "Transformer": {"family": "Transformer", "collection": "Kit_Transformer", "mount": "floor", "px": 1024,
                    "parts": {"Body": PAINT | {"tint_ref": "#8C9684", "rust_cover": 0.01}}},
    "Switchgear": {"family": "Switchgear", "collection": "Kit_Switchgear", "mount": "floor", "px": 1024,
                   "parts": {"Body": PAINT | {"tint_ref": "#8A9682"}}},
}


# ---------------------------------------------------------------- scene and UVs


def load_asset(rec):
    with bpy.data.libraries.load(os.path.join(KIT, f"Kit_{rec['family']}.blend"), link=False) as (src, dst):
        dst.collections = [rec["collection"]]
    col = dst.collections[0]
    col.hide_viewport = col.hide_render = False  # export collections are saved hidden in the kit files
    bpy.context.scene.collection.children.link(col)
    for o in col.objects:
        o.hide_set(False)
        o.hide_render = False
    return {o.name.replace(rec["collection"] + "_", ""): o for o in col.objects if o.type == "MESH"}


def select_only(ob):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


def uv_islands(bm, uv):
    parent = list(range(len(bm.faces)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        a, b = e.link_faces
        la = next(lp for lp in a.loops if lp.edge == e)
        lb = next(lp for lp in b.loops if lp.edge == e)
        if (la[uv].uv - lb.link_loop_next[uv].uv).length < 1e-6 and (la.link_loop_next[uv].uv - lb[uv].uv).length < 1e-6:
            parent[find(a.index)] = find(b.index)
    groups = {}
    for f in bm.faces:
        groups.setdefault(find(f.index), []).append(f)
    return list(groups.values())


def hidden_dir(mount):
    return Vector((0, 1, 0)) if mount == "wall" else Vector((0, 0, -1))  # kit front is -Y; walls behind +Y


def hidden_faces(bm, mount, trees):
    """Faces nobody sees: against the wall or floor, or covered by kit geometry within 0.05 studs (door backs, box fronts)."""
    hd = hidden_dir(mount)
    out = set()
    for f in bm.faces:
        c = f.calc_center_median() + f.normal * 0.002
        if f.normal.dot(hd) > 0.7 or any(t.ray_cast(c, f.normal, 0.05)[0] is not None for t in trees):
            out.add(f.index)
    return out


def asset_trees(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    return [BVHTree.FromObject(o, dg) for o in objs]  # kit objects sit at the identity transform


def unwrap(ob, mount, px, trees):
    """Replace the world-scale box UVs with a unique, packed layout; shrink islands nobody sees."""
    me = ob.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    me.uv_layers.new(name="UVMap")
    select_only(ob)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0, area_weight=0.0, correct_aspect=True,
                             scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.normal_update()
    uv = bm.loops.layers.uv.active
    hid = hidden_faces(bm, mount, trees)
    for isl in uv_islands(bm, uv):
        if sum(f.calc_area() for f in isl if f.index in hid) >= 0.9 * sum(f.calc_area() for f in isl):
            loops = [lp for f in isl for lp in f.loops]
            c = sum((lp[uv].uv for lp in loops), Vector((0, 0))) / len(loops)
            for lp in loops:
                lp[uv].uv = c + (lp[uv].uv - c) * HIDDEN_SCALE
    bm.to_mesh(me)
    bm.free()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=MARGIN_PX / px)
    bpy.ops.object.mode_set(mode="OBJECT")


def raster(tris_uv, px, labels=None):
    """Rasterise UV triangles at texel centres: count image (overlap) and island label image (padding)."""
    count = np.zeros((px, px), np.int16)
    lab = np.full((px, px), -1, np.int32)
    for i, t in enumerate(tris_uv):
        p = np.array(t) * px - 0.5
        x0, y0 = np.floor(p.min(0)).astype(int)
        x1, y1 = np.ceil(p.max(0)).astype(int)
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, px - 1), min(y1, px - 1)
        if x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        (ax, ay), (bx, by), (cx, cy) = p
        d = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(d) < 1e-12:
            continue
        w0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / d
        w1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / d
        inside = (w0 >= -1e-9) & (w1 >= -1e-9) & (1 - w0 - w1 >= -1e-9)
        count[ys[inside], xs[inside]] += 1
        if labels is not None:
            lab[ys[inside], xs[inside]] = labels[i]
    return count, lab


def uv_report(ob, mount, px, trees):
    """UV bounds, overlap, island spacing and texel density (px per stud) of the visible faces."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.normal_update()
    uv = bm.loops.layers.uv.active
    hid = hidden_faces(bm, mount, trees)
    isl_of = {}
    for i, isl in enumerate(uv_islands(bm, uv)):
        for f in isl:
            isl_of[f.index] = i
    tris, labels, dens, area3, vtris = [], [], [], [], []
    vis3 = visuv = 0.0
    for f in bm.faces:
        pts = [lp[uv].uv.copy() for lp in f.loops]
        auv = abs(sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))) / 2
        a3 = f.calc_area()
        if f.index not in hid and a3 > 1e-6:
            dens.append(math.sqrt(auv / a3) * px)
            area3.append(a3)
            vis3, visuv = vis3 + a3, visuv + auv
        for k in range(1, len(pts) - 1):
            tris.append((pts[0], pts[k], pts[k + 1]))
            labels.append(isl_of[f.index])
            if f.index not in hid:
                vtris.append(tris[-1])
    allu = [c for t in tris for p in t for c in p]
    bm.free()
    count, lab = raster(tris, px, labels)
    visible = raster(vtris, px)[0] > 0
    conflicts = 0
    r = MARGIN_PX // 2 - 1  # islands must stay at least ~2r px apart, so 2r px of padding never touches a neighbour
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            if dx * dx + dy * dy <= r * r and (dx or dy):
                s = np.roll(np.roll(lab, dy, 0), dx, 1)
                conflicts += int(((lab >= 0) & (s >= 0) & (lab != s)).sum())
    order = np.argsort(dens)
    cw = np.cumsum(np.array(area3)[order]) / sum(area3)
    dsorted = np.array(dens)[order]
    pct = {q: round(float(dsorted[np.searchsorted(cw, q / 100)]), 1) for q in (5, 50, 95)}
    return {"uv_min": round(min(allu), 4), "uv_max": round(max(allu), 4), "overlap_texels": int((count > 1).sum()),
            "coverage": round(float((count > 0).mean()), 3), "islands": len(set(labels)),
            "spacing_conflicts_px": conflicts, "spacing_radius_px": r,
            "texel_px_per_stud_p5_p50_p95_visible": [pct[5], pct[50], pct[95]],
            "visible_coverage": round(float(visible.mean()), 3), "hidden_faces": len(hid),
            "studs_per_uv": round(math.sqrt(vis3 / visuv), 3), "fails": [
                f for f, bad in (("uv outside 0..1", min(allu) < 0 or max(allu) > 1), ("uv overlap", (count > 1).sum() > 0),
                                 ("islands closer than padding", conflicts > 0)) if bad]}, visible


# ---------------------------------------------------------------- mask bakes


def node(nt, kind, **inputs):
    n = nt.nodes.new(kind)
    for k, v in inputs.items():
        n.inputs[k].default_value = v
    return n


def mask_material(name, zmin, zmax, img):
    """Emission shader that outputs three masks in R, G, B for one pass."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    L = nt.links
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    comb = nt.nodes.new("ShaderNodeCombineXYZ")
    L.new(comb.outputs[0], emit.inputs["Color"])
    L.new(emit.outputs[0], out.inputs["Surface"])
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    nt.nodes.active = tex

    def math_(op, a, b=None, clamp=True):
        m = nt.nodes.new("ShaderNodeMath")
        m.operation = op
        m.use_clamp = clamp
        for i, v in enumerate((a, b)):
            if v is None:
                continue
            if isinstance(v, (int, float)):
                m.inputs[i].default_value = v
            else:
                L.new(v, m.inputs[i])
        return m.outputs[0]

    def noise(scale, stretch=(1, 1, 1), detail=3.0):
        vec = tc.outputs["Object"]
        if stretch != (1, 1, 1):
            vm = nt.nodes.new("ShaderNodeVectorMath")
            vm.operation = "MULTIPLY"
            vm.inputs[1].default_value = stretch
            L.new(vec, vm.inputs[0])
            vec = vm.outputs[0]
        n = node(nt, "ShaderNodeTexNoise", Scale=scale, Detail=detail)
        L.new(vec, n.inputs["Vector"])
        return n.outputs["Fac"]

    def ao(dist, samples):
        a = node(nt, "ShaderNodeAmbientOcclusion", Distance=dist)
        a.samples = samples
        return a.outputs["AO"]

    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    L.new(tc.outputs["Object"], sep.inputs[0])
    if name.endswith("P1"):  # convex edge, cavity, height
        bev = node(nt, "ShaderNodeBevel", Radius=0.06)
        bev.samples = 16
        dot = nt.nodes.new("ShaderNodeVectorMath")
        dot.operation = "DOT_PRODUCT"
        L.new(bev.outputs["Normal"], dot.inputs[0])
        L.new(geo.outputs["Normal"], dot.inputs[1])
        edge = math_("MULTIPLY", math_("SUBTRACT", 1.0, dot.outputs["Value"]), 8.0)
        a_short = ao(0.3, 16)
        convex = math_("MULTIPLY", edge, math_("MULTIPLY", a_short, a_short))
        L.new(convex, comb.inputs[0])
        L.new(math_("SUBTRACT", 1.0, a_short), comb.inputs[1])
        L.new(math_("MULTIPLY", math_("SUBTRACT", sep.outputs["Z"], zmin, clamp=False), 1.0 / (zmax - zmin)), comb.inputs[2])
    elif name.endswith("P2"):  # long AO, up-facing, large noise
        L.new(ao(2.0, 32), comb.inputs[0])
        nsep = nt.nodes.new("ShaderNodeSeparateXYZ")
        L.new(geo.outputs["Normal"], nsep.inputs[0])
        L.new(math_("MAXIMUM", nsep.outputs["Z"], 0.0), comb.inputs[1])
        L.new(noise(0.25), comb.inputs[2])
    else:  # medium noise, fine noise, vertical streaks
        L.new(noise(1.2), comb.inputs[0])
        L.new(noise(7.0, detail=4.0), comb.inputs[1])
        L.new(noise(1.0, stretch=(1.6, 1.6, 0.12), detail=4.0), comb.inputs[2])
    return mat


def bake_masks(ob, px):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 32
    scene.cycles.seed = 0
    scene.render.bake.margin = MARGIN_PX
    scene.render.bake.margin_type = "EXTEND"
    scene.render.bake.use_clear = True
    zs = [v.co.z for v in ob.data.vertices]
    keep = list(ob.data.materials)
    out = []
    for p in ("P1", "P2", "P3"):
        img = bpy.data.images.new(f"{ob.name}_mask{p}", px, px, float_buffer=True)
        img.colorspace_settings.name = "Non-Color"
        mat = mask_material(f"{ob.name}_mask{p}", min(zs), max(zs), img)
        ob.data.materials.clear()
        ob.data.materials.append(mat)
        select_only(ob)
        bpy.ops.object.bake(type="EMIT")
        a = np.empty(px * px * 4, np.float32)
        img.pixels.foreach_get(a)
        out.append(a.reshape(px, px, 4)[..., :3])
        bpy.data.materials.remove(mat)
        bpy.data.images.remove(img)
    ob.data.materials.clear()
    for m in keep:
        ob.data.materials.append(m)
    return out


# ---------------------------------------------------------------- layered paint


def sample(src, px, repeats):
    """Tile a periodic 2048 source over UV 0..1 `repeats` times (prefiltered: nearest after blur when minifying)."""
    step = repeats * src.shape[0] / px
    if step > 1:
        src = M.blur(src, step / 2)
    idx = (((np.arange(px) + 0.5) * step) % src.shape[0]).astype(int)
    return src[idx][:, idx]


def cover(mask, frac, vis):
    """Soft threshold so that about `frac` of the visible texels end up above 0.5."""
    t = np.percentile(mask[vis], 100 * (1 - frac))
    t = t if t > 1e-3 else 0.5 * float(mask[vis].max())  # mask covers less than frac: keep its strongest half
    return M.smoothstep(t * 0.85, t * 1.15 + 1e-4, mask)


def paint_layers(masks, vis, spu, r, px, clean=False):
    (edge, cav, hgt), (ao, up, nL), (nM, nF, streak) = [[m[..., i] for i in range(3)] for m in masks]
    z = lambda x: (x - x[vis].mean()) / (x[vis].std() + 1e-6)  # noqa: E731
    reps = spu * M.STUD_M  # metres per UV unit
    gm_n = sample(M.scan("green_metal_rust", "nor_gl"), px, reps / 1.0)
    gm_r = sample(M.scan("green_metal_rust", "rough"), px, reps / 1.0)
    gm_l = M.lum(sample(M.scan("green_metal_rust", "diff"), px, reps / 1.0))
    rmaps, rh = T.rust()
    rust_c = sample(rmaps["Color"], px, reps / 2.2)
    rust_r = sample(rmaps["Roughness"], px, reps / 2.2)
    rust_n = sample(rmaps["Normal"], px, reps / 2.2)
    tint = M.hex_lin(r["tint_ref"])
    var = 1 + 0.05 * np.clip(z(nM), -2.5, 2.5) + 0.03 * np.clip(z(nL), -2.5, 2.5) + 0.04 * np.clip(z(gm_l), -2.5, 2.5)
    F = (r["paint"] * var)[..., None] * tint
    F = F * (0.78 + 0.22 * ao)[..., None] * (1 - 0.25 * cav)[..., None]  # subtle baked occlusion, no directional light
    rough = 0.52 + 0.14 * np.clip((gm_r - gm_r[vis].mean()) / (gm_r[vis].std() + 1e-6) * 0.35 + 0.5, 0, 1)
    # texel-scale breakup the minified scan cannot give at ~80 px/stud: wipe and smudge patches, fine speckle, orange peel
    fine, peel = M.pnoise(px, 1.0, 7), M.pnoise(px, 2.0, 8)
    rough = rough + 0.06 * np.tanh(z(nM) * 0.8) + 0.025 * np.clip(fine, -2, 2)
    alpha = np.ones((px, px), np.float32)
    chip = rim = rust = np.zeros((px, px), np.float32)
    if not clean:
        st = M.smoothstep(0.62, 0.78, streak) * (1 - up) * r["streak"]
        F = F * (1 - 0.14 * st)[..., None]
        g = np.clip(r["grime"] * (0.8 * (1 - hgt) ** 3 + 0.6 * cav + 0.5 * (1 - ao)) * (0.35 + 1.3 * nM), 0, 1)
        g = M.smoothstep(0.25, 0.9, g) * 0.6
        du = r["dust"] * M.smoothstep(0.6, 0.95, up) * ao * np.clip(0.2 + 1.2 * nF, 0, 1) * 0.35
        wear = edge * (0.55 + 0.45 * (1 - hgt)) * M.smoothstep(0.42, 0.72, nM) * M.smoothstep(0.4, 0.7, nF)
        chip = cover(wear, r["chip_cover"], vis)
        rim = np.clip(cover(wear, r["rim_cover"], vis) - chip, 0, 1)
        rr = (chip * (1 - hgt) + 0.6 * cav * (1 - hgt) ** 2) * (0.3 + 1.4 * nM)
        rust = cover(rr, r["rust_cover"], vis)
        for col, m in ((M.hex_lin("#2B2722"), g), (M.hex_lin("#6B665E"), du), (M.hex_lin("#3C3A37"), rim),
                       (np.array([0.25, 0.24, 0.23], np.float32), chip), (None, rust)):
            F = F * (1 - m[..., None]) + (rust_c if col is None else col) * m[..., None]
        rough = rough * (1 - g) + 0.86 * g
        rough = rough * (1 - du) + 0.93 * du
        rough = rough * (1 - rim) + 0.72 * rim
        rough = rough * (1 - chip) + (0.40 + 0.06 * np.clip(z(nF), -2, 2)) * chip
        rough = rough * (1 - rust) + rust_r * rust
        alpha = (1 - chip) * (1 - rim) * (1 - rust) * (1 - g) * (1 - du)
    rgb = F / (1 + (tint - 1) * alpha[..., None])  # TintMask encoding (see module docstring)
    height = -(chip + 0.5 * rim) * 0.5
    nrm = M.n_blend(M.n_blend(M.n_strength(gm_n, 0.25), M.n_from_height(height, 3.0)), M.n_from_height(peel * 0.001, 40.0))  # #071 review: stronger peel read as hammertone
    nrm = nrm * (1 - rust[..., None]) + M.n_strength(rust_n, 0.8) * rust[..., None]
    metal = (chip > 0.5).astype(np.float32)
    hproxy = sample(M.scan("green_metal_rust", "disp"), px, reps) * 0.02 * 0.25 / 0.6 + height * 3.0 + peel * 0.04  # same slopes as nrm
    return {"Color": np.concatenate([M.lin_to_srgb(rgb), alpha[..., None]], -1), "Normal": M.n_encode(nrm),
            "Roughness": np.clip(rough, 0, 1), "Metalness": metal}, F, hproxy, {
        "chip": float(chip[vis].mean()), "rim": float(rim[vis].mean()), "rust": float(rust[vis].mean()),
        "rgb_max_before_clip": round(float(rgb.max()), 3)}


# ---------------------------------------------------------------- preview material and export


def preview_material(name, files, tint_hex):
    """Blender preview: Principled + TintMask emulation (rgb * lerp(1, tint, alpha)). Not a Roblox render."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    L = nt.links

    def tex(role, color):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(files[role])
        t.image.colorspace_settings.name = "sRGB" if color else "Non-Color"
        if color:
            t.image.alpha_mode = "STRAIGHT"
        return t

    c = tex("Color", True)
    tint = node(nt, "ShaderNodeMix")
    tint.data_type = "RGBA"
    tint.blend_type = "MULTIPLY"
    sock = {s.identifier: s for s in tint.inputs}
    sock["B_Color"].default_value = (*M.hex_lin(tint_hex), 1)
    L.new(c.outputs["Alpha"], sock["Factor_Float"])
    L.new(c.outputs["Color"], sock["A_Color"])
    L.new(next(o for o in tint.outputs if o.identifier == "Result_Color"), bsdf.inputs["Base Color"])
    L.new(tex("Roughness", False).outputs["Color"], bsdf.inputs["Roughness"])
    L.new(tex("Metalness", False).outputs["Color"], bsdf.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    L.new(tex("Normal", False).outputs["Color"], nm.inputs["Color"])
    L.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    mat["tint_node"] = tint.name
    return mat


def export_candidate(objs, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for o in bpy.context.view_layer.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="STRIP",
        embed_textures=False, use_mesh_modifiers=True, mesh_smooth_type="FACE", use_tspace=True,
    )  # kit_lib.export_fbx settings plus tangents


def run(asset):
    rec = RECIPES[asset]
    px = rec["px"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts = load_asset(rec)
    out = os.path.join(M.ROOT, "assets", "textures", "bakes", f"{asset}_{VER}")
    rep = {"asset": asset, "version": VER, "source": f"assets/blender/kit/Kit_{rec['family']}.blend (library load, unchanged)",
           "px": px, "parts": {}}
    baked = []
    for part, r in rec["parts"].items():
        ob = parts[part]
        trees = asset_trees(parts.values())
        unwrap(ob, rec["mount"], px, trees)
        uvr, vis = uv_report(ob, rec["mount"], px, trees)
        masks = bake_masks(ob, px)
        for i, m in enumerate(masks):
            M.write_png(os.path.join(out, "masks", f"{asset}_{part}_mask{'P' + str(i + 1)}.png"), np.clip(m, 0, 1))
        files, checks = {}, []
        for clean in (False, True):
            maps, F, hproxy, stats = paint_layers(masks, vis, uvr["studs_per_uv"], r, px, clean)
            sub = os.path.join(out, "clean") if clean else out
            for role, a in maps.items():
                p = os.path.join(sub, f"{asset}_{part}_{role}.png")
                M.write_png(p, a)
                if not clean:
                    files[role] = p
                    checks.append(M.check_map(p, role, tiling=False, height=hproxy if role == "Normal" else None))
            if not clean:
                Fv = M.lum(F)[vis]
                stats["final_albedo_lin_p5_p50_p95_at_tint_ref"] = [round(float(np.percentile(Fv, q)), 4) for q in (5, 50, 95)]
                layer_stats = stats
        mat = preview_material(f"Preview_{asset}_{part}_{VER}", files, r["tint_ref"])
        ob.data.materials.clear()
        ob.data.materials.append(mat)
        ob.name = ob.data.name = f"Kit_{asset}_{part}"
        val = K.validate(ob)
        rep["parts"][part] = {"recipe": r, "uv": uvr, "layers": layer_stats, "maps": checks,
                              "mesh": {k: val[k] for k in ("tris", "uv_layers", "fails")},
                              "fails": uvr["fails"] + val["fails"] + [f"{c['role']}: {f}" for c in checks for f in c["fails"]]}
        baked.append(ob)
    fbx = os.path.join(M.ROOT, "assets", "export", "kit_v071", f"Kit_{asset}_{VER}.fbx")
    export_candidate(baked, fbx)
    expect = {}
    for o in baked:
        ws = [o.matrix_world @ v.co for v in o.data.vertices]
        o.data.calc_loop_triangles()
        expect[o.name] = (len(o.data.loop_triangles), [round(min(w[i] for w in ws), 2) for i in range(3)],
                          [round(max(w[i] for w in ws), 2) for i in range(3)])
    rep["fbx"] = {"file": os.path.relpath(fbx, M.ROOT).replace("\\", "/"), "bytes": os.path.getsize(fbx),
                  "sha256": M.sha256(fbx), "reimport": K.check_fbx(fbx, expect)}
    rep["gpu_bytes_est"] = {k: sum(c["gpu_bytes_est"][k] for p in rep["parts"].values() for c in p["maps"])
                            for k in ("compressed", "uncompressed_rgba8")}
    rep["fails"] = [f"{p}: {f}" for p, v in rep["parts"].items() for f in v["fails"]] + rep["fbx"]["reimport"]["problems"]
    blend = os.path.join(M.ROOT, "assets", "blender", "materials", f"Bake_{asset}_{VER}.blend")
    os.makedirs(os.path.dirname(blend), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    M.write_json(os.path.join(out, "report.json"), rep)
    for part, v in rep["parts"].items():
        print(f"BAKE {asset}.{part} uv={v['uv']['texel_px_per_stud_p5_p50_p95_visible']} overlap={v['uv']['overlap_texels']} "
              f"layers={ {k: round(x, 4) if isinstance(x, float) else x for k, x in v['layers'].items()} } fails={v['fails']}")
    print(f"BAKE {asset} fbx={rep['fbx']['reimport']} gpu~{rep['gpu_bytes_est']['compressed'] // 1024} KiB fails={rep['fails']}")


if __name__ == "__main__":
    for a in sys.argv[sys.argv.index("--") + 1:]:
        run(a)
