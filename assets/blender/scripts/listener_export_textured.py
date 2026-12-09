# Phase 4B: Listener_Textured.fbx = Listener.fbx with the albedo PNG embedded, for Studio's 3D Importer (one shared material).
# Run: blender -b assets/blender/Listener_Rigged.blend --python assets/blender/scripts/listener_export_textured.py -- <abs path>/assets/export/Listener_Textured.fbx
# Never saves the .blend.
import bpy, os, sys
from mathutils import Matrix
out = sys.argv[sys.argv.index("--") + 1]
sc = bpy.data.scenes["Listener"]
for w in bpy.context.window_manager.windows: w.scene = sc
arm = bpy.data.objects["Listener_Rig"]; arm.animation_data.action = None
for pb in arm.pose.bones: pb.matrix_basis = Matrix.Identity(4)
sc.frame_set(0); bpy.context.view_layer.update()
CRE = sorted(bpy.data.collections["Listener_Creature"].objects, key=lambda o: o.name)
for o in bpy.context.view_layer.objects: o.select_set(o in CRE)
bpy.context.view_layer.objects.active = CRE[0]
imgs = {i.name: (i.filepath, i.size[:]) for i in bpy.data.images}
mats = {m.name for o in CRE for m in o.data.materials}
print("IMAGES", imgs, "MATS", len(mats))
bpy.ops.export_scene.fbx(filepath=out, use_selection=True, object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
    axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="COPY",
    embed_textures=True, use_mesh_modifiers=True, mesh_smooth_type="FACE")
print("OUT", os.path.getsize(out))
