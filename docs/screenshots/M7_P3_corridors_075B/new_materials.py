"""#075B local preview only: damp concrete (from our L1 library + procedural masks) and lagged steam pipe. Not production maps."""
import bpy, os, math, sys
root=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../..")); lib=root+"/assets/textures/library"
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def mat(name): m=bpy.data.materials.new(name); m.use_nodes=True; return m,m.node_tree.nodes,m.node_tree.links,next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
def find(s,k):
    d=next(x for x in os.listdir(lib) if x.startswith(s)); f=next(x for x in os.listdir(f"{lib}/{d}") if k.lower() in x.lower() and x.endswith(".png")); return f"{lib}/{d}/{f}"
def tex(N,L,path,tc,sc_,data=False):
    t=N.new("ShaderNodeTexImage"); t.image=bpy.data.images.load(path); t.image.colorspace_settings.name="Non-Color" if data else "sRGB"
    mp=N.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value=(sc_,)*3; L.new(tc.outputs["UV"],mp.inputs[0]); L.new(mp.outputs[0],t.inputs[0]); return t
def mapr(N,L,src,a,b,c,d): m=N.new("ShaderNodeMapRange"); m.inputs[1].default_value,m.inputs[2].default_value,m.inputs[3].default_value,m.inputs[4].default_value=a,b,c,d; L.new(src,m.inputs[0]); return m.outputs[0]
def math_(N,L,op,a,b):
    m=N.new("ShaderNodeMath"); m.operation=op
    for i,v in enumerate((a,b)):
        if isinstance(v,(int,float)): m.inputs[i].default_value=v
        else: L.new(v,m.inputs[i])
    return m.outputs[0]
def mix(N,L,f,a,col):
    m=N.new("ShaderNodeMix"); m.data_type="RGBA"; m.blend_type="MIX"; L.new(f,m.inputs["Factor"]); s=[i for i in m.inputs if i.type=="RGBA"]; L.new(a,s[0]); s[1].default_value=(*col,1); return next(o for o in m.outputs if o.type=="RGBA")
def wall(name,damp):
    m,N,L,B=mat(name); tc=N.new("ShaderNodeTexCoord"); c=tex(N,L,find("L1","color"),tc,1); r=tex(N,L,find("L1","rough"),tc,1,True); nm=tex(N,L,find("L1","normal"),tc,1,True)
    nn=N.new("ShaderNodeNormalMap"); L.new(nm.outputs[0],nn.inputs["Color"]); L.new(nn.outputs[0],B.inputs["Normal"]); col,ro=c.outputs[0],r.outputs[0]
    if damp:
        sx=N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["UV"],sx.inputs[0])
        def noise(sx_,sy,det): 
            n=N.new("ShaderNodeTexNoise"); mp=N.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value=(sx_,sy,1); L.new(tc.outputs["UV"],mp.inputs[0]); L.new(mp.outputs[0],n.inputs["Vector"]); n.inputs["Detail"].default_value=det; return n.outputs[0]
        run_=mapr(N,L,noise(9,.35,6),.52,.66,0,1); blot=mapr(N,L,noise(1.6,1.1,8),.46,.62,0,1); tide=mapr(N,L,math_(N,L,"ADD",sx.outputs[1],math_(N,L,"MULTIPLY",noise(4,.2,5),.35)),.62,.4,0,1)
        wet=math_(N,L,"MAXIMUM",math_(N,L,"MULTIPLY",run_,blot),tide); salt=math_(N,L,"MULTIPLY",mapr(N,L,noise(14,14,9),.52,.7,0,.55),math_(N,L,"MULTIPLY",mapr(N,L,wet,.1,.45,0,1),mapr(N,L,wet,.45,.8,1,0)))
        col=mix(N,L,math_(N,L,"MULTIPLY",wet,.72),col,(.016,.018,.015)); col=mix(N,L,math_(N,L,"MULTIPLY",math_(N,L,"MULTIPLY",run_,blot),.35),col,(.06,.028,.012)); col=mix(N,L,salt,col,(.2,.2,.18)); ro=math_(N,L,"SUBTRACT",ro,math_(N,L,"MULTIPLY",wet,.38))
    L.new(col,B.inputs["Base Color"]); L.new(ro,B.inputs["Roughness"]); return m
def pipe():
    m,N,L,B=mat("steam"); tc=N.new("ShaderNodeTexCoord"); geo=N.new("ShaderNodeNewGeometry"); n=N.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value=3.5; n.inputs["Detail"].default_value=9; L.new(tc.outputs["Object"],n.inputs["Vector"])
    s=N.new("ShaderNodeSeparateXYZ"); L.new(geo.outputs["Normal"],s.inputs[0]); rgb=N.new("ShaderNodeRGB"); rgb.outputs[0].default_value=(.13,.062,.032,1)
    col=mix(N,L,mapr(N,L,n.outputs[0],.5,.66,0,.85),rgb.outputs[0],(.028,.014,.009)); col=mix(N,L,math_(N,L,"MULTIPLY",mapr(N,L,s.outputs[2],.35,1,0,.6),mapr(N,L,n.outputs[0],.35,.55,1,.3)),col,(.17,.155,.13)); L.new(col,B.inputs["Base Color"]); L.new(mapr(N,L,n.outputs[0],.35,.7,.55,.9),B.inputs["Roughness"])
    bp=N.new("ShaderNodeBump"); bp.inputs["Strength"].default_value=.35; L.new(n.outputs[0],bp.inputs["Height"]); L.new(bp.outputs[0],B.inputs["Normal"]); return m
W=8
def plane(x,m): bpy.ops.mesh.primitive_plane_add(size=W,location=(x,0,W/2),rotation=(math.pi/2,0,0)); bpy.context.object.data.materials.append(m)
plane(-W/2-.05,wall("dry",False)); plane(W/2+.05,wall("damp",True)); P=pipe()
cu=bpy.data.curves.new("p","CURVE"); cu.dimensions="3D"; cu.bevel_depth=.525; cu.bevel_resolution=6; sp=cu.splines.new("POLY"); pts=[(-9,-.8,6.6),(3.4,-.8,6.6)]+[(3.4+1.2*math.sin(a*math.pi/16),-.8,5.4+1.2*math.cos(a*math.pi/16)) for a in range(1,9)]+[(4.6,-.8,3.2)]
sp.points.add(len(pts)-1)
for q,v in zip(sp.points,pts): q.co=(*v,1)
o=bpy.data.objects.new("p",cu); sc.collection.objects.link(o); cu.materials.append(P)
def cyl(loc,r,d,rot):
    bpy.ops.mesh.primitive_cylinder_add(vertices=40,radius=r,depth=d,location=loc,rotation=rot); bpy.context.object.data.materials.append(P); b=bpy.context.object.modifiers.new("b","BEVEL"); b.width=.03
X=(0,math.pi/2,0)
for x in(-6.5,-3.5,-.5,2.3): cyl((x,-.8,6.6),.56,.12,X)
for x in(.9,1.08): cyl((x,-.8,6.6),.88,.14,X)
for z in(3.55,3.2): cyl((4.6,-.8,z),.88,.14,(0,0,0))
for i in range(8):
    a=i*math.pi/4; cyl((.99,-.8+.72*math.cos(a),6.6+.72*math.sin(a)),.07,.5,X)
def light(loc,e,c,r=.25): l=bpy.data.lights.new("l","POINT"); l.energy=e; l.color=c; l.shadow_soft_size=r; k=bpy.data.objects.new("l",l); k.location=loc; sc.collection.objects.link(k)
light((1.5,-4.5,7.4),420,(1,.62,.3)); light((-6,-6,5),160,(.75,.85,1)); sc.world=bpy.data.worlds.new("w"); sc.world.use_nodes=True
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); cam.data.lens=34; cam.location=(0,-15.5,4.2); cam.rotation_euler=(math.pi/2,0,0); sc.collection.objects.link(cam); sc.camera=cam
try: sc.render.engine="BLENDER_EEVEE"
except TypeError: sc.render.engine="BLENDER_EEVEE_NEXT"
sc.render.resolution_x,sc.render.resolution_y=1280,620; sc.view_settings.view_transform="Standard"; sc.render.image_settings.file_format="JPEG"; sc.render.filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)),"PREVIEW_new_materials_blender.jpg"); bpy.ops.render.render(write_still=True)
