import bpy, os, math
from mathutils import Vector

ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/talc-v01'; os.makedirs(OUT,exist_ok=True)

s=bpy.data.scenes.new('LL_Talc_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Talc_Model_v01'); studio=bpy.data.collections.new('LL_Talc_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def move(o,c=model):
    for x in list(o.users_collection): x.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.5,metal=0):
    m=bpy.data.materials.new('LL_Talc_'+n); m.diffuse_color=(*c,1); m.use_nodes=True; p=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; p.inputs['Metallic'].default_value=metal; return m
cream=mat('Warm_Cream_Container',(.95,.82,.65),.65); peach=mat('Peach_Cap',(.94,.52,.47),.55); label=mat('Cream_Label',(.99,.91,.73),.7); sage=mat('Sage_Botanical',(.34,.50,.27),.6); ink=mat('Brown_Ink',(.30,.16,.09),.55); white=mat('Talc_White',(.98,.96,.88),.8); bg=mat('Warm_Peach_Studio',(.84,.70,.61),.9)
def cyl(n,r,d,loc,ma,bev=.001,verts=64):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=d,location=loc); o=move(bpy.context.object); o.name=n; o.data.materials.append(ma); o.data.use_auto_smooth=True
    if bev: b=o.modifiers.new('Rounded tactile edge','BEVEL'); b.width=bev; b.segments=4; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
    return o
def cube(n,loc,scale,ma,bev=.001):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=move(bpy.context.object); o.name=n; o.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma); o.data.use_auto_smooth=True
    if bev: b=o.modifiers.new('Soft label edge','BEVEL'); b.width=bev; b.segments=4; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
    return o
def text(n,body,loc,size,ma):
    bpy.ops.object.text_add(location=loc,rotation=(math.pi/2,0,0)); o=move(bpy.context.object); o.name=n; o.data.body=body; o.data.align_x='CENTER'; o.data.align_y='CENTER'; o.data.size=size; o.data.extrude=.00012; o.data.materials.append(ma); return o
# Rounded talc jar and broad, visibly perforated shaker cap.
cyl('Rounded_Talc_Container',.052,.115,(0,0,.0575),cream,.008)
cyl('Peach_Shaker_Cap',.055,.020,(0,0,.125),peach,.003)
cap=bpy.data.objects['Peach_Shaker_Cap']
for i in range(7):
    a=2*math.pi*i/6; r=.024 if i<6 else 0
    cutter=cyl('Temporary_Hole',.0028,.030,(r*math.cos(a),r*math.sin(a),.125),ink,0,24)
    bpy.context.view_layer.objects.active=cap
    mod=cap.modifiers.new('Actual shaker opening','BOOLEAN'); mod.operation='DIFFERENCE'; mod.object=cutter
    bpy.ops.object.modifier_apply(modifier=mod.name); bpy.data.objects.remove(cutter,do_unlink=True)
cyl('Shadow_Inside_Cap',.047,.001,(0,0,.118),ink,0)
cyl('Cap_Rim',.057,.006,(0,0,.115),peach,.002)
front=-.053
def fy(x,extra=0): return -math.sqrt(.053**2-x*x)-extra
# A cylindrical label hugs the container rather than floating in front of it.
verts=[]; faces=[]
for z in (.025,.100):
    for i in range(65):
        a=-.81+1.62*i/64; verts.append((.053*math.sin(a),-.053*math.cos(a),z))
for i in range(64): faces.append((i,i+1,i+66,i+65))
mesh=bpy.data.meshes.new('Curved_Label_Mesh'); mesh.from_pydata(verts,[],faces); mesh.update()
o=bpy.data.objects.new('Wrapped_Cream_Label',mesh); model.objects.link(o); o.data.materials.append(label)
for poly in mesh.polygons: poly.use_smooth=True
solid=o.modifiers.new('Paper thickness','SOLIDIFY'); solid.thickness=.00015
# Place each glyph tangent to the curved label.
def wrapped(n,body,z,size):
    advance=size*.64
    for i,ch in enumerate(body):
        x=(i-(len(body)-1)/2)*advance; angle=math.asin(x/.053)
        o=text(n+'_'+str(i),ch,(x,fy(x,.0004),z),size,ink)
        o.rotation_euler=(math.pi/2,0,angle)
wrapped('Label_Brand','Little Laundry',.090,.0050)
wrapped('Label_Product','TALK PUDRASI',.077,.0075)
wrapped('Label_Subtitle','YUMUSAK TEMIZLIK',.035,.0032)
# restrained cotton/botanical emblem
for x,z in [(-.014,.060),(0,.063),(.014,.060)]:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(x,fy(x,.001),z),scale=(.009,.0012,.012)); o=move(bpy.context.object); o.name='Cotton_Boll_Emblem'; o.data.materials.append(white)
    for poly in o.data.polygons: poly.use_smooth=True
for x,z,a in [(-.026,.060,-.5),(.026,.060,.5)]:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,location=(x,fy(x,.001),z),scale=(.006,.001,.0025)); o=move(bpy.context.object); o.name='Sage_Leaf_Emblem'; o.rotation_euler[1]=a; o.data.materials.append(sage)
    for poly in o.data.polygons: poly.use_smooth=True
# warm studio
cyl('Review_Pedestal',.12,.01,(0,0,-.005),label,.002)
bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.010)); floor=move(bpy.context.object,studio); floor.data.materials.append(bg)
w=bpy.data.worlds.new('Talc_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.0,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
    d=bpy.data.lights.new('Talc_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('Talc_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
for n,loc,scale in [('Hero',(.24,-.48,.24),.27),('Front',(0,-.52,.20),.24)]:
    d=bpy.data.cameras.new('Talc_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('Talc_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
s.camera=bpy.data.objects['Talc_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/talc-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/talc-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['Talc_Camera_Front']; s.render.filepath=OUT+'/talc-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('TALC_READY')
