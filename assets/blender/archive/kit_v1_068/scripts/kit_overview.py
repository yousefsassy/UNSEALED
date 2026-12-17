"""Collect every family's Preview_NotExported_Layout into one inspection file: assets/blender/kit/Kit_Pilot_Overview.blend.
Rows = families (Y), assets side by side (X). Inspection only; exports come from kit_build.py.
  blender -b --factory-startup --python assets/blender/scripts/kit_overview.py
"""

import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_lib as K  # noqa: E402

KIT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "kit"))
FAMILIES = ["Switchgear", "Transformer", "Pipe", "Cabletray", "Lamp", "Pilaster"]

scene = K.reset()
y = 0.0
for fam in FAMILIES:
    with bpy.data.libraries.load(os.path.join(KIT, f"Kit_{fam}.blend"), link=False) as (src, dst):
        dst.collections = [c for c in src.collections if c == "Preview_NotExported_Layout"]
    col = dst.collections[0]
    col.name = f"Overview_{fam}"
    scene.collection.children.link(col)
    mn, mx = K.bounds(list(col.objects))
    for o in col.objects:
        o.location += Vector((-mn.x, y - mn.y, 0))
    y += (mx.y - mn.y) + 3.0
K.studio(scene)
bpy.data.objects["Preview_Floor"].scale = (3, 3, 1)
mn, mx = K.bounds([o for c in scene.collection.children for o in c.objects])
d = Vector((-0.5, -1.0, 0.6)).normalized()
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            sp = area.spaces.active
            sp.shading.type = "MATERIAL"
            sp.region_3d.view_location = (mn + mx) / 2
            sp.region_3d.view_distance = (mx - mn).length * 0.75
            sp.region_3d.view_rotation = (-d).to_track_quat("-Z", "Y")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KIT, "Kit_Pilot_Overview.blend"), compress=True)
print("[overview]", len(bpy.data.objects), "objects")
