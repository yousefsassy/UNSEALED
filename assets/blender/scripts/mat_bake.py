"""UNSEALED hero equipment bake (#072): unique UVs, Cycles mask bakes, layered aged paint, SurfaceAppearance maps,
plus the L8 label UV remap. v071 is archived in assets/blender/archive/mat_v071/.

Run (repo root):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
      --python assets/blender/scripts/mat_bake.py -- <Asset> [...]      (Assets: see RECIPES)
Reads assets/blender/kit/Kit_<Family>.blend through a library load (the source file is never written).
Writes versioned candidates only:
  assets/blender/materials/Bake_<Asset>_v072.blend      work file: re-unwrapped copies + preview materials
  assets/textures/bakes/<Asset>_v072/<Asset>_<Part>_{Color,Normal,Roughness,Metalness}.png (+ masks/, clean/)
  assets/export/kit_v072/Kit_<Asset>_v072.fbx           every changed mesh of the asset (new UVs; same bounds and pivots)
  assets/textures/bakes/<Asset>_v072/report.json        UV, texel density, stacks, labels, map checks, memory
Colour = final albedo at the reference tint encoded for TintMask: alpha = how much paint shows; rgb = F / lerp(1, tint, alpha),
so SurfaceAppearance.Color = tint reproduces F exactly and other tints recolour only the paint (docs/MATERIAL_STANDARD.md).
v072 (owner #072): JunctionBox bottom-up door grime and handling wear (position pass P4); Switchgear calmer Body (one bake
on 4 cabinets) and Trim; Transformer stacked interior fins (master bake, copies as occluders), concave repack, fin grime cap,
bevel-normal bake, silhouette chamfers; label meshes remapped into the L8 atlas regions.
"""

import json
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
VER = "v072"
HIDDEN_SCALE = 0.12  # back faces of wall boxes and undersides of floor units get ~1/8 of the texel density
MARGIN_PX = 10  # island spacing at the output size (bake padding fills half of it on each side)
ATLAS = os.path.join(M.LIB, "L8_Markings", "atlas_layout.json")

# Part recipe: tint_ref = proposed SurfaceAppearance.Color; paint = neutral paint linear value before the tint;
# cover = target fraction of the visible texels for each wear layer (percentile thresholds, so results stay predictable).
PAINT = {"paint": 0.25, "grime": 1.0, "dust": 1.0, "chip_cover": 0.012, "rim_cover": 0.03, "rust_cover": 0.006, "streak": 1.0}
TRIM = PAINT | {"tint_ref": "#686B6E", "chip_cover": 0.02, "rim_cover": 0.04}
# JunctionBox latches and hasp (kit x, z); hands wear the paint and leave grime around them (#072 handoff).
HANDLING = {"centres": [(-0.42, -1.45), (0.42, -1.45), (0.0, -1.0)], "radius": 0.22, "front_depth": 0.4}
# Transformer: fin = component of this size; per side, fins sorted by x: the end fins stay unique, the interior ones
# stack on the master (index 6). Chamfers: (component size, edge rule, width) on silhouette parts only.
FINS = {"size": (0.056, 0.6, 3.9), "master": 6, "count": 13}
CHAMFERS = [((0.056, 0.6, 3.9), "fin_tip", 0.012), ((0.1, 0.12, 4.68), "outer_vertical", 0.025),
            ((0.34, 0.08, 0.32), "top_corners", 0.06)]
RECIPES = {
    "JunctionBox": {"family": "Junctionbox", "collection": "Kit_JunctionBox", "mount": "wall", "px": 1024,
                    "parts": {"Body": PAINT | {"tint_ref": "#989488", "handling": HANDLING, "door_grime": 0.3},
                              "Trim": TRIM | {"handling": HANDLING, "door_grime": 0.3}},
                    "labels": {"Labels": {"front": (0, -1, 0), "plates": [((bx, 2.22), f"legend_{round(bx + 3.5)}")
                                                                          for bx in (-2.5, -1.5, -0.5, 0.5, 1.5, 2.5)]
                                          + [((0.0, 3.18), "jb_header"), ((1.3, 1.15), "schedule_card")]},
                               "Warning": {"front": (0, -1, 0), "plates": [((2.0, -0.6), "warning_plate")]}}},
    # one bake on 4 adjacent cabinets: fewer distinctive chips and streaks so the repeat does not show (owner #072)
    "Switchgear": {"family": "Switchgear", "collection": "Kit_Switchgear", "mount": "floor", "px": 1024,
                   "parts": {"Body": PAINT | {"tint_ref": "#8A9682", "chip_cover": 0.006, "rust_cover": 0.003, "streak": 0.4},
                             "Trim": TRIM},
                   # IDs left to right from the operator: Switchgear_4 = SG-1 ... Switchgear_1 = SG-4
                   "labels": {"Face": {"front": (0, -1, 0), "variants": [1, 2, 3, 4],
                                       "plates": [((-0.2, 6.18), "dial_ammeter"), ((0.75, 6.18), "dial_voltmeter"),
                                                  ((0.27, 5.71), "sg_id_{v}"), ((-0.55, 4.85), "sg_rating")]}}},
    "Transformer": {"family": "Transformer", "collection": "Kit_Transformer", "mount": "floor", "px": 1024,
                    "parts": {"Body": PAINT | {"tint_ref": "#8C9684", "rust_cover": 0.01, "fins": FINS, "chamfers": CHAMFERS,
                                               "bevel_normal": 0.02, "pack": "concave"}},
                    "labels": {"Face": {"front": (1, 0, 0), "plates": [((0.0, 3.55), "nameplate_transformer"),
                                                                       ((-0.55, 4.55), "dial_thermometer")]}}},
    "BreakerSurround": {"family": "Switchgear", "collection": "Kit_BreakerSurround", "mount": "wall", "px": 1024,
                        "parts": {}, "labels": {"Label": {"front": (0, -1, 0), "plates": [((0.0, -1.2), "label_main_breaker")]}}},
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
    """Faces nobody sees: against the wall or floor, covered by kit geometry within 0.05 studs (door backs, box fronts),
    or inside a closed kit shell (v072: the first hit along the normal is a back face, e.g. fin roots inside the tank)."""
    hd = hidden_dir(mount)
    out = set()
    for f in bm.faces:
        c = f.calc_center_median() + f.normal * 0.002
        hits = [h for h in (t.ray_cast(c, f.normal, 2.0) for t in trees) if h[0] is not None]
        first = min(hits, key=lambda h: h[3]) if hits else None
        if f.normal.dot(hd) > 0.7 or (first and (first[3] < 0.05 or first[1].dot(f.normal) > 0.5)):
            out.add(f.index)
    return out


def strip_unwrap(ob, min_aspect=3.0):
    """Long thin parts (fins, headers, stiffeners): unfold the faces around the long axis into one strip island
    (seams at the end caps and one long edge), so 10 px margins are paid once per part instead of once per face."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.normal_update()
    for seq in (bm.verts, bm.edges, bm.faces):
        seq.index_update()
    for e in bm.edges:
        e.seam = False
    picked = set()
    for comp in face_components(bm):
        lo, hi = comp_bounds(comp)
        size = hi - lo
        ax = max(range(3), key=lambda i: size[i])
        if size[ax] < min_aspect * max(size[i] for i in range(3) if i != ax):
            continue
        axis = Vector([float(i == ax) for i in range(3)])
        sides = {f for f in comp if abs(f.normal.dot(axis)) < 0.1}
        caps = {f for f in comp if abs(f.normal.dot(axis)) > 0.9}
        if len(sides) + len(caps) != len(comp):
            continue
        edges = sorted({e for f in comp for e in f.edges}, key=lambda e: e.index)  # sets of BMesh items iterate in hash order
        for e in edges:
            fs = set(e.link_faces)
            e.seam = bool(fs & caps and fs & sides)
        longs = [e for e in edges if set(e.link_faces) <= sides
                 and abs((e.verts[1].co - e.verts[0].co).normalized().dot(axis)) > 0.99]
        min(longs, key=lambda e: sum(f.normal.dot(hidden_dir("floor")) for f in e.link_faces)).seam = True
        picked.update(f.index for f in sides)
    bm.to_mesh(ob.data)
    bm.free()
    for p in ob.data.polygons:
        p.select = p.index in picked
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.0)
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode="OBJECT")
    return len(picked)


def asset_trees(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    return [BVHTree.FromObject(o, dg) for o in objs]  # kit objects sit at the identity transform


def unwrap(ob, mount, px, trees, pack=None):
    """Replace the world-scale box UVs with a unique, packed layout; shrink islands nobody sees.
    pack="concave": 90-degree rotations and the exact island shape (v072 Transformer: many thin fin and header strips)."""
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
    if pack == "concave":
        strip_unwrap(ob)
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
    if pack == "concave":
        bpy.ops.uv.pack_islands(rotate=True, rotate_method="CARDINAL", shape_method="CONCAVE", margin_method="FRACTION",
                                margin=MARGIN_PX / px)
    else:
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


def mask_material(name, zmin, zmax, img, lo=None, hi=None):
    """Emission shader that outputs three masks in R, G, B for one pass (P4: object position normalised to lo..hi)."""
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
    elif name.endswith("P4"):  # object position, normalised to the object bounds (handling zones in paint_layers)
        for i, axis in enumerate("XYZ"):
            L.new(math_("MULTIPLY", math_("SUBTRACT", sep.outputs[axis], lo[i], clamp=False), 1.0 / (hi[i] - lo[i])),
                  comb.inputs[i])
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


def bake_setup():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 32
    scene.cycles.seed = 0
    scene.render.bake.margin = MARGIN_PX
    scene.render.bake.margin_type = "EXTEND"
    scene.render.bake.use_clear = True


def bake_masks(ob, px, passes=("P1", "P2", "P3")):
    bake_setup()
    co = [v.co for v in ob.data.vertices]
    lo = [min(c[i] for c in co) for i in range(3)]
    hi = [max(c[i] for c in co) for i in range(3)]
    keep = list(ob.data.materials)
    out = []
    for p in passes:
        img = bpy.data.images.new(f"{ob.name}_mask{p}", px, px, float_buffer=True)
        img.colorspace_settings.name = "Non-Color"
        mat = mask_material(f"{ob.name}_mask{p}", lo[2], hi[2], img, lo, hi)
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
    return out, (lo, hi)


def bake_bevel_normal(ob, px, radius):
    """Tangent-space (OpenGL) normal of a Cycles Bevel shader: rounded hard edges for 0 extra tris (Transformer v2)."""
    bake_setup()
    scene = bpy.context.scene
    scene.render.bake.normal_space = "TANGENT"
    scene.render.bake.normal_r, scene.render.bake.normal_g, scene.render.bake.normal_b = "POS_X", "POS_Y", "POS_Z"
    img = bpy.data.images.new(f"{ob.name}_bevelN", px, px, float_buffer=True)
    img.colorspace_settings.name = "Non-Color"
    mat = bpy.data.materials.new(f"{ob.name}_bevelN")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bev = node(nt, "ShaderNodeBevel", Radius=radius)
    bev.samples = 16
    nt.links.new(bev.outputs["Normal"], bsdf.inputs["Normal"])
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    nt.nodes.active = tex
    keep = list(ob.data.materials)
    ob.data.materials.clear()
    ob.data.materials.append(mat)
    select_only(ob)
    bpy.ops.object.bake(type="NORMAL")
    a = np.empty(px * px * 4, np.float32)
    img.pixels.foreach_get(a)
    ob.data.materials.clear()
    for m in keep:
        ob.data.materials.append(m)
    bpy.data.materials.remove(mat)
    bpy.data.images.remove(img)
    rgb = a.reshape(px, px, 4)[..., :3]
    rgb[rgb.sum(-1) < 1e-6] = (0.5, 0.5, 1.0)  # texels outside islands and padding: flat
    n = M.n_decode(rgb)
    n[..., 2] = np.maximum(n[..., 2], 0.05)
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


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


def handling_zone(pos, bounds, h):
    """1 near the latches and hasp on the front of the box, falling off over h["radius"] studs (kit x, z)."""
    lo, hi = (np.array(b, np.float32) for b in bounds)
    p = pos * (hi - lo) + lo
    d2 = np.min([(p[..., 0] - cx) ** 2 + (p[..., 2] - cz) ** 2 for cx, cz in h["centres"]], axis=0)
    front = M.smoothstep(lo[1] + h["front_depth"], lo[1] + 0.5 * h["front_depth"], p[..., 1])  # kit front is -Y
    return np.exp(-d2 / h["radius"] ** 2) * front


def paint_layers(masks, vis, spu, r, px, clean=False, fin=None, pos=None, bevel=None):
    """fin: 0..1 texels of transformer fins (stack-safe weathering only); pos/bevel: P4 position and bevel normal."""
    (edge, cav, hgt), (ao, up, nL), (nM, nF, streak) = [[m[..., i] for i in range(3)] for m in masks]
    z = lambda x: (x - x[vis].mean()) / (x[vis].std() + 1e-6)  # noqa: E731
    fin = np.zeros((px, px), np.float32) if fin is None else fin
    nM = nM * (1 - fin) + float(nM[vis].mean()) * fin  # stacked fins: no position-dependent noise (library §4.2)
    zone = handling_zone(pos, r["bounds"], r["handling"]) if "handling" in r else np.zeros((px, px), np.float32)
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
    aow = 0.22 - 0.11 * fin  # fins are deep thin cavities: half the AO weight there
    F = F * (1 - aow + aow * ao)[..., None] * (1 - 0.25 * cav)[..., None]  # subtle baked occlusion, no directional light
    rough = 0.52 + 0.14 * np.clip((gm_r - gm_r[vis].mean()) / (gm_r[vis].std() + 1e-6) * 0.35 + 0.5, 0, 1)
    # texel-scale breakup the minified scan cannot give at ~80 px/stud: wipe and smudge patches, fine speckle, orange peel
    fine, peel = M.pnoise(px, 1.0, 7), M.pnoise(px, 2.0, 8)
    rough = rough + 0.06 * np.tanh(z(nM) * 0.8) + 0.025 * np.clip(fine, -2, 2)
    alpha = np.ones((px, px), np.float32)
    chip = rim = rust = np.zeros((px, px), np.float32)
    if not clean:
        st = M.smoothstep(0.62, 0.78, streak) * (1 - up) * r["streak"] * (1 - fin)
        F = F * (1 - 0.14 * st)[..., None]
        g = r["grime"] * (0.8 * (1 - hgt) ** 3 + 0.6 * cav + 0.5 * (1 - ao)) * (0.35 + 1.3 * nM)
        g = g + r.get("door_grime", 0.0) * M.smoothstep(0.45, 0.0, hgt) * (0.6 + 0.8 * nM)  # faint bottom-up gradient
        g = g + 0.35 * zone * np.clip(0.4 + nF, 0, 1.5)  # hand grime around latches and hasp
        g = M.smoothstep(0.25, 0.9, np.clip(g * (1 - 0.5 * fin), 0, 1)) * 0.6  # fins: half the grime
        du = r["dust"] * M.smoothstep(0.6, 0.95, up) * ao * np.clip(0.2 + 1.2 * nF, 0, 1) * 0.35
        wear = edge * (0.55 + 0.45 * (1 - hgt)) * M.smoothstep(0.42, 0.72, nM) * M.smoothstep(0.4, 0.7, nF)
        wear = wear * (1 + 2.5 * zone) * (1 - fin)  # chips gather where hands work; none on stacked fins
        chip = cover(wear, r["chip_cover"], vis)
        rim = np.clip(cover(wear, r["rim_cover"], vis) - chip, 0, 1)
        rr = (chip * (1 - hgt) + 0.6 * cav * (1 - hgt) ** 2) * (0.3 + 1.4 * nM) * (1 - fin)
        rust = cover(rr, r["rust_cover"], vis)
        for col, m in ((M.hex_lin("#2B2722"), g), (M.hex_lin("#6B665E"), du), (M.hex_lin("#3C3A37"), rim),
                       (np.array([0.25, 0.24, 0.23], np.float32), chip), (None, rust)):
            F = F * (1 - m[..., None]) + (rust_c if col is None else col) * m[..., None]
        rough = rough * (1 - g) + 0.86 * g
        rough = rough * (1 - du) + 0.93 * du
        rough = rough * (1 - rim) + 0.72 * rim
        rough = rough * (1 - chip) + (0.40 + 0.06 * np.clip(z(nF), -2, 2)) * chip
        rough = rough * (1 - rust) + rust_r * rust
        rough = rough - 0.08 * zone * (1 - chip)  # hand-polished paint
        alpha = (1 - chip) * (1 - rim) * (1 - rust) * (1 - g) * (1 - du)
    rgb = F / (1 + (tint - 1) * alpha[..., None])  # TintMask encoding (see module docstring)
    height = -(chip + 0.5 * rim) * 0.5
    nrm = M.n_blend(M.n_blend(M.n_strength(gm_n, 0.25), M.n_from_height(height, 3.0)), M.n_from_height(peel * 0.001, 40.0))  # #071 review: stronger peel read as hammertone
    nrm = nrm * (1 - rust[..., None]) + M.n_strength(rust_n, 0.8) * rust[..., None]
    if bevel is not None:
        nrm = M.n_blend(bevel, nrm)  # bevel-normal base under the paint detail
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
    if tint_hex is None:  # L8 labels: opaque RGB colour map (Overlay), no tint
        L.new(c.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        tint = node(nt, "ShaderNodeMix")
        tint.data_type = "RGBA"
        tint.blend_type = "MULTIPLY"
        sock = {s.identifier: s for s in tint.inputs}
        sock["B_Color"].default_value = (*M.hex_lin(tint_hex), 1)
        L.new(c.outputs["Alpha"], sock["Factor_Float"])
        L.new(c.outputs["Color"], sock["A_Color"])
        L.new(next(o for o in tint.outputs if o.identifier == "Result_Color"), bsdf.inputs["Base Color"])
        mat["tint_node"] = tint.name
    L.new(tex("Roughness", False).outputs["Color"], bsdf.inputs["Roughness"])
    L.new(tex("Metalness", False).outputs["Color"], bsdf.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    L.new(tex("Normal", False).outputs["Color"], nm.inputs["Color"])
    L.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


# ---------------------------------------------------------------- v072 geometry: chamfers, fin stacks, labels


def face_components(bm):
    seen, comps = set(), []
    for f0 in bm.faces:
        if f0.index in seen:
            continue
        stack, comp = [f0], []
        seen.add(f0.index)
        while stack:
            f = stack.pop()
            comp.append(f)
            for e in f.edges:
                for g in e.link_faces:
                    if g.index not in seen:
                        seen.add(g.index)
                        stack.append(g)
        comps.append(comp)
    return comps


def comp_bounds(comp):
    vs = {v for f in comp for v in f.verts}
    lo = Vector([min(v.co[i] for v in vs) for i in range(3)])
    hi = Vector([max(v.co[i] for v in vs) for i in range(3)])
    return lo, hi


def sized(comp, size, tol=1e-3):
    lo, hi = comp_bounds(comp)
    return all(abs((hi[i] - lo[i]) - size[i]) < tol for i in range(3))


def chamfer(ob, rules):
    """Bevel (1 segment) selected silhouette edges of components of a given size; ngons are triangulated (kit gate)."""
    added = {}
    for size, rule, width in rules:
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        for seq in (bm.verts, bm.edges, bm.faces):
            seq.index_update()  # the sorts below key on index
        tris0 = sum(len(f.verts) - 2 for f in bm.faces)
        edges = []
        for comp in face_components(bm):
            if not sized(comp, size):
                continue
            lo, hi = comp_bounds(comp)
            if rule == "fin_tip" and abs(abs((lo.x + hi.x) / 2) - end_fin_x()) > 1e-3:
                continue  # only the end fins: interior fins are stacked copies and stay identical to the master
            for e in sorted({e for f in comp for e in f.edges}, key=lambda e: e.index):
                a, b = (v.co for v in e.verts)
                d = (b - a).normalized()
                if rule == "fin_tip":  # vertical edges at the outer tip (largest |y|) of the fin
                    tip = hi.y if abs(hi.y) > abs(lo.y) else lo.y
                    ok = abs(d.z) > 0.99 and abs(a.y - tip) < 1e-4 and abs(b.y - tip) < 1e-4
                elif rule == "outer_vertical":  # vertical edges on the outer face (largest |x|)
                    out = hi.x if abs(hi.x) > abs(lo.x) else lo.x
                    ok = abs(d.z) > 0.99 and abs(a.x - out) < 1e-4 and abs(b.x - out) < 1e-4
                else:  # top_corners: edges along y at the top of a lug plate
                    ok = abs(d.y) > 0.99 and abs(a.z - hi.z) < 1e-4 and abs(b.z - hi.z) < 1e-4
                if ok:
                    edges.append(e)
        bmesh.ops.bevel(bm, geom=edges, offset=width, offset_type="OFFSET", segments=1, profile=0.5,
                        affect="EDGES", clamp_overlap=True)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
        added[rule] = {"edges": len(edges), "tris": sum(len(f.verts) - 2 for f in bm.faces) - tris0}
        bm.to_mesh(ob.data)
        bm.free()
    canonical(ob)
    return added


def canonical(ob):
    """Rebuild the mesh in a geometry-derived order (vertices by position and neighbours, faces sorted, loops starting at
    their lowest vertex), keeping UVs, flat shading and material slots. BMesh bevel and duplicate order their output by
    memory address, so without this the same command gives different element orders and therefore different bakes."""
    me = ob.data
    uvl = me.uv_layers.active
    co = [v.co.copy() for v in me.vertices]
    kc = [tuple(round(c, 5) for c in v) for v in co]
    nbr = [[] for _ in co]
    for e in me.edges:
        a, b = e.vertices
        nbr[a].append(kc[b])
        nbr[b].append(kc[a])
    order = sorted(range(len(co)), key=lambda i: (kc[i], sorted(nbr[i])))
    new = {old: i for i, old in enumerate(order)}
    faces = []
    for p in me.polygons:
        vs = [new[i] for i in p.vertices]
        uvs = [tuple(uvl.data[li].uv) for li in p.loop_indices] if uvl else []
        k = vs.index(min(vs))
        faces.append((vs[k:] + vs[:k], uvs[k:] + uvs[:k], p.use_smooth, p.material_index))
    faces.sort(key=lambda f: f[0])
    name = uvl.name if uvl else None
    me.clear_geometry()
    me.from_pydata([co[i] for i in order], [], [f[0] for f in faces])
    me.polygons.foreach_set("use_smooth", [f[2] for f in faces])
    me.polygons.foreach_set("material_index", [f[3] for f in faces])
    if name:
        me.uv_layers.new(name=name).data.foreach_set("uv", [c for f in faces for uv in f[1] for c in uv])
    me.update()


def end_fin_x():
    return (FINS["count"] - 1) / 2 * 0.3  # fins every 0.3 studs, centred on x = 0 (kit layout): ends at |x| = 1.8


def fin_table(bm):
    """{side: [(x, faces)] sorted by x} for the fin components of the transformer body."""
    sides = {}
    for comp in face_components(bm):
        if sized(comp, FINS["size"]):
            lo, hi = comp_bounds(comp)
            c = (lo + hi) / 2
            sides.setdefault(1 if c.y > 0 else -1, []).append((c.x, comp))
    for s in sides.values():
        s.sort(key=lambda t: t[0])
    assert all(len(s) == FINS["count"] for s in sides.values()) and len(sides) == 2, "fin layout changed"
    return sides


def split_stacks(ob):
    """Bake copy = body without the stacked copies; occluder = the copies (AO still sees them). Returns the stack table."""
    occ = ob.copy()
    occ.data = ob.data.copy()
    occ.name = occ.data.name = ob.name + "_StackOccluder"
    for c in ob.users_collection:
        c.objects.link(occ)
    stacks = []
    for target, keep_copies in ((ob, False), (occ, True)):
        bm = bmesh.new()
        bm.from_mesh(target.data)
        copies = set()
        for side, fins in fin_table(bm).items():
            mx = fins[FINS["master"]][0]
            for i, (x, comp) in enumerate(fins):
                if 0 < i < FINS["count"] - 1 and i != FINS["master"]:
                    copies.update(comp)
                    if not keep_copies:
                        stacks.append({"side": side, "index": i, "master_x": round(mx, 6), "dx": round(x - mx, 6)})
        dead = [f for f in bm.faces if (f in copies) != keep_copies]
        bmesh.ops.delete(bm, geom=dead, context="FACES")
        bm.to_mesh(target.data)
        bm.free()
    return occ, stacks


def assemble_stacks(ob, stacks):
    """Rebuild the copies as translated duplicates of the master fin (same UVs: the one whitelisted overlap)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    for seq in (bm.verts, bm.edges, bm.faces):
        seq.index_update()
    fins = {}
    for comp in face_components(bm):
        if sized(comp, FINS["size"]):
            lo, hi = comp_bounds(comp)
            c = (lo + hi) / 2
            for s in stacks:
                if abs(c.x - s["master_x"]) < 1e-4 and (c.y > 0) == (s["side"] > 0):
                    fins[s["side"]] = comp
    for s in stacks:
        comp = fins[s["side"]]
        geom = (comp + sorted({e for f in comp for e in f.edges}, key=lambda e: e.index)
                + sorted({v for f in comp for v in f.verts}, key=lambda v: v.index))
        res = bmesh.ops.duplicate(bm, geom=geom)
        verts = [g for g in res["geom"] if isinstance(g, bmesh.types.BMVert)]
        bmesh.ops.translate(bm, verts=verts, vec=Vector((s["dx"], 0, 0)))
    bm.to_mesh(ob.data)
    bm.free()
    canonical(ob)


def stack_error(final, original):
    """Max vertex distance between the rebuilt body and the original fins (sets of rounded positions)."""
    key = lambda o: sorted(tuple(round(c, 4) for c in v.co) for v in o.data.vertices)  # noqa: E731
    a, b = key(final), key(original)
    return len(a) - len(b), max((max(abs(p - q) for p, q in zip(u, w)) for u, w in zip(a, b)), default=0.0)


def raster_faces(ob, select, px):
    """Texels covered by the UVs of the faces select(bm) returns (padding included: dilated by MARGIN_PX // 2 - 1)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    uv = bm.loops.layers.uv.active
    tris = [(p[0], p[k], p[k + 1]) for f in select(bm)
            for p in [[lp[uv].uv.copy() for lp in f.loops]] for k in range(1, len(p) - 1)]
    bm.free()
    m = raster(tris, px)[0] > 0
    r = MARGIN_PX // 2 - 1
    out = m.copy()
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            if dx * dx + dy * dy <= r * r:
                out |= np.roll(np.roll(m, dy, 0), dx, 1)
    return out.astype(np.float32)


def remap_label(ob, spec, regions, variant=None):
    """Planar UVs into the L8 atlas: each plate's front face fills its region; side faces collapse onto the region border
    (zero UV area); back faces collapse to the centre of the 'edge' region (plate-side colour)."""
    me = ob.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    me.uv_layers.new(name="UVMap")
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.normal_update()
    uv = bm.loops.layers.uv.active
    front = Vector(spec["front"])
    right = (-front).cross(Vector((0, 0, 1)))  # viewer's right when facing the plate, z up
    e = regions["edge"]
    back_pt = ((e[0] + e[2]) / 2, (e[1] + e[3]) / 2)
    plates, used = [], set()
    for comp in face_components(bm):
        fronts = [f for f in comp if f.normal.dot(front) > 0.9]
        depth = max(f.calc_center_median().dot(front) for f in fronts)
        fronts = [f for f in fronts if abs(f.calc_center_median().dot(front) - depth) < 1e-4]
        rs = [v.co.dot(right) for f in fronts for v in f.verts]
        zs = [v.co.z for f in fronts for v in f.verts]
        r0, r1, z0, z1 = min(rs), max(rs), min(zs), max(zs)
        c = ((r0 + r1) / 2, (z0 + z1) / 2)
        (pr, pz), name = min(spec["plates"], key=lambda p: (p[0][0] - c[0]) ** 2 + (p[0][1] - c[1]) ** 2)
        assert abs(pr - c[0]) < 0.1 and abs(pz - c[1]) < 0.1 and name not in used, f"{ob.name}: plate at {c} unmatched"
        used.add(name)
        region = name.format(v=variant)
        x0, y0, x1, y1 = regions[region]
        for f in comp:
            back = f.normal.dot(front) < -0.9
            for lp in f.loops:
                if back:
                    lp[uv].uv = back_pt
                else:
                    u = min(max((lp.vert.co.dot(right) - r0) / (r1 - r0), 0), 1)
                    w = min(max((lp.vert.co.z - z0) / (z1 - z0), 0), 1)
                    lp[uv].uv = (x0 + u * (x1 - x0), y0 + w * (y1 - y0))
        aspect = ((r1 - r0) / (z1 - z0)) / ((x1 - x0) / (y1 - y0))
        plates.append({"region": region, "front_faces": len(fronts), "size": [round(r1 - r0, 3), round(z1 - z0, 3)],
                       "aspect_ratio_error": round(abs(aspect - 1), 4)})
    missing = [p[1] for p in spec["plates"] if p[1] not in used]
    bm.to_mesh(me)
    bm.free()
    return {"plates": plates, "fails": ([f"plates not found {missing}"] if missing else [])
            + [f"{p['region']} aspect off {p['aspect_ratio_error']}" for p in plates if p["aspect_ratio_error"] > 0.02]}


def label_report(ob, regions, px=1024):
    """Front faces inside their regions (checked per plate in remap_label), no overlap between non-degenerate UV tris."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    uv = bm.loops.layers.uv.active
    tris = [(p[0], p[k], p[k + 1]) for f in bm.faces for p in [[lp[uv].uv.copy() for lp in f.loops]]
            for k in range(1, len(p) - 1)]
    allu = [c for t in tris for q in t for c in q]
    bm.free()
    count = raster(tris, px)[0]
    return {"uv_min": round(min(allu), 4), "uv_max": round(max(allu), 4), "overlap_texels": int((count > 1).sum()),
            "fails": [f for f, bad in (("uv outside 0..1", min(allu) < 0 or max(allu) > 1),
                                       ("uv overlap", (count > 1).sum() > 0)) if bad]}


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


def bounds_of(o):
    ws = [o.matrix_world @ v.co for v in o.data.vertices]
    return [round(min(w[i] for w in ws), 4) for i in range(3)], [round(max(w[i] for w in ws), 4) for i in range(3)]


def run(asset):
    rec = RECIPES[asset]
    px = rec["px"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts = load_asset(rec)
    regions = json.load(open(ATLAS))["regions"]
    out = os.path.join(M.ROOT, "assets", "textures", "bakes", f"{asset}_{VER}")
    rep = {"asset": asset, "version": VER, "source": f"assets/blender/kit/Kit_{rec['family']}.blend (library load, unchanged)",
           "px": px, "parts": {}, "labels": {}}
    orig = {n: bounds_of(o) for n, o in parts.items()}  # every delivered mesh keeps these bounds (patch Size/CFrame reused)
    baked = []
    for part, r in rec["parts"].items():
        ob = parts[part]
        r = dict(r)
        extra = {}
        occ = stacks = None
        if "chamfers" in r:
            extra["chamfers"] = chamfer(ob, r["chamfers"])
        if "fins" in r:
            ref = ob.copy()
            ref.data = ob.data.copy()  # chamfered body with the original fins, for the rebuild check (not linked)
            occ, stacks = split_stacks(ob)
        trees = asset_trees([o for o in bpy.context.scene.objects if o.type == "MESH"])
        unwrap(ob, rec["mount"], px, trees, r.get("pack"))
        uvr, vis = uv_report(ob, rec["mount"], px, trees)
        masks, r["bounds"] = bake_masks(ob, px, ("P1", "P2", "P3", "P4") if "handling" in r else ("P1", "P2", "P3"))
        for i, m in enumerate(masks):
            M.write_png(os.path.join(out, "masks", f"{asset}_{part}_mask{'P' + str(i + 1)}.png"), np.clip(m, 0, 1))
        pos = masks[3] if len(masks) > 3 else None
        masks = masks[:3]
        fin = raster_faces(ob, lambda bm: [f for c in face_components(bm) if sized(c, FINS["size"]) for f in c], px) \
            if stacks else None
        bevel = bake_bevel_normal(ob, px, r["bevel_normal"]) if "bevel_normal" in r else None
        if bevel is not None:
            M.write_png(os.path.join(out, "masks", f"{asset}_{part}_bevelN.png"), M.n_encode(bevel))
        files, checks = {}, []
        for clean in (False, True):
            maps, F, hproxy, stats = paint_layers(masks, vis, uvr["studs_per_uv"], r, px, clean, fin, pos, bevel)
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
        fails = []
        if stacks:
            assemble_stacks(ob, stacks)
            n_diff, err = stack_error(ob, ref)
            extra["stacks"] = {"groups": 2, "copies": len(stacks), "master_index": FINS["master"],
                               "rebuild_vertex_count_diff": n_diff, "rebuild_max_error": round(err, 6),
                               "fin_texels": round(float(fin[vis].mean()), 4)}
            fails += ["stack rebuild differs from the original fins"] if n_diff or err > 1e-4 else []
            bpy.data.objects.remove(occ, do_unlink=True)
        ob.name = ob.data.name = f"Kit_{asset}_{part}"
        val = K.validate(ob)
        rec_out = {k: v for k, v in r.items() if k not in ("bounds", "fins", "chamfers", "handling")}
        rep["parts"][part] = {"recipe": rec_out, "uv": uvr, "layers": layer_stats, "maps": checks, **extra,
                              "mesh": {k: val[k] for k in ("tris", "uv_layers", "fails")},
                              "fails": uvr["fails"] + fails + [f for f in val["fails"]]
                              + [f"{c['role']}: {f}" for c in checks for f in c["fails"]]}
        baked.append((part, ob))
    l8 = None
    for lname, spec in rec.get("labels", {}).items():
        src = parts[lname]
        for v in spec.get("variants", [None]):
            if v is None:
                ob = src
            else:
                ob = src.copy()
                ob.data = src.data.copy()
                for c in src.users_collection:
                    c.objects.link(ob)
                ob.name = ob.data.name = f"Kit_{asset}_{lname}_SG{v}"
            res = remap_label(ob, spec, regions, v)
            lr = label_report(ob, regions)
            if l8 is None:
                l8 = preview_material(f"Preview_L8_Markings_{VER}", {role: os.path.join(
                    M.LIB, "L8_Markings", f"L8_Markings_{role}.png") for role in ("Color", "Normal", "Roughness", "Metalness")}, None)
            ob.data.materials.clear()
            ob.data.materials.append(l8)
            val = K.validate(ob)
            rep["labels"][ob.name] = {**res, "uv": lr, "mesh": {k: val[k] for k in ("tris", "uv_layers", "fails")},
                                      "fails": res["fails"] + lr["fails"] + val["fails"]}
            baked.append((lname, ob))
        if spec.get("variants"):
            bpy.data.objects.remove(src, do_unlink=True)
    for part, o in baked:  # the delivered mesh fills the same box as the uploaded #069 mesh
        b = bounds_of(o)
        if any(abs(x - y) > 1e-4 for x, y in zip(b[0] + b[1], orig[part][0] + orig[part][1])):
            (rep["parts"].get(part) or rep["labels"][o.name])["fails"].append(f"bounds {b} != original {orig[part]}")
    objs = [o for _, o in baked]
    fbx = os.path.join(M.ROOT, "assets", "export", f"kit_{VER}", f"Kit_{asset}_{VER}.fbx")
    export_candidate(objs, fbx)
    expect = {}
    for o in objs:
        o.data.calc_loop_triangles()
        mn, mx = bounds_of(o)
        expect[o.name] = (len(o.data.loop_triangles), [round(x, 2) for x in mn], [round(x, 2) for x in mx])
    rep["fbx"] = {"file": os.path.relpath(fbx, M.ROOT).replace("\\", "/"), "bytes": os.path.getsize(fbx),
                  "sha256": M.sha256(fbx), "meshes": sorted(expect), "reimport": K.check_fbx(fbx, expect)}
    rep["gpu_bytes_est"] = {k: sum(c["gpu_bytes_est"][k] for p in rep["parts"].values() for c in p["maps"])
                            for k in ("compressed", "uncompressed_rgba8")}
    rep["fails"] = ([f"{p}: {f}" for p, v in rep["parts"].items() for f in v["fails"]]
                    + [f"{p}: {f}" for p, v in rep["labels"].items() for f in v["fails"]] + rep["fbx"]["reimport"]["problems"])
    blend = os.path.join(M.ROOT, "assets", "blender", "materials", f"Bake_{asset}_{VER}.blend")
    os.makedirs(os.path.dirname(blend), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    M.write_json(os.path.join(out, "report.json"), rep)
    for part, v in rep["parts"].items():
        print(f"BAKE {asset}.{part} uv={v['uv']['texel_px_per_stud_p5_p50_p95_visible']} cov={v['uv']['coverage']} "
              f"overlap={v['uv']['overlap_texels']} tris={v['mesh']['tris']} "
              f"{ {k: v[k] for k in ('chamfers', 'stacks') if k in v} } "
              f"layers={ {k: round(x, 4) if isinstance(x, float) else x for k, x in v['layers'].items()} } fails={v['fails']}")
    for name, v in rep["labels"].items():
        print(f"LABEL {name} {[(p['region'], p['aspect_ratio_error']) for p in v['plates']]} overlap={v['uv']['overlap_texels']} "
              f"fails={v['fails']}")
    print(f"BAKE {asset} fbx={rep['fbx']['reimport']} gpu~{rep['gpu_bytes_est']['compressed'] // 1024} KiB fails={rep['fails']}")


if __name__ == "__main__":
    for a in sys.argv[sys.argv.index("--") + 1:]:
        run(a)
