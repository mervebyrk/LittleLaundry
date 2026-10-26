import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/alcohol-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Alcohol_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Alcohol_Model_v01'); studio=bpy.data.collections.new('LL_Alcohol_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
    for q in list(o.users_collection): q.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.55):
    m=bpy.data.materials.new('LL_Alcohol_'+n); m.use_nodes=True; p=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
blue=mat('Pale_Powder_Blue_Bottle',(.62,.76,.82),.32); cream=mat('Cream_Label',(.98,.91,.73),.68); sage=mat('Sage_Cap',(.48,.64,.49),.48); ink=mat('Botanical_Ink',(.24,.34,.22),.55); dark=mat('Brown_Ink',(.30,.20,.12),.55); bg=mat('Warm_Peach_Studio',(.84,.70,.61),.9)
def cyl(n,r,d,z,ma,bev=.003):
    bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=r,depth=d,location=(0,0,z)); o=link(bpy.context.object); o.name=n; o.data.materials.append(ma); o.data.use_auto_smooth=True; b=o.modifiers.new('Rounded edge','BEVEL'); b.width=bev; b.segments=5; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL'); return o
# Continuous rounded base, curved shoulder and neck: one closed mesh.
profile=[(0,0),(.047,0),(.053,.001),(.057,.003),(.059,.006),(.060,.010),(.060,.096),(.0595,.102),(.058,.108),(.055,.114),(.050,.119),(.043,.123),(.036,.126),(.033,.129),(.033,.137),(0,.137)]
verts=[]; faces=[]; count=96
for rad,z in profile:
    for i in range(count):
        a=2*math.pi*i/count; verts.append((rad*math.cos(a),rad*math.sin(a),z))
for j in range(len(profile)-1):
    for i in range(count):
        a=j*count+i; b=j*count+(i+1)%count; faces.append((a,b,b+count,a+count))
me=bpy.data.meshes.new('Continuous_Rounded_Bottle_Mesh'); me.from_pydata(verts,[],faces); me.update()
o=bpy.data.objects.new('Rounded_Powder_Blue_Bottle',me); model.objects.link(o); me.materials.append(blue)
for poly in me.polygons: poly.use_smooth=True
cyl('Cream_Cap',.036,.027,.1455,cream,.003)
cyl('Cap_Seam_Ring',.0365,.003,.133,cream,.001)
# Fine embossed grip bars on the screw cap.
for i in range(32):
    a=2*math.pi*i/32
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8,ring_count=6,location=(.0358*math.cos(a),.0358*math.sin(a),.146),scale=(.00055,.00055,.008))
    o=link(bpy.context.object); o.name='Cap_Grip'; o.data.materials.append(cream)

r=.0604; z0=.022; z1=.095; verts=[]; faces=[]; cols=80; rows=20
for j in range(rows+1):
    z=z0+(z1-z0)*j/rows
    for i in range(cols+1):
        a=-.82+1.64*i/cols; verts.append((r*math.sin(a),-r*math.cos(a),z))
for j in range(rows):
    for i in range(cols):
        q=j*(cols+1)+i; faces.append((q,q+1,q+cols+2,q+cols+1))
me=bpy.data.meshes.new('Curved_Cream_Label_Mesh'); me.from_pydata(verts,[],faces); me.materials.append(cream); lab=bpy.data.objects.new('Wrapped_Cream_Label',me); model.objects.link(lab);
for poly in me.polygons: poly.use_smooth=True
sol=lab.modifiers.new('Label paper thickness','SOLIDIFY'); sol.thickness=.0002
def tangent_text(prefix,text,z,size,material):
    adv=size*.64
    for i,ch in enumerate(text):
        x=(i-(len(text)-1)/2)*adv; a=math.asin(x/r); bpy.ops.object.text_add(location=(x,-math.sqrt(r*r-x*x)-.0005,z),rotation=(math.pi/2,0,a)); o=link(bpy.context.object); o.name=prefix+'_'+str(i); o.data.body=ch; o.data.align_x='CENTER'; o.data.align_y='CENTER'; o.data.size=size; o.data.extrude=.00012; o.data.materials.append(material)
tangent_text('Brand','Little Laundry',.084,.0052,dark); tangent_text('Product','TIBBI ALKOL',.069,.0071,dark); tangent_text('Subtitle','TEMIZLIK VE BAKIM',.035,.0030,dark)
for x,z,ang in [(-.018,.057,-.5),(.018,.057,.5),(-.009,.064,-.2),(.009,.064,.2)]:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(x,-math.sqrt(r*r-x*x)-.001,z),scale=(.006,.0012,.0028)); o=link(bpy.context.object); o.name='Sage_Botanical_Leaf'; o.rotation_euler[1]=ang; o.data.materials.append(sage)
    for poly in o.data.polygons: poly.use_smooth=True
cyl('Review_Pedestal',.12,.01,-.005,cream,.002); link(bpy.context.object,studio); bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.011)); floor=link(bpy.context.object,studio); floor.data.materials.append(bg)
w=bpy.data.worlds.new('Alcohol_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.0,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
    d=bpy.data.lights.new('Alcohol_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('Alcohol_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
for n,loc,scale in [('Hero',(.24,-.48,.24),.27),('Front',(0,-.52,.20),.24)]:
    d=bpy.data.cameras.new('Alcohol_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('Alcohol_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
s.camera=bpy.data.objects['Alcohol_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/alcohol-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/alcohol-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['Alcohol_Camera_Front']; s.render.filepath=OUT+'/alcohol-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('ALCOHOL_READY')
