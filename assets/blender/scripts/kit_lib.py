"""UNSEALED environment kit: shared headless-Blender helpers (M7-P3 pilot, #068).

Conventions (assets/README "Conventions"): 1 unit = 1 stud, front faces -Y, pivot at the asset origin,
one material per exported mesh, at most 4 meshes per asset, FBX Forward Z / Up Y / FBX_SCALE_UNITS.
Geometry is built in bmesh (no operators), so every build is deterministic and runs with -b --factory-startup.
"""

import json
import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

# Kit palette: key -> (Roblox Material, Roblox Color hex, preview: metallic, roughness, noise strength).
# Blender colours are a preview only; Studio sets Material + Color on each MeshPart.
PALETTE = {
    "Paint": ("Metal", "#4C5848", 0.30, 0.55, 0.20),  # olive machinery paint
    "Trim": ("Metal", "#2A2D2F", 0.55, 0.45, 0.25),  # dark steel: frames, bolts, handles, skids
    "Galv": ("Metal", "#5E6468", 0.60, 0.42, 0.25),  # galvanised steel: trays, conduit, pipes
    "Face": ("SmoothPlastic", "#C8C4B4", 0.00, 0.40, 0.08),  # gauge faces, rating plates
    "Lens": ("Glass", "#3A2C22", 0.00, 0.08, 0.00),  # dead indicator lenses
    "Porcelain": ("SmoothPlastic", "#6E4C36", 0.00, 0.22, 0.05),  # glazed bushing porcelain
    "Cable": ("Rubber", "#1C1D1E", 0.00, 0.70, 0.10),  # cable bundles
    "TxPaint": ("Metal", "#68725F", 0.30, 0.55, 0.20),  # #068B: paler aged grey-green transformer paint (concept)
    "BoxPaint": ("Metal", "#74766F", 0.30, 0.50, 0.18),  # #068B: warm light-grey junction box paint (concept wall boxes)
    "Wear": ("CorrodedMetal", "#2F2A24", 0.20, 0.75, 0.0),  # #068B: selective wear (skid, hardware), dark tint; see material()
    "Concrete": ("Concrete", "#40464A", 0.00, 0.92, 0.35),  # facility wall concrete (P2 palette)
    "Pier": ("Concrete", "#4B5154", 0.00, 0.90, 0.35),  # #068B: pilaster shaft, one step lighter than the walls
    "Band": ("Concrete", "#3B5242", 0.00, 0.80, 0.30),  # painted lower band (#068B proposal; R7 open)
    "Safety": ("Metal", "#9C7A2C", 0.30, 0.50, 0.20),  # muted safety yellow (breaker surround; provisional)
    "Diffuser": ("Neon", "#C9D2D6", 0.00, 0.30, 0.00),  # lit lens (Neon) / dead lens (Glass) in Studio
}

UV_STUDS_PER_UNIT = 4.0  # constant world-scale UVs across the kit; calibrate once against Studio (see docs)
SHARP_ANGLE = math.radians(30)
EXPORT_DIR = None


def hex_rgb(h):
    h = h.lstrip("#")
    srgb = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.unit_settings.system = "NONE"
    return s


# ---------------------------------------------------------------- preview materials


def material(key):
    name = f"Kit_{PALETTE[key][0]}_{key}"
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    rbx, hx, metal, rough, noise = PALETTE[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    col = hex_rgb(hx) + [1]
    bsdf.inputs["Base Color"].default_value = col
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = rough
    if rbx == "Neon":
        bsdf.inputs["Emission Color"].default_value = col
        bsdf.inputs["Emission Strength"].default_value = 6.0
    if rbx == "CorrodedMetal":
        # Roblox's CorrodedMetal texture is mostly untinted rust (reads 4-9x brighter than its #48443A tint): the same
        # mottled dark-brown / rust approximation kit_mockup.py matched to the D captures. Blender-only approximation.
        tex, coord, mr, mix = (nt.nodes.new(t) for t in ("ShaderNodeTexNoise", "ShaderNodeTexCoord", "ShaderNodeMapRange", "ShaderNodeMix"))
        tex.inputs["Scale"].default_value, tex.inputs["Detail"].default_value = 3.0, 8.0
        nt.links.new(coord.outputs["Object"], tex.inputs["Vector"])
        mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = 0.35, 0.65
        nt.links.new(tex.outputs["Fac"], mr.inputs["Value"])
        mix.data_type = "RGBA"
        # assumption (to confirm in Studio): Color multiplies the texture, so a darker tint scales the #48443A match
        k = sum(a * b for a, b in zip(hex_rgb(hx), (0.2126, 0.7152, 0.0722))) / sum(a * b for a, b in zip(hex_rgb("#48443A"), (0.2126, 0.7152, 0.0722)))
        mix.inputs["A"].default_value = [0.035 * k, 0.028 * k, 0.024 * k, 1]
        mix.inputs["B"].default_value = [0.75 * k, 0.42 * k, 0.22 * k, 1]
        nt.links.new(mr.outputs["Result"], mix.inputs["Factor"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    if noise > 0:
        # subtle procedural break-up so flat colours read as worn paint / concrete in the preview only
        tex = nt.nodes.new("ShaderNodeTexNoise")
        tex.inputs["Scale"].default_value = 1.4
        tex.inputs["Detail"].default_value = 8
        coord = nt.nodes.new("ShaderNodeTexCoord")
        nt.links.new(coord.outputs["Object"], tex.inputs["Vector"])
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.inputs["Factor"].default_value = noise
        mix.inputs["A"].default_value = col
        mix.inputs["B"].default_value = [c * 0.55 for c in col[:3]] + [1]
        nt.links.new(tex.outputs["Fac"], mix.inputs["Factor"])
        ramp = nt.nodes.new("ShaderNodeMapRange")
        ramp.inputs["To Min"].default_value = 0
        ramp.inputs["To Max"].default_value = noise * 1.6
        nt.links.new(tex.outputs["Fac"], ramp.inputs["Value"])
        nt.links.new(ramp.outputs["Result"], mix.inputs["Factor"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
        rr = nt.nodes.new("ShaderNodeMapRange")
        rr.inputs["To Min"].default_value = rough * 0.8
        rr.inputs["To Max"].default_value = min(1, rough * 1.25)
        nt.links.new(tex.outputs["Fac"], rr.inputs["Value"])
        nt.links.new(rr.outputs["Result"], bsdf.inputs["Roughness"])
        bump = nt.nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = 0.06
        nt.links.new(tex.outputs["Fac"], bump.inputs["Height"])
        nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    m["roblox_material"] = rbx
    m["roblox_color"] = hx
    return m


# ---------------------------------------------------------------- geometry builder


def _rot(r):
    """r: None, Matrix, or (rx, ry, rz) degrees (XYZ euler)."""
    if r is None:
        return Matrix.Identity(4)
    if isinstance(r, Matrix):
        return r.to_4x4()
    from mathutils import Euler

    return Euler([math.radians(a) for a in r], "XYZ").to_matrix().to_4x4()


def _bevel_sharp(bm, width, min_angle=50):
    if width <= 0:
        return
    bm.normal_update()
    edges = [
        e
        for e in bm.edges
        if len(e.link_faces) == 2 and math.degrees(e.calc_face_angle(0)) >= min_angle
    ]
    if edges:
        bmesh.ops.bevel(
            bm, geom=edges, offset=width, segments=1, profile=0.5, affect="EDGES", clamp_overlap=True
        )


class Builder:
    """Collects primitives per material key into bmeshes; finalize() turns each into one object."""

    def __init__(self, asset):
        self.asset = asset
        self.parts = {}

    def _bm(self, key):
        if key not in self.parts:
            self.parts[key] = bmesh.new()
        return self.parts[key]

    def _merge(self, key, tmp, matrix):
        bmesh.ops.recalc_face_normals(tmp, faces=tmp.faces)
        bmesh.ops.transform(tmp, matrix=matrix, verts=tmp.verts)
        me = bpy.data.meshes.new("_tmp")
        tmp.to_mesh(me)
        tmp.free()
        self._bm(key).from_mesh(me)
        bpy.data.meshes.remove(me)

    def box(self, key, center, size, bevel=0.0, rot=None):
        tmp = bmesh.new()
        bmesh.ops.create_cube(tmp, size=1.0)
        bmesh.ops.scale(tmp, vec=Vector(size), verts=tmp.verts)
        _bevel_sharp(tmp, min(bevel, min(size) * 0.3))
        self._merge(key, tmp, Matrix.Translation(Vector(center)) @ _rot(rot))

    def box_minmax(self, key, mn, mx, bevel=0.0):
        c = [(a + b) / 2 for a, b in zip(mn, mx)]
        s = [abs(b - a) for a, b in zip(mn, mx)]
        self.box(key, c, s, bevel)

    def cyl(self, key, center, radius, depth, axis="Z", seg=12, bevel=0.0, r2=None, rot=None):
        tmp = bmesh.new()
        bmesh.ops.create_cone(
            tmp, cap_ends=True, cap_tris=False, segments=seg, radius1=radius,
            radius2=radius if r2 is None else r2, depth=depth,
        )
        _bevel_sharp(tmp, min(bevel, depth * 0.3, radius * 0.3))
        base = {"Z": Matrix.Identity(4), "X": Matrix.Rotation(math.radians(90), 4, "Y"),
                "Y": Matrix.Rotation(math.radians(90), 4, "X")}[axis]
        self._merge(key, tmp, Matrix.Translation(Vector(center)) @ _rot(rot) @ base)

    def lathe(self, key, center, profile, axis="X", seg=12):
        """Revolve an open profile [(along, radius), ...] (radius > 0) about the axis; capped at both ends."""
        tmp = bmesh.new()
        rings = []
        for a_, r_ in profile:
            rings.append([tmp.verts.new((r_ * math.cos(2 * math.pi * j / seg), r_ * math.sin(2 * math.pi * j / seg), a_))
                          for j in range(seg)])
        for i in range(len(rings) - 1):
            a, b = rings[i], rings[i + 1]
            for j in range(seg):
                tmp.faces.new((a[j], a[(j + 1) % seg], b[(j + 1) % seg], b[j]))
        tmp.faces.new(list(reversed(rings[0])))
        tmp.faces.new(rings[-1])
        base = {"Z": Matrix.Identity(4), "X": Matrix.Rotation(math.radians(90), 4, "Y"),
                "Y": Matrix.Rotation(math.radians(90), 4, "X")}[axis]
        self._merge(key, tmp, Matrix.Translation(Vector(center)) @ base)

    def ring(self, key, center, R, r, axis="Z", seg=10, rseg=6, rot=None):
        """Torus (lifting eyes, cage rings)."""
        tmp = bmesh.new()
        rings = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            ca, sa = math.cos(a), math.sin(a)
            loop = []
            for j in range(rseg):
                b = 2 * math.pi * j / rseg
                d = R + r * math.cos(b)
                loop.append(tmp.verts.new((d * ca, d * sa, r * math.sin(b))))
            rings.append(loop)
        for i in range(seg):
            for j in range(rseg):
                a, b = rings[i], rings[(i + 1) % seg]
                tmp.faces.new((a[j], b[j], b[(j + 1) % rseg], a[(j + 1) % rseg]))
        base = {"Z": Matrix.Identity(4), "X": Matrix.Rotation(math.radians(90), 4, "Y"),
                "Y": Matrix.Rotation(math.radians(90), 4, "X")}[axis]
        self._merge(key, tmp, Matrix.Translation(Vector(center)) @ _rot(rot) @ base)

    def tube(self, key, points, radius, seg=12, caps=True, matrix=None, t0=None, t1=None):
        """Sweep a circle along a polyline (parallel transport frames); closed with caps."""
        tmp = bmesh.new()
        pts = [Vector(p) for p in points]
        tang = []
        for i in range(len(pts)):
            a = pts[max(i - 1, 0)]
            b = pts[min(i + 1, len(pts) - 1)]
            tang.append((b - a).normalized())
        if t0:
            tang[0] = Vector(t0).normalized()
        if t1:
            tang[-1] = Vector(t1).normalized()
        ref = Vector((0, 0, 1)) if abs(tang[0].z) < 0.9 else Vector((1, 0, 0))
        n = tang[0].cross(ref).normalized()
        rings = []
        for i, p in enumerate(pts):
            if i > 0:
                axis = tang[i - 1].cross(tang[i])
                if axis.length > 1e-6:
                    ang = tang[i - 1].angle(tang[i])
                    n = Matrix.Rotation(ang, 3, axis.normalized()) @ n
            b = tang[i].cross(n).normalized()
            # keep the ring perpendicular at bends: scale by 1/cos(half angle) for mitred joints
            loop = []
            for j in range(seg):
                a = 2 * math.pi * j / seg
                loop.append(tmp.verts.new(p + radius * (math.cos(a) * n + math.sin(a) * b)))
            rings.append(loop)
        for i in range(len(rings) - 1):
            for j in range(seg):
                a, b = rings[i], rings[i + 1]
                tmp.faces.new((a[j], a[(j + 1) % seg], b[(j + 1) % seg], b[j]))
        if caps:
            tmp.faces.new(list(reversed(rings[0])))
            tmp.faces.new(rings[-1])
        self._merge(key, tmp, matrix or Matrix.Identity(4))

    def sweep(self, key, points, profile, up=(0, 0, 1), t0=None, t1=None):
        """Sweep a closed 2D profile [(side, up), ...] along a path whose frames keep `up` fixed (flat bends)."""
        tmp = bmesh.new()
        pts = [Vector(p) for p in points]
        upv = Vector(up)
        rings = []
        for i, p in enumerate(pts):
            t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            if i == 0 and t0:
                t = Vector(t0).normalized()
            if i == len(pts) - 1 and t1:
                t = Vector(t1).normalized()
            side = upv.cross(t).normalized()
            rings.append([tmp.verts.new(p + a * side + b * upv) for a, b in profile])
        n = len(profile)
        for i in range(len(rings) - 1):
            for j in range(n):
                a, b = rings[i], rings[i + 1]
                tmp.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
        tmp.faces.new(list(reversed(rings[0])))
        tmp.faces.new(rings[-1])
        self._merge(key, tmp, Matrix.Identity(4))

    def finalize(self, collection, names=None):
        objs = []
        for key, bm in self.parts.items():
            part = (names or {}).get(key, key)
            ngons = [f for f in bm.faces if len(f.verts) > 4]
            if ngons:
                bmesh.ops.triangulate(bm, faces=ngons)
            uv_box(bm)
            me = bpy.data.meshes.new(f"{self.asset}_{part}")
            bm.to_mesh(me)
            bm.free()
            me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
            me.set_sharp_from_angle(angle=SHARP_ANGLE)
            me.materials.append(material(key))
            ob = bpy.data.objects.new(me.name, me)
            collection.objects.link(ob)
            ob["roblox_material"], ob["roblox_color"] = PALETTE[key][0], PALETTE[key][1]
            objs.append(ob)
        self.parts = {}
        return objs


def uv_box(bm):
    """Constant world-scale box projection: UV = stud coordinates / UV_STUDS_PER_UNIT."""
    uv = bm.loops.layers.uv.verify()
    k = 1.0 / UV_STUDS_PER_UNIT
    bm.normal_update()
    for f in bm.faces:
        n = f.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        u_i, v_i = [(1, 2), (0, 2), (0, 1)][ax]
        for lp in f.loops:
            co = lp.vert.co
            lp[uv].uv = (co[u_i] * k, co[v_i] * k)


# ---------------------------------------------------------------- validation


def validate(ob):
    """Programmatic gate for one exported mesh (the subset of fwjelaa gate A1-A10 that applies to tiling kits)."""
    me = ob.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.normal_update()
    r = {"name": ob.name, "tris": sum(len(f.verts) - 2 for f in bm.faces)}
    r["ngons"] = sum(1 for f in bm.faces if len(f.verts) > 4)
    r["boundary_edges"] = sum(1 for e in bm.edges if e.is_boundary)
    r["non_manifold_edges"] = sum(1 for e in bm.edges if not e.is_manifold and not e.is_boundary)
    r["inconsistent_normal_edges"] = sum(1 for e in bm.edges if e.is_manifold and not e.is_contiguous)
    r["loose"] = sum(1 for v in bm.verts if not v.link_edges) + sum(1 for e in bm.edges if e.is_wire)
    r["degenerate_faces"] = sum(1 for f in bm.faces if f.calc_area() < 1e-7)
    # outward normals per shell: every closed shell must have positive signed volume
    neg = shells = 0
    seen = set()
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, shell = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            shell.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        vol = sum(
            g.verts[0].co.dot(g.verts[i].co.cross(g.verts[i + 1].co)) / 6
            for g in shell
            for i in range(1, len(g.verts) - 1)
        )
        neg += vol < 0
        shells += 1
    r["shells"] = shells
    r["inward_shells"] = neg
    uvl = bm.loops.layers.uv.active
    r["uv_layers"] = len(me.uv_layers)
    if uvl:
        a3 = sum(f.calc_area() for f in bm.faces)
        auv = 0.0
        for f in bm.faces:
            p = [lp[uvl].uv for lp in f.loops]
            auv += abs(sum(p[i].x * p[(i + 1) % len(p)].y - p[(i + 1) % len(p)].x * p[i].y for i in range(len(p)))) / 2
        r["uv_studs_per_unit"] = round(math.sqrt(a3 / auv), 3) if auv else None
    r["materials"] = len([m for m in me.materials if m])
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    zs = [v.co.z for v in bm.verts]
    r["min"] = [round(min(xs), 3), round(min(ys), 3), round(min(zs), 3)]
    r["max"] = [round(max(xs), 3), round(max(ys), 3), round(max(zs), 3)]
    r["transforms_applied"] = ob.matrix_world == Matrix.Identity(4)
    bm.free()
    fails = []
    if r["tris"] > 20000:
        fails.append("tris > 20000")
    if r["ngons"]:
        fails.append("ngons")
    if r["boundary_edges"] or r["non_manifold_edges"]:
        fails.append("not watertight")
    if r["inconsistent_normal_edges"] or r["inward_shells"]:
        fails.append("normals")
    if r["loose"] or r["degenerate_faces"]:
        fails.append("loose/degenerate")
    if r["uv_layers"] != 1:
        fails.append("uv layers")
    if r["materials"] != 1:
        fails.append("materials")
    if not r["transforms_applied"]:
        fails.append("transforms")
    r["fails"] = fails
    return r


def asset_report(name, objs, budget, footprint=None):
    parts = [validate(o) for o in objs]
    mn = [min(p["min"][i] for p in parts) for i in range(3)]
    mx = [max(p["max"][i] for p in parts) for i in range(3)]
    tris = sum(p["tris"] for p in parts)
    fails = [f"{p['name']}: {f}" for p in parts for f in p["fails"]]
    if len(objs) > 4:
        fails.append("more than 4 meshes")
    if tris > budget:
        fails.append(f"tris {tris} > budget {budget}")
    if footprint:
        for i, ax in enumerate("xyz"):
            lo, hi = footprint[i]
            if mn[i] < lo - 1e-3 or mx[i] > hi + 1e-3:
                fails.append(f"bounds {ax} [{mn[i]}, {mx[i]}] outside [{lo}, {hi}]")
    return {
        "asset": name,
        "meshes": len(objs),
        "tris": tris,
        "budget": budget,
        "bounds_min": mn,
        "bounds_max": mx,
        "size": [round(b - a, 3) for a, b in zip(mn, mx)],
        "pivot": "origin (0,0,0)",
        "parts": [{k: p[k] for k in ("name", "tris", "uv_studs_per_unit")} | {
            "roblox": f"{bpy.data.objects[p['name']]['roblox_material']} {bpy.data.objects[p['name']]['roblox_color']}"
        } for p in parts],
        "fails": fails,
    }


# ---------------------------------------------------------------- export


def export_fbx(objs, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.context.view_layer.update()
    for o in list(bpy.context.view_layer.objects):
        if o is not None:  # stale entries right after check_fbx removed its re-imported objects
            o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="STRIP",
        embed_textures=False, use_mesh_modifiers=True, mesh_smooth_type="FACE",
    )
    return os.path.getsize(path)


def check_fbx(path, expect):
    """Re-import the FBX into a scratch scene and compare mesh names, tris and bounds (export integrity)."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path, axis_forward="Z", axis_up="Y")
    new = [o for o in bpy.data.objects if o not in before]
    got = {}
    for o in new:
        if o.type != "MESH":
            continue
        o.data.calc_loop_triangles()
        ws = [o.matrix_world @ v.co for v in o.data.vertices]
        got[o.name.split(".")[0]] = {
            "tris": len(o.data.loop_triangles),
            "min": [round(min(w[i] for w in ws), 2) for i in range(3)],
            "max": [round(max(w[i] for w in ws), 2) for i in range(3)],
        }
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.context.view_layer.update()
    problems = []
    for name, (tris, mn, mx) in expect.items():
        g = got.get(name)
        if not g:
            problems.append(f"{name} missing")
            continue
        if g["tris"] != tris:
            problems.append(f"{name} tris {g['tris']} != {tris}")
        if any(abs(a - b) > 0.02 for a, b in zip(g["min"] + g["max"], mn + mx)):
            problems.append(f"{name} bounds {g['min']} {g['max']} != {mn} {mx}")
    return {"meshes": len(got), "problems": problems}


# ---------------------------------------------------------------- review renders


def engine_eevee():
    ids = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    return next(i for i in ids if "EEVEE" in i)


def studio(scene, res=(480, 480)):
    scene.render.engine = engine_eevee()
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "AgX"
    w = bpy.data.worlds.new("Studio")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.21, 0.19, 0.17, 1)
    bg.inputs["Strength"].default_value = 0.55
    scene.world = w
    for name, loc, energy, size in (
        ("Key", (-6, -8, 9), 1400, 5),
        ("Fill", (8, -5, 4), 450, 6),
        ("Rim", (2, 9, 8), 900, 4),
    ):
        ld = bpy.data.lights.new(name, "AREA")
        ld.energy, ld.size = energy, size
        lo = bpy.data.objects.new(name, ld)
        lo.location = loc
        lo.rotation_euler = (Vector((0, 0, 1)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lo)
    floor = bpy.data.meshes.new("Floor")
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=60)
    bm.to_mesh(floor)
    bm.free()
    fo = bpy.data.objects.new("Preview_Floor", floor)
    fm = bpy.data.materials.new("Preview_Floor")
    fm.use_nodes = True
    next(n for n in fm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.16, 0.145, 0.13, 1)
    floor.materials.append(fm)
    scene.collection.objects.link(fo)


def bounds(objs):
    ws = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    mn = Vector([min(w[i] for w in ws) for i in range(3)])
    mx = Vector([max(w[i] for w in ws) for i in range(3)])
    return mn, mx


def render_views(scene, objs, out_dir, prefix, views, res=480, lens=50):
    """views: list of (label, azimuth deg from front (-Y), elevation deg) or 'wire'. Returns file list."""
    os.makedirs(out_dir, exist_ok=True)
    mn, mx = bounds(objs)
    c = (mn + mx) / 2
    radius = (mx - mn).length / 2
    floor = bpy.data.objects.get("Preview_Floor")
    if floor:
        floor.location.z = mn.z - 0.002  # review floor under each asset, whatever its pivot
    cam_d = bpy.data.cameras.new("ReviewCam")
    cam_d.lens = lens
    cam = bpy.data.objects.new("ReviewCam", cam_d)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.resolution_x = scene.render.resolution_y = res
    fov = 2 * math.atan(18 / lens)
    dist = radius / math.sin(fov / 2) * 1.02
    files = []
    wire_objs = []
    for label, az, el in views:
        if label == "wire":
            for o in objs:
                w = o.copy()
                w.data = o.data
                mod = w.modifiers.new("W", "WIREFRAME")
                mod.thickness = 0.012
                mod.use_replace = True
                wm = bpy.data.materials.get("Preview_Wire") or bpy.data.materials.new("Preview_Wire")
                wm.use_nodes = True
                next(n for n in wm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.9, 0.75, 0.3, 1)
                w.material_slots[0].link = "OBJECT"
                w.material_slots[0].material = wm
                scene.collection.objects.link(w)
                wire_objs.append(w)
        a, e = math.radians(az), math.radians(el)
        d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
        cam.location = c + d * dist
        cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        f = os.path.abspath(os.path.join(out_dir, f"{prefix}_{label}.png"))
        scene.render.filepath = f
        bpy.ops.render.render(write_still=True)
        files.append(f)
        for w in wire_objs:
            bpy.data.objects.remove(w, do_unlink=True)
        wire_objs = []
    bpy.data.objects.remove(cam, do_unlink=True)
    return files


def write_json(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=1)
