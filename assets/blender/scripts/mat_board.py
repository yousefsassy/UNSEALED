"""UNSEALED material review board (#072). BLENDER PREVIEWS ONLY: not Roblox captures, never an appearance verdict.
v071 version: assets/blender/archive/mat_v071/mat_board.py.

Run (repo root, after mat_tile.py and mat_bake.py):
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup --python assets/blender/scripts/mat_board.py
Writes assets/blender/materials/Material_Preview_v072.blend (one scene per lighting set-up, shared asset collections)
and docs/screenshots/M7_P3_materials/v072/: one PNG per scene, BOARD_material_v072.png, MAPS_v072.png.
Lighting is a rough proxy: EEVEE, no ray tracing, Ambient at the M7 value (76,82,94); see M7_P3_MATERIAL_STUDY 4.3.
"""

import math
import os
import sys

import bmesh
import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mat_lib as M  # noqa: E402
import mat_tile as T  # noqa: E402

MAT_DIR = os.path.join(M.ROOT, "assets", "blender", "materials")
BAKES = os.path.join(M.ROOT, "assets", "textures", "bakes")
VER = "v072"
SHOTS = os.path.join(M.ROOT, "docs", "screenshots", "M7_P3_materials", VER)
HEROES = {"JunctionBox": (0, 0, 4.0), "Transformer": (12, -2, 0), "Switchgear": (21, -1, 0),
          "BreakerSurround": (6.5, 0, 3.2)}  # name -> placement
# Switchgear row left to right from the operator: SG-1..SG-4 = Roblox Switchgear_4.._1 and their approved part colours
SG_ROW = [(1, "#4E5848"), (2, "#4A5547"), (3, "#505B49"), (4, "#4C5848")]
SG_REF = "#4C5848"  # Switchgear_1 colour = tint_ref (per-instance tint = tint_ref * lin(col) / lin(SG_REF))
RES = (960, 600)
AMBIENT = M.srgb_to_lin(np.array([76, 82, 94], np.float32) / 255)


# ---------------------------------------------------------------- materials and geometry


def tile_material(name):
    d = os.path.join(M.LIB, name)
    mat = bpy.data.materials.new(f"Lib_{name}")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for role, sock in (("Color", "Base Color"), ("Roughness", "Roughness"), ("Metalness", "Metallic"), ("Normal", None)):
        p = os.path.join(d, f"{name}_{role}.png")
        if not os.path.exists(p):
            continue
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(p)
        t.image.colorspace_settings.name = "sRGB" if role == "Color" else "Non-Color"
        if sock:
            nt.links.new(t.outputs["Color"], bsdf.inputs[sock])
        else:
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(t.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def box(name, size, loc, spt, mat, col):
    """Box with world-scale UVs (studs / StudsPerTile), as a MaterialVariant maps onto a Part face."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    uv = bm.loops.layers.uv.verify()
    bm.normal_update()
    for f in bm.faces:
        ax = max(range(3), key=lambda i: abs(f.normal[i]))
        u_i, v_i = [(1, 2), (0, 2), (0, 1)][ax]
        for lp in f.loops:
            lp[uv].uv = ((lp.vert.co[u_i] + loc[u_i]) / spt, (lp.vert.co[v_i] + loc[v_i]) / spt)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    ob.location = loc
    col.objects.link(ob)
    return ob


def cylinder(name, r, hgt, loc, spt, mat, col, seg=48):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=hgt)
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:
        cap = len(f.verts) > 4
        for lp in f.loops:
            x, y, z = lp.vert.co
            if cap:
                lp[uv].uv = (x / spt, y / spt)
            else:
                a = math.atan2(y, x) % (2 * math.pi)
                if a < 1e-4 and any(math.atan2(v.co.y, v.co.x) % (2 * math.pi) > math.pi for v in f.verts):
                    a = 2 * math.pi
                lp[uv].uv = (a * r / spt, (z + hgt / 2) / spt)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.polygons.foreach_set("use_smooth", [len(p.vertices) == 4 for p in me.polygons])
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    ob.location = loc
    col.objects.link(ob)
    return ob


def append_hero(asset, loc, col, clean=False, keep=lambda n: True, tint_mul=None, suffix=""):
    """Copy the baked work file's asset collection in; repoint images (clean/ = the unweathered comparison maps).
    keep filters object names (Switchgear face variants); tint_mul scales the TintMask colour (per-instance tint)."""
    path = os.path.join(MAT_DIR, f"Bake_{asset}_{VER}.blend")
    if not os.path.exists(path):
        return []
    with bpy.data.libraries.load(path, link=False) as (src, dst):
        dst.objects = [n for n in src.objects if n.startswith(f"Kit_{asset}_") and keep(n)]
    d = os.path.join(BAKES, f"{asset}_{VER}", "clean" if clean else "")
    out = []
    for o in dst.objects:  # each append makes new object, mesh and material copies
        o.name = o.name.split(".")[0] + ("_Original" if clean else "_Weathered") + suffix
        if tint_mul is not None and "tint_node" in o.data.materials[0]:
            o.data.materials[0] = o.data.materials[0].copy()
            t = o.data.materials[0].node_tree.nodes[o.data.materials[0]["tint_node"]]
            sock = next(s for s in t.inputs if s.identifier == "B_Color")
            sock.default_value = (*(np.array(sock.default_value[:3]) * tint_mul), 1)
        for n in o.data.materials[0].node_tree.nodes:
            if n.type != "TEX_IMAGE" or "L8_Markings" in n.image.filepath:
                continue
            if n.type == "TEX_IMAGE":
                base = os.path.basename(bpy.path.abspath(n.image.filepath))
                n.image = bpy.data.images.load(os.path.join(d, base), check_existing=True)
                n.image.colorspace_settings.name = "sRGB" if base.endswith("_Color.png") else "Non-Color"
                if base.endswith("_Color.png"):
                    n.image.alpha_mode = "STRAIGHT"
        o.location = loc
        col.objects.link(o)
        out.append(o)
    return out


# ---------------------------------------------------------------- scenes


def new_scene(name, cols, world_rgb, world_strength, exposure=0.0):
    sc = bpy.data.scenes.new(name)
    for c in cols:
        sc.collection.children.link(c)
    ids = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = next(i for i in ids if "EEVEE" in i)
    sc.render.resolution_x, sc.render.resolution_y = RES
    sc.render.resolution_percentage = 100
    sc.eevee.taa_render_samples = 32
    if hasattr(sc.eevee, "use_raytracing"):
        sc.eevee.use_raytracing = False
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = exposure
    w = bpy.data.worlds.new(name)
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (*world_rgb, 1)
    bg.inputs["Strength"].default_value = world_strength
    sc.world = w
    return sc


def light(sc, kind, name, loc, rot, energy, rgb, **kw):
    ld = bpy.data.lights.new(name, kind)
    ld.energy, ld.color = energy, rgb
    for k, v in kw.items():
        setattr(ld, k, v)
    ob = bpy.data.objects.new(name, ld)
    ob.location, ob.rotation_euler = loc, [math.radians(a) for a in rot]
    sc.collection.objects.link(ob)
    return ob


def camera(sc, loc, target, lens, caption):
    cd = bpy.data.cameras.new(sc.name)
    cd.lens = lens
    cam = bpy.data.objects.new(sc.name + "_Cam", cd)
    cam.location = loc
    d = (np.array(target) - np.array(loc)).astype(float)
    cam.rotation_euler = (math.atan2(math.hypot(d[0], d[1]), -d[2]), 0, math.atan2(d[1], d[0]) - math.pi / 2)
    sc.collection.objects.link(cam)
    sc.camera = cam
    td = bpy.data.curves.new(sc.name + "_Caption", "FONT")
    td.body = f"BLENDER PREVIEW - not a Roblox capture | {caption}"
    td.size = 0.0105 * 50 / lens
    tx = bpy.data.objects.new(sc.name + "_Caption", td)
    half_w = 18 / lens
    tx.location = (-half_w * 0.96, -half_w * RES[1] / RES[0] * 0.92, -1)
    tx.parent = cam
    m = bpy.data.materials.new(sc.name + "_CaptionMat")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission")
    e.inputs["Color"].default_value = (1, 0.85, 0.2, 1)
    nt.links.new(e.outputs[0], nt.nodes.new("ShaderNodeOutputMaterial").inputs["Surface"])
    td.materials.append(m)
    sc.collection.objects.link(tx)
    return cam


def render(sc, name):
    sc.render.filepath = os.path.join(SHOTS, name)
    sc.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True, scene=sc.name)
    return sc.render.filepath + ".png"


# ---------------------------------------------------------------- 2D sheets


def thumb(path, n=256, tint=None):
    a = M.read_png(path).astype(np.float32) / 255
    if a.shape[2] == 1:
        a = np.repeat(a, 3, -1)
    if tint is not None and a.shape[2] == 4:  # show the colour map as Roblox would draw it at Color = tint
        a = np.concatenate([M.lin_to_srgb(M.srgb_to_lin(a[..., :3]) * (1 + (M.hex_lin(tint) - 1) * a[..., 3:4])), a[..., 3:]], -1)
    a = a[..., :3]
    while a.shape[0] > n:
        a = M.half(a)
    if a.shape[0] < n:
        a = np.repeat(np.repeat(a, n // a.shape[0], 0), n // a.shape[1], 1)
    return a


def maps_sheet():
    rows = []
    for name in [*T.SETS, "L8_Markings"]:
        d = os.path.join(M.LIB, name)
        row = [thumb(os.path.join(d, f"{name}_{r}.png")) if os.path.exists(os.path.join(d, f"{name}_{r}.png"))
               else np.zeros((256, 256, 3), np.float32) for r in ("Color", "Normal", "Roughness", "Metalness")]
        rows.append(np.concatenate(row + [np.zeros((256, 256 * 4, 3), np.float32)], 1))
    import json
    for asset in HEROES:
        rp = os.path.join(BAKES, f"{asset}_{VER}", "report.json")
        if not os.path.exists(rp):
            continue
        rep = json.load(open(rp))
        for part, v in rep["parts"].items():
            b = os.path.join(BAKES, f"{asset}_{VER}", f"{asset}_{part}")
            col = M.read_png(b + "_Color.png").astype(np.float32) / 255
            alpha = np.repeat(col[..., 3:4], 3, -1)
            while alpha.shape[0] > 256:
                alpha = M.half(alpha)
            row = [thumb(b + "_Color.png", tint=v["recipe"]["tint_ref"]), alpha] + [
                thumb(f"{b}_{r}.png") for r in ("Normal", "Roughness", "Metalness")] + [
                thumb(os.path.join(BAKES, f"{asset}_{VER}", "masks", f"{asset}_{part}_mask{p}.png")) for p in ("P1", "P2", "P3")]
            rows.append(np.concatenate(row, 1))
    sheet = np.concatenate(rows[::-1], 0)  # first set on top (arrays are bottom-up)
    M.write_png(os.path.join(SHOTS, "MAPS_v072.png"), sheet)


def board(paths):
    tiles = [M.load(p)[..., :3] for p in paths]
    tiles = [np.clip(t, 0, 1) for t in tiles] + [np.zeros_like(tiles[0])] * (-len(tiles) % 3)
    rows = [np.concatenate(tiles[i:i + 3], 1) for i in range(0, len(tiles), 3)]
    M.write_png(os.path.join(SHOTS, "BOARD_material_v072.png"), np.concatenate(rows[::-1], 0))  # row 0 = bottom


# ---------------------------------------------------------------- main


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lib = bpy.data.collections.new("Library_Swatches")
    room = bpy.data.collections.new("Room_Context")
    eq = bpy.data.collections.new("Equipment_Weathered")
    cl = bpy.data.collections.new("Equipment_Original")
    mats = {n: tile_material(n) for n in T.SETS if os.path.exists(os.path.join(M.LIB, n))}
    for i, (n, m) in enumerate(mats.items()):  # swatches at y = 40: 6x6 slab plus a pipe, StudsPerTile as in Roblox
        spt = T.SETS[n][4]
        x, z = (i % 4) * 9.0, 10.7 - (i // 4) * 7.5
        box(f"Swatch_{n}", (6, 0.6, 6), (x, 40, z), spt, m, lib)
        cylinder(f"Pipe_{n}", 0.7, 6, (x + 3.9, 39.2, z), spt, m, lib)
    box("Floor_L3", (60, 30, 1), (8, -6, -0.5), 10, mats["L3_WornFloor"], room)
    box("Wall_L1", (60, 1, 14), (8, 0.5, 7), 8, mats["L1_FormworkConcrete"], room)
    box("Band_L2", (60, 0.06, 3.5), (8, -0.03, 1.75), 8, mats["L2_PaintedBand"], room)
    ceil = bpy.data.collections.new("Ceiling")
    box("Ceiling_L4", (60, 30, 1), (8, -6, 14.5), 8, mats["L4_CeilingConcrete"], ceil)
    box("Skid_L6", (5, 3.4, 0.35), (12, -2, -0.15), 4, mats["L6_DarkRust"], room)
    cylinder("Conduit_L7", 0.35, 50, (8, -0.6, 12.0), 4, mats["L7_GalvanisedSteel"], room).rotation_euler = (0, math.pi / 2, 0)
    for a, loc in HEROES.items():
        if a != "Switchgear":
            append_hero(a, loc, eq)
    for k, (sg, col) in enumerate(SG_ROW):  # one shared bake, individual ID plates and tints (owner #072)
        append_hero("Switchgear", (21 + 3.4 * k, -1, 0), eq, keep=lambda n, sg=sg: "_Face_SG" not in n or n.endswith(f"SG{sg}"),
                    tint_mul=M.hex_lin(col) / M.hex_lin(SG_REF), suffix=f"_SG{sg}")
    append_hero("JunctionBox", (-11, 0, 4.0), cl, clean=True)
    marks = bpy.data.collections.new("Markings_Atlas")
    box("Plate_L8", (6, 0.1, 6), (3, 60, 3), 6, tile_material("L8_Markings"), marks)  # front face UV = atlas 0..1

    shots = []
    sc = new_scene("A_Neutral_Library", [lib], (0.5, 0.5, 0.5), 0.8)
    light(sc, "SUN", "Key", (0, 0, 10), (50, 0, -30), 1.5, (1, 1, 1))
    camera(sc, (14.5, 6, 7.0), (14.5, 40, 7.0), 32, "library v1 swatches L1 L2 L3 L4 L6 L7galv L7bare (StudsPerTile scale), neutral light")
    shots.append(render(sc, "A_neutral_library"))

    sc = new_scene("B_Neutral_OriginalVsWeathered", [room, eq, cl], (0.5, 0.5, 0.5), 0.8)
    light(sc, "SUN", "Key", (0, 0, 10), (50, 0, -25), 1.5, (1, 1, 1))
    camera(sc, (-5.5, -19, 5.0), (-5.5, 0, 4.0), 30, "JunctionBox: original (left, clean maps) vs weathered (right), neutral light")
    shots.append(render(sc, "B_original_vs_weathered"))

    sc = new_scene("C_Cool_Industrial", [room, ceil, eq], tuple(AMBIENT), 1.0)
    light(sc, "AREA", "Tube", (4, -5, 13.0), (0, 0, 0), 900, (0.80, 0.90, 1.0), shape="RECTANGLE", size=6, size_y=0.4)
    camera(sc, (-6, -15, 6.5), (8, 0, 3.0), 30, "cool overhead fluorescent + M7 Ambient (76,82,94)")
    shots.append(render(sc, "C_cool_industrial"))

    sc = new_scene("D_Warm_Task", [room, ceil, eq], tuple(AMBIENT * 0.6), 1.0)
    light(sc, "SPOT", "TaskLamp", (6, -9, 10), (50, 0, 25), 2500, (1.0, 0.66, 0.38), spot_size=math.radians(70), spot_blend=0.5)
    camera(sc, (-6, -15, 6.5), (8, 0, 3.0), 30, "warm amber task lamp, dimmed Ambient")
    shots.append(render(sc, "D_warm_task"))

    sc = new_scene("E_Flashlight_Closeup", [room, ceil, eq], tuple(AMBIENT * 0.25), 1.0)
    cam = camera(sc, (4.2, -4.6, 2.8), (1.6, -1.0, 1.4), 35, "flashlight close-up (camera spot): roughness and normal response")
    fl = light(sc, "SPOT", "Flashlight", tuple(cam.location), (0, 0, 0), 150, (1.0, 0.95, 0.88), spot_size=math.radians(38),
               spot_blend=0.35)
    fl.rotation_euler = cam.rotation_euler
    shots.append(render(sc, "E_flashlight_closeup"))

    sc = new_scene("F_Markings_Atlas", [marks], (0.5, 0.5, 0.5), 0.5)
    light(sc, "SUN", "Raking", (0, 0, 10), (80, 0, -35), 2.0, (1, 0.97, 0.92))  # low angle shows engraving and emboss
    camera(sc, (3, 46, 3), (3, 60, 3), 50, "L8 markings atlas (whole 1024 atlas at ~0.6x), raking neutral light")
    shots.append(render(sc, "F_markings_atlas"))

    sc = new_scene("G_Labels_Closeup", [room, ceil, eq], tuple(AMBIENT * 0.5), 1.0)
    light(sc, "AREA", "Tube", (0.5, -4, 13.0), (0, 0, 0), 600, (0.80, 0.90, 1.0), shape="RECTANGLE", size=6, size_y=0.4)
    cam = camera(sc, (1.0, -5.6, 6.4), (1.0, -1.0, 6.1), 32, "JunctionBox JB-2 labels and warning plate at ~4.6 studs, tube + flashlight")
    fl = light(sc, "SPOT", "Flashlight", tuple(cam.location), (0, 0, 0), 60, (1.0, 0.95, 0.88), spot_size=math.radians(45),
               spot_blend=0.4)
    fl.rotation_euler = cam.rotation_euler
    shots.append(render(sc, "G_labels_closeup"))

    sc = new_scene("H_Switchgear_Row", [room, ceil, eq], tuple(AMBIENT), 1.0)
    light(sc, "AREA", "Tube", (26.1, -6, 12.0), (0, 0, 0), 1200, (0.80, 0.90, 1.0), shape="RECTANGLE", size=14, size_y=0.4)
    camera(sc, (26.1, -15.5, 5.0), (26.1, -1.5, 4.2), 30, "Switchgear SG-1..SG-4: one shared bake, own tints and ID plates (repetition check)")
    shots.append(render(sc, "H_switchgear_row"))

    sc = new_scene("I_Transformer_Fins", [room, ceil, eq], tuple(AMBIENT), 1.0)
    light(sc, "AREA", "Tube", (12, -6, 12.0), (0, 0, 0), 900, (0.80, 0.90, 1.0), shape="RECTANGLE", size=6, size_y=0.4)
    camera(sc, (18.5, -10.5, 5.5), (12, -2, 2.8), 35, "Transformer v2: stacked fins, fin grime cap, bevel normal, chamfers")
    shots.append(render(sc, "I_transformer_fins"))

    for s in list(bpy.data.scenes):
        if s.name == "Scene":
            bpy.data.scenes.remove(s)
    os.makedirs(MAT_DIR, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(MAT_DIR, f"Material_Preview_{VER}.blend"), compress=True)
    board(shots)
    maps_sheet()
    print("BOARD", shots)


if __name__ == "__main__":
    main()
