import bpy, os, math
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/baking-soda-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Baking_Soda_Review_v01');bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Baking_Soda_Model_v01'); studio=bpy.data.collections.new('LL_Baking_Soda_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def move(o,c=model):
 for x in list(o.users_collection): x.objects.unlink(o)
 c.objects.link(o); return o
def mat(n,c,r=.5):
 m=bpy.data.materials.new('LL_BakingSoda_'+n); m.diffuse_color=(*c,1); m.use_nodes=True; p=next(node for node in m.node_tree.nodes if node.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
blue=mat('Soft_Blue_Paperboard',(.48,.70,.78),.72); cream=mat('Warm_Cream_Label',(.96,.86,.66),.64); ink=mat('Botanical_Brown_Ink',(.20,.16,.10),.5); green=mat('Leaf_Green',(.28,.43,.25),.6); white=mat('White_Powder',(.97,.97,.92),.8); fold=mat('Paper_Fold_Shadow',(.38,.57,.65),.8);bg=mat('Warm_Peach_Studio',(.82,.69,.60),.85)
def cube(n,loc,scale,ma,bev=.001):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=move(bpy.context.object); o.name=n; o.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma)
 if bev: b=o.modifiers.new('Modest paper edge bevel','BEVEL'); b.width=bev; b.segments=4;o.data.use_auto_smooth=True;o.modifiers.new('Weighted paper normals','WEIGHTED_NORMAL')
 return o
def text(n,body,loc,size,ma,extr=.00008):
 bpy.ops.object.text_add(location=loc,rotation=(math.pi/2-math.atan(.001/.13),0,0)); o=move(bpy.context.object); o.name=n; o.data.body=body; o.data.align_x='CENTER'; o.data.align_y='CENTER'; o.data.size=size; o.data.extrude=extr; o.data.materials.append(ma); return o
# Actual slight taper, rather than a uniformly scaled cube with a tapered name.
verts=[(-.045,-.025,0),(.045,-.025,0),(.045,.025,0),(-.045,.025,0),(-.043,-.024,.130),(.043,-.024,.130),(.043,.024,.130),(-.043,.024,.130)]
faces=[(0,3,2,1),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)]
mesh=bpy.data.meshes.new('Tapered_Carton_Mesh');mesh.from_pydata(verts,[],faces);mesh.update();mesh.materials.append(blue)
body=bpy.data.objects.new('Tapered_Paperboard_Carton',mesh);model.objects.link(body)
b=body.modifiers.new('Soft paperboard corners','BEVEL');b.width=.0018;b.segments=5;mesh.use_auto_smooth=True;body.modifiers.new('Weighted carton normals','WEIGHTED_NORMAL')
# Very subtle paper fibre; no glossy plastic finish.
for material in [blue,cream]:
 nt=material.node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
 noise=nt.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=170;noise.inputs['Detail'].default_value=2
 bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.12;bump.inputs['Distance'].default_value=.00004
 nt.links.new(noise.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs[0],bs.inputs['Normal'])
def front_y(z,extra=0):return -.025+z*.001/.130-extra
label=cube('Cream_Front_Label',(0,front_y(.068,.00035),.068),(.072,.0005,.088),cream,.0012)
label.rotation_euler.x=-math.atan(.001/.13)
for x in (-.0325,.0325):
 o=cube('Fine_Botanical_Border',(x,front_y(.068,.0007),.068),(.0005,.00015,.076),green,.00015);o.rotation_euler.x=-math.atan(.001/.13)
for z in (.031,.105):cube('Fine_Botanical_Border',(0,front_y(z,.0007),z),(.065,.00015,.0005),green,.00015)
text('Label_Brand','Little Laundry',(0,front_y(.094,.0010),.094),.006,ink)
text('Label_Product','KARBONAT',(0,front_y(.077,.0010),.077),.0105,ink)
text('Label_Subtitle','TEMIZLIK KARBONATI',(0,front_y(.039,.0010),.039),.0035,ink)
# A small shallow bowl/powder illustration, with actual relief geometry.
bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,location=(0,front_y(.057,.001),.057),scale=(.014,.0013,.0055))
bowl=move(bpy.context.object);bowl.name='Bowl_Emblem';bowl.data.materials.append(ink)
for face in bowl.data.polygons:face.use_smooth=True
bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,location=(0,front_y(.061,.0018),.061),scale=(.010,.0008,.004))
mound=move(bpy.context.object);mound.name='White_Powder_Emblem';mound.data.materials.append(white)
for face in mound.data.polygons:face.use_smooth=True
# leaf accents
for x,z,a in [(-.019,.061,-.5),(.019,.061,.5)]:
 bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=10, location=(x,front_y(z,.0011),z), scale=(.006,.001,.0025)); o=move(bpy.context.object); o.name='Botanical_Leaf_Accent'; o.rotation_euler[1]=a; o.data.materials.append(green)
# Closed tuck-end paperboard flaps, only fractions of a millimetre thick.
cube('Top_Flap_Left',(-.0215,0,.13035),(.043,.048,.0005),blue,.00018)
cube('Top_Flap_Right',(.0215,0,.13065),(.043,.048,.0005),blue,.00018)
cube('Top_Center_Fold',(0,0,.13094),(.00020,.046,.00012),fold,.00005)
cube('Top_Back_Tuck_Fold',(0,.018,.13090),(.084,.010,.00035),blue,.00012)
# Small cream botanical marks on the right side, not another gameplay control.
for z in [.030,.065,.100]:
 x=.045-z*.002/.13+.0005
 for yy,zz in [(-.002,z+.002),(.002,z+.002),(0,z-.002)]:
  bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,location=(x,yy,zz),scale=(.00035,.0018,.0025))
  o=move(bpy.context.object);o.name='Side_Botanical_Petal';o.data.materials.append(cream)
# studio
cyl=None
bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.12,depth=.01,location=(0,0,-.005)); ped=move(bpy.context.object,studio); ped.name='Review_Pedestal'; ped.data.materials.append(cream);be=ped.modifiers.new('Soft display rim','BEVEL');be.width=.002;be.segments=4;ped.data.use_auto_smooth=True;ped.modifiers.new('Weighted display normals','WEIGHTED_NORMAL')
bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.010)); floor=move(bpy.context.object,studio); floor.data.materials.append(bg)
w=bpy.data.worlds.new('BakingSoda_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.82,.75,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.2,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
 d=bpy.data.lights.new('BakingSoda_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('BakingSoda_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
for n,loc,scale in [('Hero',(.24,-.48,.24),.27),('Front',(0,-.52,.20),.24)]:
 d=bpy.data.cameras.new('BakingSoda_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('BakingSoda_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
s.camera=bpy.data.objects['BakingSoda_Camera_Hero']; s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=True;s.render.threads_mode='FIXED';s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic';s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/baking-soda-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/baking-soda-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['BakingSoda_Camera_Front']; s.render.filepath=OUT+'/baking-soda-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('BAKING_SODA_READY')
