# Read-only inspection of a third-party .blend. Run: blender -b --factory-startup --disable-autoexec <blend> --python this -- <out_json>
import bpy, bmesh, json, sys, math
from mathutils import Vector

out = sys.argv[sys.argv.index("--") + 1]
dg = bpy.context.evaluated_depsgraph_get()
R = {"blender_file_version": list(bpy.data.version), "texts": [], "collections": {}, "objects": [], "materials": {}, "images": {}, "uv_tris": {}}

for t in bpy.data.texts:  # never executed, only described
    R["texts"].append({"name": t.name, "lines": len(t.lines), "use_module": t.use_module})

for c in bpy.data.collections:
    R["collections"][c.name] = {"objects": [o.name for o in c.objects], "children": [k.name for k in c.children],
                               "hide_render": c.hide_render, "hide_viewport": c.hide_viewport}

for o in bpy.data.objects:
    d = {"name": o.name, "type": o.type, "parent": o.parent.name if o.parent else None,
         "collections": [c.name for c in o.users_collection], "loc": [round(v, 4) for v in o.location],
         "rot_deg": [round(math.degrees(v), 2) for v in o.rotation_euler], "scale": [round(v, 4) for v in o.scale],
         "hide_render": o.hide_render, "modifiers": [m.type for m in o.modifiers]}
    if o.type == "MESH":
        me = o.data
        bm = bmesh.new(); bm.from_mesh(me)
        tris = sum(len(f.verts) - 2 for f in bm.faces)
        ngon = sum(1 for f in bm.faces if len(f.verts) != 3)
        cs = [Vector(v) for v in o.bound_box]
        mn = Vector((min(v.x for v in cs), min(v.y for v in cs), min(v.z for v in cs)))
        mx = Vector((max(v.x for v in cs), max(v.y for v in cs), max(v.z for v in cs)))
        area3d = sum(f.calc_area() for f in bm.faces)
        uvl = bm.loops.layers.uv.active
        uvarea = 0.0; umin = [9, 9]; umax = [-9, -9]; tris_uv = []
        small = 0; sharp_edges = sum(1 for e in bm.edges if not e.smooth)
        for f in bm.faces:
            if min(e.calc_length() for e in f.edges) < 0.006: small += 1
            if uvl:
                pts = [l[uvl].uv.copy() for l in f.loops]
                for p in pts:
                    umin = [min(umin[0], p.x), min(umin[1], p.y)]; umax = [max(umax[0], p.x), max(umax[1], p.y)]
                for i in range(1, len(pts) - 1):
                    a, b, c = pts[0], pts[i], pts[i + 1]
                    uvarea += abs((b - a).cross(c - a)) / 2
                    tris_uv.append([round(a.x, 4), round(a.y, 4), round(b.x, 4), round(b.y, 4), round(c.x, 4), round(c.y, 4)])
        # dihedral angle histogram: how much of the hard-edge silhouette is bevelled
        angs = [math.degrees(e.calc_face_angle(0)) for e in bm.edges if e.is_manifold]
        hist = {"<5": sum(a < 5 for a in angs), "5-30": sum(5 <= a < 30 for a in angs), "30-60": sum(30 <= a < 60 for a in angs), ">=60": sum(a >= 60 for a in angs)}
        d.update({"verts": len(bm.verts), "tris": tris, "non_tri_faces": ngon, "bbox_min": [round(v, 4) for v in mn],
                  "bbox_max": [round(v, 4) for v in mx], "dims_m": [round(v, 4) for v in (mx - mn)],
                  "area3d_m2": round(area3d, 4), "uv_layers": [u.name for u in me.uv_layers],
                  "uv_bounds": [umin, umax], "uv_area": round(uvarea, 5),
                  "faces_with_edge_lt_6mm": small, "sharp_edges": sharp_edges, "dihedral_hist": hist,
                  "has_custom_normals": me.has_custom_normals, "shade_smooth_faces": sum(1 for p in me.polygons if p.use_smooth),
                  "materials": [s.material.name if s.material else None for s in o.material_slots],
                  "color_attrs": [a.name for a in me.color_attributes]})
        R["uv_tris"][o.name] = tris_uv
        bm.free()
    R["objects"].append(d)

for m in bpy.data.materials:
    md = {"use_nodes": m.use_nodes, "links": []}
    if m.use_nodes:
        for l in m.node_tree.links:
            fn = l.from_node; extra = fn.image.name if fn.type == "TEX_IMAGE" and fn.image else ""
            md["links"].append(f"{fn.type}{'['+extra+']' if extra else ''}.{l.from_socket.name} -> {l.to_node.type}.{l.to_socket.name}")
        bsdf = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if bsdf:
            md["unlinked_inputs"] = {i.name: (list(i.default_value) if hasattr(i.default_value, "__len__") else i.default_value)
                                     for i in bsdf.inputs if not i.is_linked and i.name in ("Emission Strength", "Emission Color", "Alpha", "Specular IOR Level", "IOR", "Coat Weight")}
    R["materials"][m.name] = md

for im in bpy.data.images:
    R["images"][im.name] = {"filepath": im.filepath, "size": list(im.size), "channels": im.channels, "depth": im.depth,
                            "colorspace": im.colorspace_settings.name, "packed": bool(im.packed_file), "alpha_mode": im.alpha_mode}

json.dump(R, open(out, "w"), indent=1, default=str)
print("WROTE", out)
