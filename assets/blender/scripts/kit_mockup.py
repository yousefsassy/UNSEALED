"""PowerRoom mockup, refined kit (M7-P3 #068B): graybox from the measured place, refined kit assembled on it.
#068B changes: the #068 calibration is reused unchanged (light scale 1.00, ambient 0.19; no refit, for direct
comparison), only the kit state is rendered, plus powered and flashlight conditions; camera-clearance check added.
The #068 version is archived in assets/blender/archive/kit_v1_068/.

Inputs: assets/blender/kit/powerroom_measured.json (read-only Studio dump), Kit_<Family>.blend export collections.
Outputs: assets/blender/kit/PowerRoom_Mockup_R2.blend, assets/blender/kit/mockup_report_R2.json,
         <out>/frames/<view>_<cond>.npy (graded 8-bit frames; kit_mockup_post.py labels them and builds the sheets).
  blender -b --factory-startup --python assets/blender/scripts/kit_mockup.py -- <out_dir>

Coordinates: Blender (x, y, z) = Roblox (-X, Z, Y); Roblox yaw = Blender rot_z. Lights are converted from the
Roblox values (energy 2*Brightness*Range^2 W, spot size = Angle, cutoff = Range, shadows as in Roblox), then ONE
light scale and ONE ambient scale are fitted so the graybox frames match the mean luma of the Option D gameplay
captures. Not fitted, not modelled: Roblox's tone mapper (sRGB clip here), Atmosphere (Density 0.35 made no
visible difference in the room, #066B) and Bloom. A mockup, never a Roblox capture.
"""

import json
import math
import os
import sys

import bpy
import numpy as np
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
KIT = os.path.join(ROOT, "assets", "blender", "kit")
argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_refine", "mockup"))
FRAMES = os.path.join(OUT, "frames")
os.makedirs(FRAMES, exist_ok=True)
MEAS = json.load(open(os.path.join(KIT, "powerroom_measured.json"), encoding="utf-8"))

RES = (1475, 764)  # the D capture viewport
VFOV = 70.0
EYE = -95.4
VIEWS = {  # Roblox camera position -> target (the D capture set, unpowered, no flashlight)
    "V1b": ((-35, -95.4, -84), (-62, -95.5, -89)),
    "V2": ((-55, -95.4, -91), (-68.9, -95.5, -91)),
    "V3": ((-63.5, -95.4, -87), (-66.6, -96, -77.5)),
    "V4": ((-43, -94.5, -96), (-60, -96, -80)),
}
TARGET_LUMA = {"V1b": 6.2, "V2": 19.1, "V3": 26.6, "V4": 11.9}  # D_*_unpowered_noflash, manifest.json
# Calibration regions (x0, x1, y0, y1 as frame fractions, y from the top) on lit Metal / Concrete / Slate surfaces.
# The CorrodedMetal transformer regions are reported but not fitted (the kit replaces them with painted Metal).
D_CAPS = {"V1b": "D_V1b_unpowered_noflash.jpg", "V2": "D_V2_junction_unpowered_noflash.jpg",
          "V3": "D_V3_breaker_unpowered_noflash.jpg", "V4": "D_V4_machinery_unpowered_noflash.jpg"}
REGIONS = {
    "V1b": {"panel": (0.46, 0.56, 0.45, 0.6), "floor": (0.2, 0.8, 0.75, 0.95), "T1*": (0.32, 0.40, 0.38, 0.62)},
    "V2": {"panel": (0.40, 0.60, 0.45, 0.70), "wall_above": (0.25, 0.75, 0.05, 0.2), "floor_pool": (0.3, 0.7, 0.78, 0.95),
           "T1*": (0.0, 0.07, 0.3, 0.8)},
    "V3": {"cabinet": (0.40, 0.52, 0.25, 0.75), "right_wall": (0.7, 0.95, 0.2, 0.6), "floor": (0.5, 0.9, 0.85, 0.98),
           "T1*": (0.02, 0.30, 0.2, 0.9)},
    "V4": {"panel": (0.67, 0.86, 0.40, 0.60), "floor": (0.3, 0.9, 0.75, 0.95), "T1*": (0.44, 0.50, 0.40, 0.60)},
}
GRADE = MEAS["lighting"]["Grade"]
NEON_STRENGTH = 1.5

M3 = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # Roblox -> Blender (proper rotation)


def rb(p):
    return Vector((-p[0], p[2], p[1]))


def rdir(v):
    return Vector((-v[0], v[2], v[1])).normalized()


def br(v):  # Blender -> Roblox
    return (-v.x, v.z, v.y)


scene = K.reset()
scene.name = "PowerRoom_Mockup (BLENDER MOCKUP - not Roblox gameplay)"
scene.render.engine = K.engine_eevee()
scene.render.resolution_x, scene.render.resolution_y = RES
scene.render.resolution_percentage = 100
scene.eevee.taa_render_samples = 32
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.file_format = "OPEN_EXR"
scene.render.image_settings.color_depth = "32"


def col(name, parent=None):
    c = bpy.data.collections.new(name)
    (parent or scene.collection).children.link(c)
    return c


C_GB = col("Graybox_Kept")
C_REPL = col("Graybox_ReplacedByKit")
C_KIT = col("Kit")
C_PART = col("Kit_NativeParts")  # Cylinder pipe / conduits and the provisional band: Roblox Parts, not meshes
C_LIGHT = col("Lights_FromRoblox")
C_CAM = col("Cameras")

# ---------------------------------------------------------------- graybox

SURF = {"Concrete": (0, 0.92), "Slate": (0, 0.85), "Metal": (0.3, 0.5), "CorrodedMetal": (0.2, 0.75),
        "SmoothPlastic": (0, 0.35), "Plastic": (0, 0.6), "Neon": (0, 0.5)}
NEON = []
# Roblox's CorrodedMetal texture is mostly untinted rust: the graybox transformers read 4-9x brighter in the D captures
# than their #48443A colour gives. Approximated by a mottled dark-brown / rust mix (mean linear luminance about 0.25,
# matched to the D transformer regions); graybox only, the kit replaces both transformers with painted Metal.
CORRODED = ([0.035, 0.028, 0.024], [0.75, 0.42, 0.22])


def gmat(rmat, hx):
    name = f"GB_{rmat}_{hx}"
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = K.hex_rgb(hx) + [1]
    b.inputs["Base Color"].default_value = c
    if rmat == "CorrodedMetal":
        nt = m.node_tree
        tex, coord, mr, mix = (nt.nodes.new(t) for t in ("ShaderNodeTexNoise", "ShaderNodeTexCoord", "ShaderNodeMapRange", "ShaderNodeMix"))
        tex.inputs["Scale"].default_value, tex.inputs["Detail"].default_value = 3.0, 8.0
        nt.links.new(coord.outputs["Object"], tex.inputs["Vector"])
        mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = 0.35, 0.65
        nt.links.new(tex.outputs["Fac"], mr.inputs["Value"])
        mix.data_type = "RGBA"
        mix.inputs["A"].default_value, mix.inputs["B"].default_value = CORRODED[0] + [1], CORRODED[1] + [1]
        nt.links.new(mr.outputs["Result"], mix.inputs["Factor"])
        nt.links.new(mix.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value = SURF.get(rmat, (0, 0.6))
    if rmat == "Neon":
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = NEON_STRENGTH
        NEON.append(m)
    return m


def unit_mesh(shape):
    import bmesh

    key = f"GB_unit_{shape}"
    if key in bpy.data.meshes:
        return bpy.data.meshes[key]
    bm = bmesh.new()
    if shape == "Cylinder":  # Roblox cylinder: axis along local X
        bmesh.ops.create_cone(bm, cap_ends=True, segments=24, radius1=0.5, radius2=0.5, depth=1.0)
        bmesh.ops.rotate(bm, matrix=Matrix.Rotation(math.radians(90), 3, "Y"), verts=bm.verts)
    else:
        bmesh.ops.create_cube(bm, size=1.0)
    me = bpy.data.meshes.new(key)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(None)  # one slot; each object links its own material
    return me


REPLACED = {"Props.Switchgear", "Props.Transformer", "Props.TransformerFins", "Props.Insulator", "Props.CableTray",
            "Props.JunctionBoxWall.Conduit", "Props.JunctionBoxWall.Panel", "Props.JunctionBoxWall.PanelHood"} | {f"Lights.{l}.{p}" for l in (
                "TaskLamp", "PassageLamp", "CeilingTubeDim", "SwitchgearWorkLamp", "TunnelDoorLamp") for p in ("Housing", "Lens")}
COLLIDERS = []  # Roblox AABBs (all colliders are axis-aligned)
GB_OBJS = {}
for n, c, s, o, rmat, hx, shape, cc in MEAS["parts"]:
    local = n.split("PowerRoom.")[-1]
    repl = local in REPLACED or (local == "Props.WallPipe" and s[1] == 1)  # the Ø1 wall pipe; Ø0.6 stays
    R = Matrix.Rotation(math.radians(o[1]), 3, "Y") @ Matrix.Rotation(math.radians(o[0]), 3, "X") @ Matrix.Rotation(math.radians(o[2]), 3, "Z")
    ob = bpy.data.objects.new(n, unit_mesh(shape))
    ob.matrix_world = M3.to_4x4() @ Matrix.Translation(Vector(c)) @ R.to_4x4() @ Matrix.Diagonal((*s, 1))
    ob.material_slots[0].link = "OBJECT"
    ob.material_slots[0].material = gmat(rmat, hx)
    ob["roblox_material"], ob["roblox_color"], ob["can_collide"] = rmat, "#" + hx.upper(), cc
    if ".Lights." in n:
        ob.visible_shadow = False  # light housings and lenses do not occlude their own light (as in Roblox)
    (C_REPL if repl else C_GB).objects.link(ob)
    GB_OBJS.setdefault(local, []).append(ob)
    if cc:
        COLLIDERS.append((n, [c[i] - s[i] / 2 for i in range(3)], [c[i] + s[i] / 2 for i in range(3)]))

# ---------------------------------------------------------------- kit instances

FAMILY_ASSETS = {
    "Switchgear": ["Kit_Switchgear", "Kit_BreakerSurround"],
    "Transformer": ["Kit_Transformer"],
    "Pipe": ["Kit_Pipe_Straight", "Kit_Pipe_Elbow90", "Kit_Pipe_FlangeJoint", "Kit_Pipe_Bracket"],
    "Cabletray": ["Kit_CableTray_Straight", "Kit_CableTray_Straight8", "Kit_CableTray_Bend90", "Kit_CableTray_Hanger", "Kit_CableTray_WallBracket",
                  "Kit_Conduit_Straight", "Kit_Conduit_Elbow90", "Kit_Conduit_Box"],
    "Lamp": ["Kit_Lamp_Cage", "Kit_Lamp_Fluorescent"],
    "Pilaster": ["Kit_Pilaster_16"],
    "Junctionbox": ["Kit_JunctionBox"],
}
TEMPL = {}
for fam, assets in FAMILY_ASSETS.items():
    with bpy.data.libraries.load(os.path.join(KIT, f"Kit_{fam}.blend"), link=False) as (src, dst):
        dst.collections = [c for c in src.collections if c in assets]
    for c in dst.collections:
        TEMPL[c.name] = sorted(c.objects, key=lambda o: o.name)
STATS = {a["asset"]: a for f in os.listdir(KIT) if f.startswith("stats_") for a in json.load(open(os.path.join(KIT, f)))}
SMALL = {"Kit_Pipe_FlangeJoint", "Kit_Pipe_Bracket", "Kit_CableTray_Hanger", "Kit_CableTray_WallBracket", "Kit_Conduit_Straight",
         "Kit_Conduit_Elbow90", "Kit_Conduit_Box", "Kit_Lamp_Cage", "Kit_Lamp_Fluorescent", "Kit_BreakerSurround"}
INST = []


def yaw(deg):
    return Matrix.Rotation(math.radians(deg), 3, "Z")


def aim(d):
    """Rotation whose local -Y is the Blender direction d, local +Z as close to world up as possible."""
    y = -d.normalized()
    up = Vector((0, 0, 1)) if abs(y.z) < 0.98 else Vector((1, 0, 0))
    z = (up - y * up.dot(y)).normalized()
    return Matrix((y.cross(z), y, z)).transposed()


def place(asset, name, loc, rot=None, scale_x=1.0, lens=None, tint=None):
    mw = Matrix.Translation(loc) @ (rot or Matrix.Identity(3)).to_4x4() @ Matrix.Diagonal((scale_x, 1, 1, 1))
    objs = []
    for t in TEMPL[asset]:
        o = bpy.data.objects.new(f"{name}__{t.name[len(asset) + 1:]}", t.data)
        o.matrix_world = mw
        o["kit_asset"], o["kit_instance"], o["length_scale"] = asset, name, scale_x
        o["roblox_material"], o["roblox_color"] = t.get("roblox_material", ""), t.get("roblox_color", "")
        if tint and t.name.endswith("_Body"):  # per-instance Color (MeshPart.Color in Studio, same mesh)
            m = t.active_material.copy()
            m.name = f"{t.active_material.name}_{tint}"
            for n in m.node_tree.nodes:
                if n.type == "MIX" and n.data_type == "RGBA":
                    c = K.hex_rgb(tint)
                    n.inputs["A"].default_value, n.inputs["B"].default_value = c + [1], [v * 0.55 for v in c] + [1]
            o.material_slots[0].link = "OBJECT"
            o.material_slots[0].material = m
            o["roblox_color"] = tint
        if lens and t.name.endswith("_Lens"):
            o.material_slots[0].link = "OBJECT"
            o.material_slots[0].material = gmat("Neon", lens)
            o["roblox_material"], o["roblox_color"] = "Neon", "#" + lens.upper()
        if asset in SMALL:
            o.visible_shadow = False  # CastShadow off on small dressing (proposal §5)
        C_KIT.objects.link(o)
        objs.append(o)
    INST.append({"name": name, "asset": asset, "objs": objs, "scale_x": scale_x})


PART_OBJS = []  # native Roblox Parts in the kit state (Cylinder pipes and conduits, painted band): not MeshParts


def part(name, kind, mn, mx, key=None, mat=None):
    """Axis-aligned native Part (Roblox coordinates). kind Block or Cylinder (Cylinder axis = the longest side)."""
    c = [(p + q) / 2 for p, q in zip(mn, mx)]
    s_ = [q - p for p, q in zip(mn, mx)]
    R = Matrix.Identity(3)
    if kind == "Cylinder":
        ax = max(range(3), key=lambda i: s_[i])
        R = {0: Matrix.Identity(3), 1: Matrix.Rotation(math.radians(90), 3, "Z"), 2: Matrix.Rotation(math.radians(-90), 3, "Y")}[ax]
        s_ = [s_[ax]] + [s_[i] for i in range(3) if i != ax]
    ob = bpy.data.objects.new(name, unit_mesh(kind))
    ob.matrix_world = M3.to_4x4() @ Matrix.Translation(Vector(c)) @ R.to_4x4() @ Matrix.Diagonal((*s_, 1))
    ob.material_slots[0].link = "OBJECT"
    ob.material_slots[0].material = mat or K.material(key)
    ob["roblox_part"], ob["roblox_material"], ob["roblox_color"] = kind, K.PALETTE[key][0] if key else "Concrete", K.PALETTE[key][1] if key else ""
    ob["roblox_size"] = [round(v, 3) for v in s_]
    C_PART.objects.link(ob)
    PART_OBJS.append(ob)
    return ob


# hero props on the graybox pivots; restrained per-cabinet paint variation (MeshPart.Color, no new mesh)
for i, (x, tint) in enumerate(zip((-66, -62.6, -52, -48.6), ("#4C5848", "#505B49", "#4A5547", "#4E5848")), 1):
    place("Kit_Switchgear", f"Switchgear_{i}", rb((x, -100, -76.7)), tint=tint)
place("Kit_BreakerSurround", "BreakerSurround", rb((-66.6, -96, -77.44)))
place("Kit_Transformer", "Transformer_1", rb((-60, -100, -80)))
place("Kit_Transformer", "Transformer_2", rb((-48, -100, -100)), yaw(-90))
# junction box housing on the Panel's wall face (Panel and PanelHood stay as colliders; lamps and ammeter kept)
place("Kit_JunctionBox", "JunctionBox", rb((-70, -95.5, -91)), yaw(-90))
# shallow pilasters (W, N, E walls; none on S, which the switchgear row occupies)
for z in (-97.5, -84.5):
    place("Kit_Pilaster_16", f"Pilaster_W{z}", rb((-70, -100, z)), yaw(-90))
for x in (-63, -51):
    place("Kit_Pilaster_16", f"Pilaster_N{x}", rb((x, -100, -106)), yaw(180))
for z in (-91, -100):
    place("Kit_Pilaster_16", f"Pilaster_E{z}", rb((-40, -100, z)), yaw(90))
# main cable tray, rail top -85.25 at z -91: from under the east pilaster's corbel (x -40.3) to x -68, 8-stud segments
MAIN = [(-40.3, "Kit_CableTray_Straight8", 1.0), (-48.3, "Kit_CableTray_Straight8", 1.0), (-56.3, "Kit_CableTray_Straight8", 1.0),
        (-64.3, "Kit_CableTray_Straight", 3.7 / 4)]
for i, (x, a, sc) in enumerate(MAIN):
    place(a, f"TrayMain_{i}", rb((x, -85.25, -91)), scale_x=sc)
for x in (-42, -50, -58, -66):
    place("Kit_CableTray_Hanger", f"TrayHanger_{x}", rb((x, -84, -91)))
# south branch on wall brackets over the switchgear, a bend at the east end, north to the main tray's side
for i, (x, a) in enumerate(((-67.3, "Kit_CableTray_Straight8"), (-59.3, "Kit_CableTray_Straight8"), (-51.3, "Kit_CableTray_Straight"))):
    place(a, f"TraySouth_{i}", rb((x, -85.25, -76.75)), yaw(180))
place("Kit_CableTray_Bend90", "TraySouth_Bend", rb((-47.3, -85.25, -76.75)), yaw(180))
north_s = (90.4 - 77.95) / 12  # 8 + 4 stretched 3.75 % to meet the main tray's side
place("Kit_CableTray_Straight8", "TrayNorth_0", rb((-46.1, -85.25, -77.95)), yaw(-90), north_s)
place("Kit_CableTray_Straight", "TrayNorth_1", rb((-46.1, -85.25, -77.95 - 8 * north_s)), yaw(-90), north_s)
place("Kit_CableTray_Hanger", "TrayHanger_North", rb((-46.1, -84, -84)), yaw(90))
for x in (-65.5, -58, -50.5):
    place("Kit_CableTray_WallBracket", f"TrayBracket_{x}", rb((x, -85.61, -76)))
# plain conduit runs as native Cylinder Parts (Metal, galvanised colour): cabinet gland hubs up into the south tray,
# junction box canopy hubs to the ceiling, tunnel-door lamp feed
for i, x in enumerate((-66, -62.6, -52, -48.6), 1):
    part(f"Conduit_Cab{i}", "Cylinder", (x - 0.55 - 0.15, -92.57, -76.65), (x - 0.55 + 0.15, -85.55, -76.35), "Galv")
for z in (-93, -91.7, -90.4, -89.1):
    part(f"Conduit_Junction{z}", "Cylinder", (-69.75, -91.5, z - 0.15), (-69.45, -84, z + 0.15), "Galv")
# Ø1 wall pipe: the graybox WallPipe Part kept (30 long, wall to wall), recoloured to galvanised Metal and moved
# 0.15 off the wall and 0.2 down (axis y -87.6, z -105.05) so the flanges clear the wall and the kept Ø0.6 pipe;
# brackets 0.95 stand-off, three flange joints, a wall flange
PY, PZ = -87.6, -105.05
part("PipeRun_WallPipe", "Cylinder", (-70, PY - 0.5, PZ - 0.5), (-40, PY + 0.5, PZ + 0.5), "Galv")
for x in (-67.6, -59.6, -47.6):
    place("Kit_Pipe_FlangeJoint", f"Flange_{x}", rb((x, PY, PZ)))
place("Kit_Pipe_FlangeJoint", "Flange_WallW", rb((-69.86, PY, PZ)))
for x in (-66, -56, -45.5):
    place("Kit_Pipe_Bracket", f"PipeBracket_{x}", rb((x, PY, -106)), yaw(180))
# lamps: cage lamps on the existing light directions (lights keep their measured positions), two fluorescents
L = {l["n"].split(".")[-3]: l for l in MEAS["lights"]}
for lamp, d_r in (("TaskLamp", [-u for u in L["TaskLamp"]["up"]]), ("SwitchgearWorkLamp", L["SwitchgearWorkLamp"]["look"]),
                  ("TunnelDoorLamp", L["TunnelDoorLamp"]["look"]), ("PassageLamp", [0, 0, 1])):
    d = rdir(d_r)
    lens_hex = next(p[5] for p in MEAS["parts"] if p[0].endswith(f"{lamp}.Lens"))
    piv = rb(L[lamp]["pp"]) - d * 0.33
    if lamp == "TaskLamp":
        piv.z -= 0.3  # clear the main tray's underside (light stays at its measured position)
    place("Kit_Lamp_Cage", f"CageLamp_{lamp}", piv, aim(d), lens=lens_hex)
    if lamp == "TunnelDoorLamp":  # feed conduit from the wall to the lamp back
        px, py, pz = br(piv)
        part("Conduit_TunnelLamp", "Cylinder", (px - 0.15, py + 0.35, -106), (px + 0.15, py + 0.65, pz), "Galv")
for z in (-93, -89):
    place("Kit_Lamp_Fluorescent", f"Fluorescent_{z}", rb((-55, -84, z)), yaw(90), lens="5c7682")
# Part-level painted band, 4 high (provisional; #068B proposed colour, R7)
band = gmat("Concrete", K.PALETTE["Band"][1].lstrip("#").lower())
for nm, mn, mx in (("W", (-70, -100, -106), (-69.95, -96, -76)), ("S", (-70, -100, -76.05), (-40, -96, -76)),
                   ("N1", (-70, -100, -106), (-61, -96, -105.95)), ("N2", (-53, -100, -106), (-40, -96, -105.95)),
                   ("E1", (-40.05, -100, -106), (-40, -96, -89)), ("E2", (-40.05, -100, -79), (-40, -96, -76))):
    part(f"Band_{nm}", "Block", mn, mx, mat=band)["roblox_color"] = K.PALETTE["Band"][1]

# ---------------------------------------------------------------- lights and cameras

LIGHTS = []
for l in MEAS["lights"]:
    n, b, R = l["n"], l["b"], l["rg"]
    kind = {"PointLight": "POINT", "SpotLight": "SPOT", "SurfaceLight": "AREA"}[l["cls"]]
    ld = bpy.data.lights.new(n, kind)
    ld.energy = 2 * b * R * R
    ld.color = K.hex_rgb(l["k"])
    ld.use_shadow = l["sh"]
    try:
        ld.use_custom_distance, ld.cutoff_distance = True, R
    except AttributeError:
        pass
    pos = rb(l["pp"])
    if kind == "AREA":  # SurfaceLight on the tube lens underside
        ld.shape, ld.size, ld.size_y = "RECTANGLE", l["ps"][0], l["ps"][2]
        pos.z -= l["ps"][1] / 2
        d = Vector((0, 0, -1))
    else:
        ld.shadow_soft_size = 0.15
        d = rdir(l["look"] if l.get("f") == "Front" else [-u for u in l.get("up", [0, 1, 0])])
        if kind == "SPOT":
            ld.spot_size, ld.spot_blend = math.radians(min(l["a"], 180)), 0.3
    ob = bpy.data.objects.new(n, ld)
    ob.location = pos
    ob.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    ob["roblox"] = json.dumps({k: l[k] for k in ("cls", "b", "rg", "k", "sh") if k in l} | {"angle": l.get("a")})
    ob["base_energy"] = ld.energy
    ob["power_only"] = not l["en"]  # ReadyGlow: off while unpowered
    C_LIGHT.objects.link(ob)
    LIGHTS.append(ob)

# flashlight (Config/Flashlight: SpotLight 1.8 / 45 / 50 deg, FFEED6, shadows, camera offset (0.3, -0.3, -1)),
# converted like the room lights; placed per view
fd = bpy.data.lights.new("Flashlight_Own", "SPOT")
fd.energy, fd.color, fd.use_shadow, fd.shadow_soft_size = 2 * 1.8 * 45 * 45, K.hex_rgb("FFEED6"), True, 0.05
fd.spot_size, fd.spot_blend = math.radians(50), 0.3
try:
    fd.use_custom_distance, fd.cutoff_distance = True, 45
except AttributeError:
    pass
FLASH = bpy.data.objects.new("Flashlight_Own (camera offset 0.3, -0.3, -1)", fd)
FLASH["base_energy"] = fd.energy
C_LIGHT.objects.link(FLASH)

world = bpy.data.worlds.new("Roblox_Ambient")
world.use_nodes = True
WBG = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
WBG.inputs["Color"].default_value = K.hex_rgb(MEAS["lighting"]["Ambient"]) + [1]
scene.world = world

CAMS = {}
for v, (p, t) in VIEWS.items():
    cd = bpy.data.cameras.new(v)
    cd.sensor_fit, cd.angle_y, cd.clip_start, cd.clip_end = "VERTICAL", math.radians(VFOV), 0.05, 300
    ob = bpy.data.objects.new(f"Cam_{v}", cd)
    ob.location = rb(p)
    ob.rotation_euler = (rb(t) - rb(p)).to_track_quat("-Z", "Y").to_euler()
    C_CAM.objects.link(ob)
    CAMS[v] = ob

bpy.context.view_layer.update()


# ---------------------------------------------------------------- conditions and renders (fixed #068 calibration)

FIT = json.load(open(os.path.join(ROOT, "assets", "blender", "archive", "kit_v1_068", "blend", "mockup_report.json"), encoding="utf-8"))["fit"]
C_REPL.hide_render = True
C_KIT.hide_render = C_PART.hide_render = False
GREEN = gmat("Neon", "5be36b")
POWER_PARTS = [o for o in C_GB.objects if any(k in o.name for k in ("SwitchgearLamp", "CircuitLamp", "TerminalLamp", "ReadyLamp"))]
UNPOWERED_MAT = {o.name: o.material_slots[0].material for o in POWER_PARTS}
TUBE = next(lo for lo in LIGHTS if "CeilingTubeDim" in lo.name)


def set_condition(cond, view=None):
    """unpowered | powered (tube 1.4, ReadyGlow on, indicators green: TaskService.powerOn) | flash (unpowered + own light)."""
    powered = cond == "powered"
    for lo in LIGHTS:
        lo.hide_render = lo["power_only"] and not powered
        lo.data.energy = lo["base_energy"] * FIT["light_scale"]
        if lo["power_only"]:
            lo.data.color = K.hex_rgb("5BE36B")
    if powered:
        TUBE.data.energy *= 1.4 / 0.65
    for o in POWER_PARTS:
        o.material_slots[0].material = GREEN if powered else UNPOWERED_MAT[o.name]
    WBG.inputs["Strength"].default_value = FIT["ambient_strength"]
    FLASH.hide_render = cond != "flash"
    FLASH.data.energy = FLASH["base_energy"] * FIT["light_scale"]
    if view:
        cam = CAMS[view].matrix_world
        FLASH.matrix_world = cam @ Matrix.Translation((0.3, -0.3, -1.0))
    for m in NEON + [GREEN]:
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Emission Strength"].default_value = NEON_STRENGTH


def render(view, path):
    scene.camera = CAMS[view]
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path)
    a = np.empty(len(img.pixels), np.float32)
    img.pixels.foreach_get(a)
    w, h = img.size
    bpy.data.images.remove(img)
    os.remove(path)
    return a.reshape(h, w, 4)[::-1, :, :3].copy()


TINT = np.array([int(GRADE["TintColor"][i : i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)
LUMA = np.array([0.299, 0.587, 0.114], np.float32)


def finish(lin):
    s = np.where(lin <= 0.0031308, lin * 12.92, 1.055 * np.power(np.maximum(lin, 0.0031308), 1 / 2.4) - 0.055)
    s = np.clip(s, 0, 1)
    s = (s - 0.5) * (1 + GRADE["Contrast"]) + 0.5 + GRADE["Brightness"]
    y = (s @ LUMA)[..., None]
    s = y + (s - y) * (1 + GRADE["Saturation"])
    return np.clip(s * TINT, 0, 1)


def luma_stats(img8):
    y = img8.astype(np.float32) @ LUMA
    return {"mean_luma": round(float(y.mean()), 1), "near_black_le10": round(float((y <= 10).mean() * 100), 1),
            "near_black_le20": round(float((y <= 20).mean() * 100), 1)}


tmp = os.path.join(FRAMES, "_pass.exr")
SHOTS = [(v, "unpowered") for v in VIEWS] + [("V1b", "powered"), ("V3", "powered"), ("V1b", "flash"), ("V2", "flash"), ("V3", "flash")]
REPORT = {"fit": FIT | {"source": "#068 report, reused unchanged"}, "views": {},
          "note": "BLENDER MOCKUP - not Roblox gameplay. Refined kit only; the #068 kit frames are reused for comparison."}
for v, cond in SHOTS:
    set_condition(cond, v)
    img8 = np.round(finish(render(v, tmp)) * 255).astype(np.uint8)
    np.save(os.path.join(FRAMES, f"{v}_{cond}.npy"), img8)
    REPORT["views"].setdefault(v, {"D_capture_mean_luma": TARGET_LUMA[v]})[cond] = luma_stats(img8)
set_condition("unpowered")

# ---------------------------------------------------------------- verification (Roblox coordinates in the report)

dg = bpy.context.evaluated_depsgraph_get()


def tri_soup(objs):
    verts, polys, owner = [], [], []
    for o in objs:
        me = o.evaluated_get(dg).to_mesh()
        mw = o.matrix_world
        off = len(verts)
        verts += [mw @ v.co for v in me.vertices]
        for p in me.polygons:
            polys.append([off + i for i in p.vertices])
            owner.append(o)
        o.evaluated_get(dg).to_mesh_clear()
    return verts, polys, owner


def tree(objs):
    v, p, own = tri_soup(objs)
    return BVHTree.FromPolygons(v, p), own


kit_objs = [o for i in INST for o in i["objs"]]
part_objs = list(C_PART.objects)
gb_all, _ = tree(list(C_GB.objects) + list(C_REPL.objects))
gb_kit_state, _ = tree(list(C_GB.objects) + kit_objs + part_objs)
kit_only, kit_owner = tree(kit_objs + part_objs)


def in_collider(p, margin=0.0):
    return any(all(mn[i] - margin < p[i] < mx[i] + margin for i in range(3)) for _, mn, mx in COLLIDERS)


def box_hits_collider(mn, mx):
    return any(all(mn[i] < cmx[i] and mx[i] > cmn[i] for i in range(3)) for _, cmn, cmx in COLLIDERS)


# walkable cells: a 2 x 5.2 x 2 character box clear of every collider (room, east passage stub, north doorway)
walk = []
for x in np.arange(-69.0, -29.99, 0.5):
    for z in np.arange(-107.0, -76.99, 0.5):
        if box_hits_collider((x - 1, -99.9, z - 1), (x + 1, -94.7, z + 1)):
            continue
        inside_room = -70 <= x <= -40 and -106 <= z <= -76
        in_passage = x > -40 and -89 <= z <= -79
        in_north_door = -61 <= x <= -53 and z < -106
        if inside_room or in_passage or in_north_door:
            walk.append((float(x), float(z)))

# 1) kit geometry inside the space a standing character occupies (visual-only meshes the player would walk into)
intr = {}
for x, z in walk:
    for y in (-99.5, -98.0, -96.5, -95.2):
        hit = kit_only.find_nearest(rb((x, y, z)), 1.0)
        if hit[0] is not None:
            nm = kit_owner[hit[2]].get("kit_instance", kit_owner[hit[2]].name)
            e = intr.setdefault(nm, {"cells": set(), "max_depth": 0.0})
            e["cells"].add((x, z))
            e["max_depth"] = max(e["max_depth"], round(1.0 - hit[3], 2))
REPORT["walk_cells"] = len(walk)
REPORT["kit_in_character_space"] = {k: {"cells": len(v["cells"]), "max_depth": v["max_depth"]} for k, v in sorted(intr.items())}

REPORT["kit_in_character_space_note"] = ("#068B: cosmetic only. Cells where another player's body (2 x 5.2 x 2 box) would "
                                         "overlap visual-only kit; the camera check below decides what players can see through.")


# 2) camera clearance. No camera can be closer to a collider than 0.4 (spectator boom sphere radius; the living
# first-person camera stays >= 0.5 from walls, the HumanoidRootPart's half depth). The near plane (0.1, 70 deg VFOV,
# up to 21:9) reaches at most NEAR_REACH from the camera, so visual-only kit within 0.4 - NEAR_REACH of the colliders
# can never be cut by a camera. Kit surface farther out, in the camera band (y -99.6 .. -89.8), is listed.
NEAR_REACH = math.sqrt(0.1**2 + (0.1 * math.tan(math.radians(35)))**2 * (1 + (21 / 9) ** 2))
SAFE = 0.4 - NEAR_REACH


CMN = np.array([c[1] for c in COLLIDERS], np.float64)
CMX = np.array([c[2] for c in COLLIDERS], np.float64)


def surface_samples(o, step=0.2):
    """Points on every triangle at <= step spacing (Roblox coordinates), so long faces are covered too."""
    me = o.evaluated_get(dg).to_mesh()
    me.calc_loop_triangles()
    mw = o.matrix_world
    V = [mw @ v.co for v in me.vertices]
    out = []
    for t in me.loop_triangles:
        a, b, c = (V[i] for i in t.vertices)
        n = max(1, math.ceil(max((a - b).length, (b - c).length, (c - a).length) / step))
        for i in range(n + 1):
            for j in range(n + 1 - i):
                q = a + (b - a) * (i / n) + (c - a) * (j / n)
                out.append((-q.x, q.z, q.y))
    o.evaluated_get(dg).to_mesh_clear()
    return np.array(out, np.float64)


cam = {}
for o in kit_objs + [o for o in PART_OBJS if not o.name.startswith("Band_")]:
    P = surface_samples(o)
    P = P[(P[:, 1] >= -99.6) & (P[:, 1] <= -89.8) & (P[:, 0] >= -70) & (P[:, 0] <= -40) & (P[:, 2] >= -106) & (P[:, 2] <= -76)]
    if not len(P):
        continue
    worst = max(float(np.sqrt((np.maximum(np.maximum(CMN[None] - Q[:, None], 0), Q[:, None] - CMX[None]) ** 2).sum(-1)).min(1).max())
                for Q in np.array_split(P, max(1, len(P) // 20000)))
    nm = o.get("kit_instance", o.name)
    if worst > SAFE:
        cam[nm] = max(cam.get(nm, 0.0), round(worst, 2))
REPORT["camera_clearance"] = {"near_plane_reach": round(NEAR_REACH, 3), "safe_depth_from_colliders": round(SAFE, 3),
                              "kit_reachable_by_a_camera (max distance from colliders)": dict(sorted(cam.items()))}

# 3) doorways: any kit geometry within 0.2 of the opening volume (extended 1 stud each side)
doors = {"East": ((-41, -100, -89), (-37, -90, -79)), "North": ((-61, -100, -107.5), (-53, -90, -104.5))}
REPORT["doors"] = {}
for dn, (mn, mx) in doors.items():
    hits = set()
    for x in np.arange(mn[0], mx[0] + 0.01, 0.25):
        for y in np.arange(mn[1], mx[1] + 0.01, 0.25):
            for z in np.arange(mn[2], mx[2] + 0.01, 0.25):
                h = kit_only.find_nearest(rb((x, y, z)), 0.2)
                if h[0] is not None:
                    hits.add(kit_owner[h[2]].get("kit_instance", kit_owner[h[2]].name))
    REPORT["doors"][dn] = sorted(hits) or "clear"

# 4) prompt approaches: cells within 8 studs (root part at y -97) and eye -> prompt sight lines, graybox vs kit
REPORT["prompts"] = {}
for pr in MEAS["prompts"]:
    P = pr["at"]
    near = [(x, z) for x, z in walk if math.dist((x, -97, z), P) <= pr["max_distance"]]
    res = {}
    for label, t in (("graybox", gb_all), ("kit", gb_kit_state)):
        clear = 0
        for x, z in near:
            o = rb((x, EYE, z))
            d = rb(P) - o
            h = t.ray_cast(o, d.normalized(), d.length - 0.15)
            clear += h[0] is None
        res[label] = clear
    lost = [(x, z) for x, z in near if (lambda o, d: gb_all.ray_cast(o, d.normalized(), d.length - 0.15)[0] is None
                                          and gb_kit_state.ray_cast(o, d.normalized(), d.length - 0.15)[0] is not None)(
        rb((x, EYE, z)), rb(P) - rb((x, EYE, z)))]
    REPORT["prompts"][pr["n"]] = {"cells_in_reach": len(near), "clear_sight_graybox": res["graybox"], "clear_sight_kit": res["kit"],
                                  "cells_lost_to_kit": len(lost), "lost_examples": lost[:6],
                                  "note": "Roblox prompt LOS only queries colliders; kit meshes are CanQuery off, so this is visual occlusion only"}

# 5) objectives seen from the four views: sample points on the faces players look for, graybox vs kit
OBJ_PTS = {
    "JunctionPanel": [(-68.94, y, z) for y in np.linspace(-98.6, -92.4, 5) for z in np.linspace(-94.6, -87.4, 5)],
    "BreakerPlate": [(x, y, -77.61) for x in np.linspace(-67.1, -66.1, 3) for y in np.linspace(-96.8, -95.2, 3)],
    "ReadyLamp": [(-66.6, -94.85, -77.71)],
    "SwitchgearLamps": [(x, -93.8, -77.46) for x in (-65, -61.6, -51, -47.6)],
    "JunctionLamps": [(-68.9, -92.8, z) for z in (-93.5, -92.5, -91.5, -90.5, -89.5, -88.5)],
}
REPORT["objective_visibility"] = {}
for v, cam in CAMS.items():
    row = {}
    for nm, pts in OBJ_PTS.items():
        inframe, seen = 0, {"graybox": 0, "kit": 0}
        for p in pts:
            q = rb(p)
            c = world_to_camera_view(scene, cam, q)
            if not (0 <= c.x <= 1 and 0 <= c.y <= 1 and c.z > 0):
                continue
            inframe += 1
            o = cam.matrix_world.translation
            d = q - o
            for label, t in (("graybox", gb_all), ("kit", gb_kit_state)):
                seen[label] += t.ray_cast(o, d.normalized(), d.length - 0.08)[0] is None
        if inframe:
            row[nm] = {"points_in_frame": inframe, "visible_graybox": seen["graybox"], "visible_kit": seen["kit"]}
    REPORT["objective_visibility"][v] = row

# 6) interpenetration: kit vs kit and kit vs kept non-shell graybox parts (triangle overlap)
INTENDED = [("Pipe_", "Pipe_"), ("CableTray", "CableTray"), ("Conduit_Cab", "Switchgear_"), ("Conduit_Cab", "TraySouth"),
            ("Conduit_Junction", "Conduit_Junction"), ("Conduit_Junction", "JunctionBoxWall.PanelHood"),
            ("Flange", "Pipe_"), ("PipeBracket", "Pipe_"), ("TrayHanger", "Tray"), ("TrayBracket", "TraySouth"),
            ("BreakerSurround", "MainBreaker.Plate"), ("Switchgear_1", "MainBreaker.Plate"), ("Switchgear_", "SwitchgearLamp"), ("TraySouth", "TrayNorth"),
            ("TrayNorth", "TrayMain"), ("Conduit_TunnelLamp", "CageLamp_TunnelDoorLamp"), ("CageLamp_SwitchgearWorkLamp", "SwitchgearWorkLamp.Rod"),
            ("JunctionBox", "JunctionBoxWall."), ("Conduit_Junction", "JunctionBox"), ("Flange", "PipeRun"), ("PipeBracket", "PipeRun"),
            ("TrayMain", "TrayHanger"), ("TraySouth", "TrayBracket")]


def intended(a, b):
    return any((x in a and y in b) or (x in b and y in a) for x, y in INTENDED)


inst_trees = []
for i in INST:
    t, _ = tree(i["objs"])
    mn, mx = K.bounds(i["objs"])
    inst_trees.append((i["name"], t, mn, mx))
for o in PART_OBJS:
    if not o.name.startswith("Band_"):
        t, _ = tree([o])
        mn, mx = K.bounds([o])
        inst_trees.append((o.name, t, mn, mx))
NKIT = len(inst_trees)
kept = [o for o in C_GB.objects if ".Shell." not in o.name and "Workspace" not in o.name]
for o in kept:
    t, _ = tree([o])
    mn, mx = K.bounds([o])
    inst_trees.append((o.name.split("PowerRoom.")[-1], t, mn, mx))
clash = []
for a in range(len(inst_trees)):
    na, ta, mna, mxa = inst_trees[a]
    for b in range(a + 1, len(inst_trees)):
        nb, tb, mnb, mxb = inst_trees[b]
        if a >= NKIT and b >= NKIT:
            continue
        if not all(mna[k] < mxb[k] and mxa[k] > mnb[k] for k in range(3)):
            continue
        n = len(ta.overlap(tb))
        if n:
            clash.append({"a": na, "b": nb, "tri_pairs": n, "intended": intended(na, nb)})
REPORT["interpenetration_unintended"] = [c for c in clash if not c["intended"]]
REPORT["interpenetration_intended_count"] = sum(c["intended"] for c in clash)

# 7) cost: instances, MeshParts, triangles, unique meshes; screen coverage per asset in the four views
PROPOSAL = {"Kit_Switchgear": 1200, "Kit_Transformer": 2000, "Kit_Pipe_FlangeJoint": 150, "Kit_Lamp_Cage": 440,
            "Kit_Pipe_Straight": 48, "Kit_Pipe_Elbow90": 200, "Kit_Pipe_Bracket": 150, "Kit_Pilaster_16": 60,
            "Kit_Lamp_Fluorescent": 212, "Kit_CableTray_Straight": 150, "Kit_CableTray_Straight8": 300}
cost_rows = {}
for i in INST:
    r = cost_rows.setdefault(i["asset"], {"instances": 0, "meshparts": 0, "tris_each": STATS[i["asset"]]["tris"],
                                          "build_gate": STATS[i["asset"]]["budget"], "proposal_s6": PROPOSAL.get(i["asset"])})
    r["instances"] += 1
    r["meshparts"] += len(i["objs"])
for r in cost_rows.values():
    r["tris_total"] = r["instances"] * r["tris_each"]
    if r["proposal_s6"]:
        r["over_s6_total"] = max(0, r["tris_each"] - r["proposal_s6"]) * r["instances"]
REPORT["cost"] = {"assets": cost_rows, "instances": len(INST), "meshparts": sum(r["meshparts"] for r in cost_rows.values()),
                  "tris": sum(r["tris_total"] for r in cost_rows.values()), "unique_meshes": len({o.data.name for o in kit_objs}),
                  "unique_mesh_material_pairs": len({(o.data.name, o.active_material.name) for o in kit_objs}),
                  "graybox_parts_replaced": len(C_REPL.objects),
                  "native_parts": {"cylinders": sum(1 for o in PART_OBJS if o["roblox_part"] == "Cylinder"),
                                   "band_blocks": sum(1 for o in PART_OBJS if o.name.startswith("Band_"))},
                  "proposal_pilot_target": "60-90 MeshParts, <= 15k added tris (§6)"}

# ---------------------------------------------------------------- calibrated scene, viewport, save

set_condition("unpowered", "V1b")
FLASH.hide_viewport = True  # unhide and parent to a camera to preview the flashlight
scene["calibration"] = json.dumps(FIT)
scene["grade_note"] = "Roblox Grade (contrast +0.1, saturation -0.2, tint E8F0FF) is applied to the review frames only"
scene.camera = CAMS["V1b"]
bpy.context.view_layer.layer_collection.children[C_REPL.name].hide_viewport = True
scene.render.image_settings.file_format = "PNG"
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            sp = area.spaces.active
            sp.shading.type = "RENDERED"
            sp.region_3d.view_perspective = "CAMERA"
blend = os.path.join(KIT, "PowerRoom_Mockup_R2.blend")  # #068B (the #068 file stays as it was)
bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)

# ---------------------------------------------------------------- screen coverage (after saving; not saved)

assets = sorted({i["asset"] for i in INST})
idmat = {}
for k, a in enumerate(assets):
    m = bpy.data.materials.new(f"ID_{a}")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    em, out = nt.nodes.new("ShaderNodeEmission"), nt.nodes.new("ShaderNodeOutputMaterial")
    em.inputs["Color"].default_value = ((k + 1) / 64, 1, 0, 1)
    nt.links.new(em.outputs[0], out.inputs[0])
    idmat[a] = m
blk = bpy.data.materials.new("ID_none")
blk.use_nodes = True
blk.node_tree.nodes.clear()
e2, o2 = blk.node_tree.nodes.new("ShaderNodeEmission"), blk.node_tree.nodes.new("ShaderNodeOutputMaterial")
e2.inputs["Color"].default_value = (0, 0, 0, 1)
blk.node_tree.links.new(e2.outputs[0], o2.inputs[0])
for o in scene.objects:
    if o.type == "MESH":
        for s in o.material_slots:
            s.link = "OBJECT"
            s.material = idmat.get(o.get("kit_asset"), blk)
for lo in LIGHTS:
    lo.hide_render = True
WBG.inputs["Strength"].default_value = 0
scene.eevee.taa_render_samples = 1
scene.render.filter_size = 0.0
scene.render.image_settings.file_format = "OPEN_EXR"
cov = {}
for v in VIEWS:
    px = render(v, tmp)
    ids = np.where(px[..., 1] > 0.5, np.round(px[..., 0] * 64).astype(int) - 1, -1)
    tot = ids.size
    for k, a in enumerate(assets):
        n = int((ids == k).sum())
        if n:
            cov.setdefault(a, {})[v] = round(100 * n / tot, 2)
REPORT["screen_coverage_pct"] = cov
# nearest camera distance per asset (pixels per stud at that distance = 764 / (2 tan 35° d))
near = {}
for i in INST:
    mn, mx = K.bounds(i["objs"])
    c = (mn + mx) / 2
    d = min((CAMS[v].matrix_world.translation - c).length for v in VIEWS)
    if i["asset"] not in near or d < near[i["asset"]]["nearest_view_distance"]:
        near[i["asset"]] = {"nearest_view_distance": round(d, 1), "px_per_stud": round(RES[1] / (2 * math.tan(math.radians(VFOV / 2)) * d), 1)}
REPORT["nearest_view"] = near
K.write_json(os.path.join(KIT, "mockup_report_R2.json"), REPORT)
print("[mockup] fit", FIT, "| instances", len(INST), "| tris", REPORT["cost"]["tris"], "| saved", blend)
