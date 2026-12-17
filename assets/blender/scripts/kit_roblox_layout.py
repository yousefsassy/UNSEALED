"""Export the approved R2 PowerRoom kit placement (PowerRoom_Mockup_R2.blend) in Roblox coordinates (#069).

Run from the repo root:
  blender -b assets/blender/kit/PowerRoom_Mockup_R2.blend --factory-startup --python assets/blender/scripts/kit_roblox_layout.py

Writes assets/blender/kit/powerroom_kit_layout.json:
  meshes     unique mesh (asset + part): Roblox material/colour, size and centre offset from the asset pivot (Roblox
             local axes) - the values the uploaded MeshPart must reproduce (import validation)
  meshparts  every kit MeshPart: mesh key, world CFrame (12 numbers), Size, Material, Color, CastShadow
  parts      native Parts (Cylinder pipe/conduit runs, painted band): shape, CFrame, Size, Material, Color
Blender (x, y, z) = Roblox (-X, Z, Y). Kit meshes are Blender-local (converted on both sides); native Parts were built
in Roblox-local axes (converted on the world side only), see kit_mockup.py.
"""
import json
import os

import bpy
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "blender", "kit", "powerroom_kit_layout.json")
M3 = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # Roblox <-> Blender (self-inverse)


def r(v, n=4):
    return round(v + 0.0, n)


def cf(rot, pos):
    return [r(pos.x), r(pos.y), r(pos.z)] + [r(rot[i][j], 6) for i in range(3) for j in range(3)]


def bbox(me):
    xs = [v.co for v in me.vertices]
    mn = Vector([min(p[i] for p in xs) for i in range(3)])
    mx = Vector([max(p[i] for p in xs) for i in range(3)])
    return mn, mx


meshes, meshparts, parts, instances = {}, [], [], {}
for o in sorted(bpy.data.collections["Kit"].objects, key=lambda o: o.name):
    asset, inst, sx = o["kit_asset"], o["kit_instance"], float(o.get("length_scale", 1.0))
    if inst not in instances:  # the asset pivot (bottom centre / mounting point) in Roblox world space
        loc0, rot0, _ = o.matrix_world.decompose()
        instances[inst] = {"asset": asset, "pivot": cf(M3 @ rot0.to_matrix() @ M3, M3 @ loc0)}
    part_name = o.name.split("__", 1)[1]
    key = f"{asset}_{part_name}"
    mn, mx = bbox(o.data)
    c_l = M3 @ ((mn + mx) / 2)  # Roblox-local centre offset from the asset pivot
    s_b = mx - mn
    s_l = Vector((s_b.x, s_b.z, s_b.y))
    meshes.setdefault(key, {"asset": asset, "part": part_name, "tris": sum(len(p.vertices) - 2 for p in o.data.polygons),
                            "size": [r(v) for v in s_l], "centre": [r(v) for v in c_l]})
    loc, rot_q, scl = o.matrix_world.decompose()
    rot_r = M3 @ rot_q.to_matrix() @ M3
    s_r = Vector((abs(scl.x), abs(scl.z), abs(scl.y)))  # local scale in Roblox axes
    pos = M3 @ loc + rot_r @ Vector((c_l.x * s_r.x, c_l.y * s_r.y, c_l.z * s_r.z))
    meshparts.append({"name": f"{inst}_{part_name}", "instance": inst, "mesh": key, "cframe": cf(rot_r, pos),
                      "size": [r(s_l[i] * s_r[i]) for i in range(3)], "material": o["roblox_material"],
                      "color": o["roblox_color"].upper(), "cast_shadow": bool(o.visible_shadow), "length_scale": r(sx)})

for o in sorted(bpy.data.collections["Kit_NativeParts"].objects, key=lambda o: o.name):
    loc, rot_q, _ = (M3.to_4x4() @ o.matrix_world).decompose()
    rot_r = rot_q.to_matrix()
    parts.append({"name": o.name, "shape": o["roblox_part"], "cframe": cf(rot_r, loc), "size": list(o["roblox_size"]),
                  "material": o["roblox_material"], "color": o["roblox_color"].upper()})

out = {"source": "assets/blender/kit/PowerRoom_Mockup_R2.blend (#068B R2, approved for integration in #069)",
       "meshes": meshes, "instances": instances, "meshparts": meshparts, "parts": parts}
json.dump(out, open(OUT, "w"), indent=1)
inst = {m["instance"] for m in meshparts}
print(json.dumps({"OK": True, "unique_meshes": len(meshes), "meshparts": len(meshparts), "instances": len(inst),
                  "parts": len(parts), "tris": sum(meshes[m["mesh"]]["tris"] for m in meshparts)}))
