"""#075B review boards (Blender previews, never Roblox captures): the new textures and meshes in two vignettes built to the real
room sizes, under neutral, cyan, amber and flashlight light.

  blender -b --factory-startup --python assets/blender/scripts/corridor_board.py [-- --only tunnel neutral]
Writes assets/blender/materials/Preview_Corridors_075B.blend and docs/screenshots/M7_P3_corridors_075B/views/*.jpg.
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402
import mat_board as MB  # noqa: E402
import mat_lib as M  # noqa: E402
import mat_tile as T  # noqa: E402

KIT = os.path.join(M.ROOT, "assets", "blender", "kit")
SHOTS = os.path.join(M.ROOT, "docs", "screenshots", "M7_P3_corridors_075B", "views")
SPT = {n: v[4] for n, v in T.SETS.items()}
MATS, SRC = {}, {}


def mat(name, tint="#FFFFFF", scale=1.0):
    """Library material with a part-colour multiplier; 'Painted' = UNS_L7_PaintedSteel (galvanised colour, band normal, no metal)."""
    key = (name, tint, scale)
    if key in MATS:
        return MATS[key]
    base = {"Painted": "L7_GalvanisedSteel", "L1D_DampConcrete": "L1D_DampConcrete"}.get(name, name)
    m = MB.tile_material(base)
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    if name == "Painted":
        for ln in list(bsdf.inputs["Metallic"].links) + list(bsdf.inputs["Normal"].links):
            nt.links.remove(ln)
        bsdf.inputs["Metallic"].default_value = 0
    if name == "L1D_DampConcrete":  # the reused L1 normal
        t, nm = nt.nodes.new("ShaderNodeTexImage"), nt.nodes.new("ShaderNodeNormalMap")
        t.image = bpy.data.images.load(os.path.join(M.LIB, "L1_FormworkConcrete", "L1_FormworkConcrete_Normal.png"))
        t.image.colorspace_settings.name = "Non-Color"
        nt.links.new(t.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    src = bsdf.inputs["Base Color"].links[0].from_socket
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
    mix.inputs["Factor"].default_value = 1
    a, b = [i for i in mix.inputs if i.type == "RGBA"]
    nt.links.new(src, a)
    b.default_value = (*K.hex_rgb(tint), 1)
    nt.links.new(next(o for o in mix.outputs if o.type == "RGBA"), bsdf.inputs["Base Color"])
    if scale != 1:
        uv, mp = nt.nodes.new("ShaderNodeUVMap"), nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (scale,) * 3
        nt.links.new(uv.outputs[0], mp.inputs[0])
        for t in [n for n in nt.nodes if n.type == "TEX_IMAGE"]:
            nt.links.new(mp.outputs[0], t.inputs[0])
    MATS[key] = m
    return m


def plain(hx, rough, emit=0):
    key = (hx, rough, emit)
    if key not in MATS:
        m = MATS[key] = bpy.data.materials.new("Plain")
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (*K.hex_rgb(hx), 1), rough
        b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (*K.hex_rgb(hx), 1), emit
    return MATS[key]


def atlas(blend):
    if ("atlas", blend) not in MATS:
        m = MATS["atlas", blend] = MB.tile_material("L10_FieldAtlas")
        nt = m.node_tree
        if blend:
            m.surface_render_method = "BLENDED"
            t = next(n for n in nt.nodes if n.type == "TEX_IMAGE" and n.image.colorspace_settings.name == "sRGB")
            t.image.alpha_mode = "CHANNEL_PACKED"
            nt.links.new(t.outputs["Alpha"], next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED").inputs["Alpha"])
    return MATS["atlas", blend]


def slab(col, mn, mx, name, tint="#FFFFFF", m=None, rot=None, cyl=None):
    B = K.Builder("Preview")
    c, s = [(a + b) / 2 for a, b in zip(mn, mx)], [abs(b - a) for a, b in zip(mn, mx)]
    if cyl:
        B.cyl("Bare", c, min(s) / 2, max(s), axis=cyl, seg=24)
    else:
        B.box("Bare", c, s, rot=rot)
    o = B.finalize(col)[0]
    if not m:
        k = 4.0 / SPT[name]
        for d in o.data.uv_layers.active.data:
            d.uv = d.uv * k
    o.data.materials[0] = m or mat(name, tint)
    return o


def put(col, name, loc, rz=0, look=None, scale=1.0, extra=None):
    o = SRC[name].copy()
    o.matrix_world = Matrix.Translation(Vector(loc)) @ (extra or Matrix.Identity(4)) @ Matrix.Rotation(math.radians(rz), 4, "Z") @ Matrix.Scale(scale, 4)
    if look:
        o.material_slots[0].link = "OBJECT"
        o.material_slots[0].material = look
    col.objects.link(o)
    return o


def detail(col, name, centre, rz=0, floor=False, size=1.0, sx=1.0, flip=False):
    """Atlas quad 0.02 in front of its surface. Wall: rz turns the -Y facing quad. floor: lies face up."""
    src = SRC["Detail_" + name]
    mn, mx = K.bounds([src])
    o = src.copy()
    R = Matrix.Rotation(math.radians(rz), 4, "Z") @ (Matrix.Rotation(math.radians(-90), 4, "X") if floor else Matrix.Identity(4))
    if flip:
        R = R @ Matrix.Rotation(math.pi, 4, "Y")
    n = R @ Vector((0, -1, 0))
    o.matrix_world = Matrix.Translation(Vector(centre) + n * 0.02) @ R @ Matrix.Diagonal((size * sx, 1, size, 1)) @ Matrix.Translation(-(mn + mx) / 2)
    o.material_slots[0].link = "OBJECT"
    o.material_slots[0].material = atlas(True)
    col.objects.link(o)


STEAM = lambda: mat("L9_AgedSteamPipe")  # noqa: E731
BARE = lambda h="#484848": mat("L7_BareSteel", h)  # noqa: E731
PAINT = lambda h: mat("Painted", h, 2)  # noqa: E731


def tunnel(col):
    """Bend of the service tunnel: x -4..4 = rbx -61..-53, y 0 = the bend wall (z -146), height 11. The main runs at 10.25."""
    L1, LD = "L1_FormworkConcrete", "L1D_DampConcrete"
    warm = "#DCDACB"
    slab(col, (-4, 0, 0), (12, .4, 11), LD, warm)
    slab(col, (-4.4, -24, 0), (-4, 0, 11), LD, warm)
    slab(col, (4, -24, 0), (4.4, -8, 11), L1, warm)
    slab(col, (-4, -24, -.4), (12, 0, 0), "L3_WornFloor", "#CFCABB")
    slab(col, (-4, -24, 11), (12, 0, 11.4), "L4_CeilingConcrete", "#D8D4C8")
    for y in (-10, -18):
        for s in (-1, 1):
            slab(col, (s * 4, y - .8, 0), (s * 3.82, y + .8, 11), L1, "#C2C4BE")
            slab(col, (s * 3.1 - .45, y - .8, 8.45), (s * 3.1 + .45, y + .8, 11.75), L1, "#C2C4BE", rot=(0, -45 * s, 0))
        slab(col, (-4, y - .8, 10.6), (4, y + .8, 11), L1, "#C2C4BE")
    for a, b, ax in (((-3.7, -24, 9.8), (-2.8, -2.1, 10.7), "Y"), ((-1.9, -1.2, 9.8), (12, -.3, 10.7), "X")):
        slab(col, a, b, "L9_AgedSteamPipe", cyl=ax)
    # elbow: local +X in, +Y out; here the run comes from the right along -X and turns to -Y (towards the viewer)
    put(col, "SteamElbow90", (-1.9, -.75, 10.25), 180, STEAM())
    for loc, rz in (((-3.25, -2.2, 10.25), 90), ((-1.8, -.75, 10.25), 0), ((4.4, -.75, 10.25), 0), ((-3.25, -13.5, 10.25), 90)):
        put(col, "Kit_Pipe_FlangeJoint_Flange", loc, rz, STEAM(), 0.9)
    put(col, "GaugeBoard_Board", (-2.55, 0, 5.4), look=PAINT("#3E433D"))
    put(col, "GaugeBoard_Bare", (-2.55, 0, 5.4), look=BARE())
    put(col, "GaugeBoard_Face", (-2.55, 0, 5.4), look=atlas(False))
    slab(col, (.6, -.3, 3.1), (1.4, 0, 5.3), "", m=PAINT("#4A4E46"))  # existing BendBox
    slab(col, (3.2, -14, 9), (3.6, -8, 9.4), "L7_GalvanisedSteel", "#6A6A66", cyl="Y")
    for n, c, rz, kw in (("damp_base", (0, 0, 1.2), 0, {}), ("damp_base", (-4, -4.6, 1.2), 90, {"sx": 1.15}), ("contact_strip", (-4, -13.5, .8), 90, {"sx": .7}),
                         ("contact_strip", (4, -13.6, .8), -90, {"sx": .8}), ("leak_joint", (-4, -5.2, 5.9), 90, {}),
                         ("leak_run", (2.9, 0, 6), 0, {}), ("rust_run", (-.25, 0, 7.75), 0, {}), ("rust_run", (-4, -2.2, 7.7), 90, {}),
                         ("leak_run", (4, -15, 6.6), -90, {}), ("sign_power_room", (4, -14.2, 4.9), -90, {"size": .85})):
        detail(col, n, c, rz, **kw)
    detail(col, "floor_spot", (-2.3, -4.6, 0), floor=True)
    detail(col, "contact_strip", (0, -.8, 0), 0, floor=True)
    detail(col, "contact_strip", (-3.2, -4.6, 0), 90, floor=True, sx=1.15)
    slab(col, (-.3, -4.3, 10.4), (.3, -3.7, 11), "", m=plain("#E8A64A", .4, 3))


def corridor(col):
    """Bay 3 of the main corridor, seen from the opposite side: y 0 = east wall (x 6), x = -(z + 40), cabinet at x 0."""
    L1, cold = "L1_FormworkConcrete", "#E6ECF2"
    slab(col, (-13, 0, 0), (13, .4, 12), L1)
    slab(col, (-13, -12, -.4), (13, 0, 0), "L3_WornFloor")
    slab(col, (-13, -12, 12), (13, 0, 12.4), "L4_CeilingConcrete")
    slab(col, (-13, -.04, 0), (13, 0, 3.95), "L2_PaintedBand", "#C9D9EA")
    slab(col, (-13, -.06, 3.95), (13, 0, 4.09), "L4_CeilingConcrete", "#5A5A5A")
    for x in (-12, -4, 4, 12):
        slab(col, (x - .6, -1, 0), (x + .6, 0, 12), L1, cold)
        slab(col, (x - .63, -1.03, 0), (x + .63, 0, 3.95), "L2_PaintedBand", "#C0D0E0")
        slab(col, (x - .65, -1.05, 3.95), (x + .65, 0, 4.09), "L4_CeilingConcrete", "#5A5A5A")
        slab(col, (x - .6, -12, 11), (x + .6, 0, 12), L1, cold)
    for q, m in (("Shell", PAINT("#5C6873")), ("Door", PAINT("#5C6873")), ("Bare", BARE("#6E6E6E")), ("Gear", plain("#1C1D1E", .6))):
        put(col, "OpenCabinet_" + q, (0, 0, 0), look=m)
    for s in (-1, 1):
        slab(col, (s * .8 - .09, -.2, 6.6), (s * .8 + .09, -.02, 10.55), "L7_GalvanisedSteel", "#7A7A7A", cyl="Z")
        slab(col, (s * .8 - .16, -.22, 8.3), (s * .8 + .16, -.0, 8.42), "L7_BareSteel", "#484848")
    for dx in (-8, 0):
        for q in ("Tray", "Cables"):
            put(col, "Kit_CableTray_Straight8_" + q, (dx, -1.7, 10.6), look=mat("L7_GalvanisedSteel", "#7A7A7A") if q == "Tray" else plain("#1C1D1E", .7))
    for n, c, rz, kw in (("contact_strip", (-2.5, -.04, .8), 0, {"sx": .22}), ("contact_strip", (8, -.04, .8), 0, {"sx": .85}), ("contact_strip", (-8, -.04, .8), 0, {"sx": .85}),
                         ("sign_freight_elevator", (-8, 0, 6.2), 0, {}), ("arrow", (-5.75, 0, 6.0), 0, {"size": .8}), ("leak_run", (9, 0, 7.2), 0, {}),
                         ("rust_run", (2.6, 0, 8.6), 0, {})):
        detail(col, n, c, rz, **kw)
    for x, sx in ((-8, 1.36), (8, 1.36)):  # 1 stud deep: ends stay hidden between the 1-stud pilasters
        detail(col, "contact_strip", (x, -.5, 0), 0, floor=True, size=.625, sx=sx)
    detail(col, "floor_tracks", (1, -5.5, 0), floor=True)


def light(col, kind, loc, energy, hx, look=None, size=.25, angle=70):
    d = bpy.data.lights.new(kind, kind)
    d.energy, d.color = energy, K.hex_rgb(hx)
    if kind == "SPOT":
        d.spot_size, d.spot_blend, d.shadow_soft_size = math.radians(angle), .7, .1
    elif kind == "AREA":
        d.size = size
    else:
        d.shadow_soft_size = size
    o = bpy.data.objects.new("Light", d)
    o.location = loc
    if look:
        o.rotation_euler = (Vector(look) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    col.objects.link(o)


CAMS = {"tunnel": ((.6, -17.5, 5.0), (-.9, 0, 5.9), 24), "corridor": ((-2.8, -11.2, 4.8), (.5, 0, 5.0), 22),
        "gauge": ((-1.6, -4.2, 5.2), (-2.5, 0, 6.2), 30), "elbow": ((-1.0, -6.2, 7.2), (-2.6, -1.0, 10.1), 38),
        "cabinet": ((-.6, -6.0, 4.6), (1.2, 0, 3.6), 27), "dampwall": ((1.5, -8.5, 4.6), (-4, -4.5, 4.6), 28)}


def lights(col, room, mode, cam):
    t = room == "tunnel"
    if mode == "neutral":
        light(col, "AREA", (2, -13 if t else -11, 9.0), 1500, "#FFFFFF", (0, 0, 4), 6)
        light(col, "AREA", (-2 if t else -9, -9, 9.5), 600, "#FFFFFF", (0, 0, 4), 4)
    elif mode == "cyan":
        light(col, "AREA", (0 if t else -7, -10 if t else -6, 10.4), 1100, "#98B6C6", (0 if t else -7, -8 if t else -5.8, 0), 3)
    elif mode == "amber":
        light(col, "POINT", (0, -4, 10.0) if t else (9, -8, 10), 900, "#E8A64A")
    else:
        light(col, "POINT", (0, -4, 10.0) if t else (-12, -6, 10), 90, "#E8A64A" if t else "#98B6C6")
        light(col, "SPOT", Vector(CAMS[cam][0]) + Vector((.5, 0, -.5)), 2600, "#F2F0E6", CAMS[cam][1], angle=52)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    sc = K.reset()
    for f in ("Kit_Corridors_075B", "Kit_Pipe", "Kit_Cabletray"):
        with bpy.data.libraries.load(os.path.join(KIT, f + ".blend")) as (src, dst):
            dst.objects = [o for o in src.objects if o.startswith(("SteamElbow", "OpenCabinet", "GaugeBoard", "Detail_", "Kit_Pipe_Flange", "Kit_CableTray_Straight8"))]
        SRC.update({o.name: o for o in dst.objects if o})
    K.PALETTE["Bare"] = ("Metal", "#484848", 0, .5, 0)
    rooms = {}
    for n, fn in (("tunnel", tunnel), ("corridor", corridor)):
        rooms[n] = bpy.data.collections.new(n)
        sc.collection.children.link(rooms[n])
        fn(rooms[n])
    sc.render.engine = K.engine_eevee()
    sc.eevee.taa_render_samples = 48
    if hasattr(sc.eevee, "use_raytracing"):
        sc.eevee.use_raytracing = True
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 92
    sc.render.resolution_x, sc.render.resolution_y = 960, 600
    sc.world = bpy.data.worlds.new("W")
    sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND")
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    jobs = [(r, m, r) for r in ("tunnel", "corridor") for m in ("neutral", "cyan", "amber", "flash")]
    jobs += [("tunnel", m, c) for c in ("gauge", "elbow", "dampwall") for m in ("neutral", "amber")] + [("corridor", m, "cabinet") for m in ("neutral", "flash")]
    os.makedirs(SHOTS, exist_ok=True)
    for room, mode, view in jobs:
        if argv[1:] and (view not in argv or mode not in argv):
            continue
        for n, c in rooms.items():
            c.hide_render = n != room
        tmp = bpy.data.collections.new("Lights")
        sc.collection.children.link(tmp)
        lights(tmp, room, mode, view)
        bg.inputs["Strength"].default_value = .55 if mode == "neutral" else .05
        bg.inputs["Color"].default_value = (.5, .52, .56, 1)
        loc, look, lens = CAMS[view]
        cam.location, cam.data.lens = loc, lens
        cam.rotation_euler = (Vector(look) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(SHOTS, f"{view}_{mode}.jpg")
        bpy.ops.render.render(write_still=True)
        for o in list(tmp.objects):
            bpy.data.objects.remove(o)
        bpy.data.collections.remove(tmp)
    if not argv:  # leave a lit, openable inspection scene: neutral light, both vignettes side by side
        tmp = bpy.data.collections.new("Lights")
        sc.collection.children.link(tmp)
        lights(tmp, "tunnel", "neutral", "tunnel")
        for c in rooms.values():
            c.hide_render = False
        for o in rooms["corridor"].objects:
            o.matrix_world = Matrix.Translation((30, 0, 0)) @ o.matrix_world
        bpy.ops.file.make_paths_relative() if bpy.data.is_saved else None
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(MB.MAT_DIR, "Preview_Corridors_075B.blend"))
    print("BOARD done", len(SRC))


if __name__ == "__main__":
    main()
