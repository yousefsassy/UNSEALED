"""Refined kit (#068B) inspection file and neutral review renders.
  blender -b --factory-startup --python assets/blender/scripts/kit_overview.py
Writes assets/blender/kit/Kit_Overview_R2.blend (the #068 Kit_Pilot_Overview.blend is left as it was) and, in
docs/screenshots/M7_P3_kit_refine/: OVERVIEW_neutral.png (every asset, rows = families) and HERO_<asset>.png
(1600 px: switchgear in situ with the breaker surround and place stand-ins, transformer, junction box with stand-ins for
the place's indicator lamps and ammeter). Neutral studio light and preview materials: not Roblox rendering.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
KIT = os.path.join(ROOT, "assets", "blender", "kit")
OUT = os.path.join(ROOT, "docs", "screenshots", "M7_P3_kit_refine")
FAMILIES = ["Switchgear", "Transformer", "Junctionbox", "Pipe", "Cabletray", "Lamp", "Pilaster"]

scene = K.reset()
hero = {}
BIG = {"Switchgear", "Transformer", "Junctionbox", "Pilaster"}  # left column; small parts in a right column
col_y = {True: 30.0, False: 30.0}  # overview rows start away from the origin, where the hero assets sit
for fam in FAMILIES:
    with bpy.data.libraries.load(os.path.join(KIT, f"Kit_{fam}.blend"), link=False) as (src, dst):
        dst.collections = [c for c in src.collections if c in ("Preview_NotExported_Layout", "Preview_NotExported_InSitu",
                                                                "Kit_Transformer", "Kit_JunctionBox")]
    for col in dst.collections:
        scene.collection.children.link(col)
        if col.name.startswith("Preview_NotExported_Layout"):
            col.name = f"Overview_{fam}"
            mn, mx = K.bounds(list(col.objects))
            big = fam in BIG
            if fam == "Pilaster":  # lay the 16-stud pier on its back so it does not set the frame height
                for o in col.objects:
                    o.rotation_euler.x += math.radians(-90)
                bpy.context.view_layer.update()
                mn, mx = K.bounds(list(col.objects))
            for o in col.objects:
                o.location += Vector(((0.0 if big else 22.0) - mn.x, col_y[big] - mn.y, -mn.z))
            col_y[big] += (mx.y - mn.y) + 2.0
        else:
            hero[col.name.split(".")[0]] = col

# junction box stand-ins for the place's own parts (not exported): six indicator lamps, ammeter face, a wall
jb = hero["Kit_JunctionBox"]
B = K.Builder("PlaceStandIn")
for k, hx in enumerate(("#C81E1A",) * 4 + ("#28462C",) * 2):
    B.box("Diffuser", (2.5 - k, -1.04, 2.7), (0.35, 0.1, 0.35))
lamps = B.finalize(jb, {"Diffuser": "Lamps"})
B.cyl("Face", (-2.6, -1.0, 1.1), 0.7, 0.15, axis="Y", seg=24)
B.box("Concrete", (0, 0.1, 0), (12, 0.2, 9.5))
stand = B.finalize(jb, {"Face": "Ammeter", "Concrete": "Wall"})
lamps[0].data.materials[0] = mred = bpy.data.materials.new("Preview_Neon_Red")
mred.use_nodes = True
b = next(n for n in mred.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
b.inputs["Base Color"].default_value = b.inputs["Emission Color"].default_value = K.hex_rgb("#C81E1A") + [1]
b.inputs["Emission Strength"].default_value = 4.0
wall = next(o for o in stand if o.name.endswith("Wall"))

K.studio(scene, (1600, 1600))
bpy.data.objects["Preview_Floor"].scale = (4, 4, 1)
os.makedirs(OUT, exist_ok=True)
groups = {"Kit_Switchgear_InSitu": hero["Preview_NotExported_InSitu"], "Kit_Transformer": hero["Kit_Transformer"], "Kit_JunctionBox": jb}
overview = [c for c in scene.collection.children if c.name.startswith("Overview_")]


def only(cols):
    for c in list(groups.values()) + overview:
        c.hide_render = c not in cols


for name, col in groups.items():
    only([col])
    objs = [o for o in col.objects if o is not wall]
    if name == "Kit_JunctionBox":  # a wall-mounted box: stand the floor under it, view slightly from the left
        for o in col.objects:
            o.location.z = 3.8
        bpy.context.view_layer.update()
    K.render_views(scene, objs, OUT, "HERO", [(name, -32, 12)], res=1600, lens=50)

# overview: one wide frame of every refined asset
only(overview)
mn, mx = K.bounds([o for c in overview for o in c.objects])
bpy.data.objects["Preview_Floor"].location = ((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, -0.002)
cd = bpy.data.cameras.new("OverviewCam")
cd.lens = 35
cam = bpy.data.objects.new("OverviewCam", cd)
scene.collection.objects.link(cam)
c = (mn + mx) / 2
d = Vector((-0.25, -0.8, 1.2)).normalized()
scene.camera = cam
scene.render.resolution_x, scene.render.resolution_y = 2400, 1600
cd.type = "ORTHO"  # an asset sheet: orthographic, fitted to every object's projected corners
cam.location = c + d * 200
cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
bpy.context.view_layer.update()
inv = cam.matrix_world.inverted()
pts = [inv @ (o.matrix_world @ Vector(k)) for col in overview for o in col.objects for k in o.bound_box]
x0, x1 = min(p.x for p in pts), max(p.x for p in pts)
y0, y1 = min(p.y for p in pts), max(p.y for p in pts)
cam.location = cam.matrix_world @ Vector(((x0 + x1) / 2, (y0 + y1) / 2, 0))
cd.ortho_scale = max(x1 - x0, (y1 - y0) * 1.5) * 1.06
cd.clip_end = 1000
for ld in bpy.data.lights:  # the studio rig is sized for one asset: scale it to the whole layout
    ld.energy *= 12
for o in scene.objects:
    if o.type == "LIGHT":
        o.location = c + (o.location - Vector((0, 0, 1))) * 4
        o.rotation_euler = (c - o.location).to_track_quat("-Z", "Y").to_euler()
scene.render.filepath = os.path.join(OUT, "OVERVIEW_neutral.png")
bpy.ops.render.render(write_still=True)
only(list(groups.values()) + overview)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            sp = area.spaces.active
            sp.shading.type = "MATERIAL"
            sp.region_3d.view_location = c
            sp.region_3d.view_distance = (mx - mn).length * 0.8
            sp.region_3d.view_rotation = (-d).to_track_quat("-Z", "Y")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KIT, "Kit_Overview_R2.blend"), compress=True)
print("[overview] heroes", list(groups), "| overview rows", len(overview))
