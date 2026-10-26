"""One approved-scope Blender review asset; no other products or game edits."""
import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'
OUT=os.path.join(ROOT,'assets/3d/reviews/soap-v01')
os.makedirs(OUT,exist_ok=True)
scene=bpy.data.scenes.new('LL_Soap_Review_v01')
bpy.context.window.scene=scene
scene.unit_settings.system='METRIC'
scene.unit_settings.scale_length=1
models=bpy.data.collections.new('LL_Soap_Model_v01');scene.collection.children.link(models)
studio=bpy.data.collections.new('LL_Soap_Studio_v01');scene.collection.children.link(studio)
def link(obj,collection=models):
 for c in list(obj.users_collection):c.objects.unlink(obj)
 collection.objects.link(obj)
 return obj
def material(name,color,rough=.4,coat=0):
 m=bpy.data.materials.new('LL_Soap_'+name);m.use_nodes=True
 n=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
 n.inputs['Base Color'].default_value=(*color,1)
 n.inputs['Roughness'].default_value=rough
 for k in ['Coat Weight','Clearcoat']:
  if k in n.inputs:n.inputs[k].default_value=coat
 m.diffuse_color=(*color,1)
 return m
sage=material('Sage',(0.44,.65,.40),.3,.3)
cream=material('Cream',(.95,.83,.62),.36,.12)
paper=material('Label',(.98,.91,.75),.72)
ink=material('WarmBrown',(.20,.10,.055),.6)
leafmat=material('BotanicalGreen',(.22,.39,.18),.5)
blush=material('Backdrop',(.87,.71,.64),.82)
dark=material('PumpOpening',(.10,.13,.075),.55)
def smooth(obj):
 for f in obj.data.polygons:f.use_smooth=True
 return obj
def cyl(name,loc,radius,depth,mat):
 bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=radius,depth=depth,location=loc)
 o=link(bpy.context.object);o.name=name;o.data.materials.append(mat)
 be=o.modifiers.new('Soft edge','BEVEL');be.width=min(depth*.2,.0015);be.segments=3
 smooth(o);return o
def box(name,loc,dimensions,mat,bevel):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=link(bpy.context.object);o.name=name;o.dimensions=dimensions
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 o.data.materials.append(mat);be=o.modifiers.new('Rounded moulded edges','BEVEL');be.width=bevel;be.segments=5
 o.data.use_auto_smooth=True;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL');return o
# A lathed, closed elliptical bottle; the round shoulder and foot are geometry.
profile=[(0,.001),(.0004,.029),(.0014,.035),(.0035,.0385),(.007,.040),(.014,.0405),(.13,.0405),(.143,.0395),(.152,.036),(.16,.028),(.166,.019),(.171,.017),(.177,.017),(.178,.001)]
verts=[];faces=[];N=96
for z,r in profile:
 for j in range(N):
  a=2*math.pi*j/N;verts.append((r*math.sin(a),r*.70*math.cos(a),z))
for i in range(len(profile)-1):
 for j in range(N):
  a=i*N+j;b=i*N+(j+1)%N;faces.append((a,b,b+N,a+N))
faces.extend([tuple(reversed(range(N))),tuple((len(profile)-1)*N+j for j in range(N))])
mesh=bpy.data.meshes.new('SoapBottleClosedMesh');mesh.from_pydata(verts,[],[tuple(reversed(f)) for f in faces]);mesh.update()
body=bpy.data.objects.new('Soap_Bottle',mesh);models.objects.link(body);body.data.materials.append(sage);smooth(body)
sub=body.modifiers.new('Smooth shoulder','SUBSURF');sub.levels=1;sub.render_levels=2
# Model-space root at floor; retain separate editable parts.
root=bpy.data.objects.new('Soap_AssetRoot',None);models.objects.link(root)
root['asset_id']='liquid_soap';root['status']='visual_review_pending';root['units']='meters'
for z,r,d in [(.176,.020,.009),(.182,.0205,.006),(.187,.0185,.004)]:cyl('Pump_Collar',(0,0,z),r,d,cream)
cyl('Pump_Stem',(0,0,.199),.006,.024,cream)
box('Pump_Head',(-.017,0,.214),(.089,.025,.014),cream,.005)
box('Pump_Nozzle',(-.058,0,.209),(.018,.017,.012),cream,.003)
cyl('Nozzle_Opening',(-.061,0,.2025),.0027,.001,dark)
# Curved label wraps the elliptical surface, rather than floating off its sides.
vs=[];fs=[];rows=16;cols=40;half=.031;z0=.044;z1=.133;corner=.007
for row in range(rows+1):
 z=z0+(z1-z0)*row/rows;dz=min(z-z0,z1-z)
 w=half if dz>=corner else half-corner+math.sqrt(max(0,corner*corner-(corner-dz)**2))
 for col in range(cols+1):
  u=-w+2*w*col/cols;a=u/.0405
  vs.append((.0405*math.sin(a),-.02835*math.cos(a)-.0005,z))
for row in range(rows):
 for col in range(cols):
  i=row*(cols+1)+col;fs.append((i,i+1,i+cols+2,i+cols+1))
m=bpy.data.meshes.new('WrappedLabelMesh');m.from_pydata(vs,[],fs);m.update()
label=bpy.data.objects.new('Cream_Wrapped_Label',m);models.objects.link(label);m.materials.append(paper)
so=label.modifiers.new('Label thickness','SOLIDIFY');so.thickness=.00025
font_path=os.path.join(ROOT,'assets/fonts/Nunito-Variable.ttf')
font=bpy.data.fonts.load(font_path) if os.path.exists(font_path) else None
def text(name,body,z,size):
 c=bpy.data.curves.new(name,'FONT');c.body=body;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.00004
 if font:c.font=font
 o=bpy.data.objects.new(name,c);models.objects.link(o);o.location=(0,-.02925,z);o.rotation_euler=(math.pi/2,0,0);o.data.materials.append(ink)
 return o
text('Brand_Text','Little Laundry',.119,.0062)
text('Product_Text','Sıvı sabun',.104,.009)
text('Label_Subtitle','NAZİK BAKIM',.054,.0038)
def curve(name,points,radius,mat):
 c=bpy.data.curves.new(name,'CURVE');c.dimensions='3D';c.bevel_depth=radius;c.bevel_resolution=3
 sp=c.splines.new('BEZIER');sp.bezier_points.add(len(points)-1)
 for p,co in zip(sp.bezier_points,points):p.co=co;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
 o=bpy.data.objects.new(name,c);models.objects.link(o);o.data.materials.append(mat);return o
curve('Botanical_Stem',[(-.004,-.0295,.065),(0,-.0295,.078),(.004,-.0295,.092)],.00045,leafmat)
for i,(x,z,ang) in enumerate([(-.005,.074,-.65),(.005,.082,.65),(-.002,.087,-.5)]):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,location=(x,-.030,z));o=link(bpy.context.object);o.name='Label_Leaf_'+str(i)
 o.scale=(.0025,.00055,.0055);o.rotation_euler.y=ang;o.data.materials.append(leafmat);smooth(o)
for o in list(models.objects):
 if o!=root:o.parent=root
# Review studio has no part in the game asset export.
platform=cyl('Review_Pedestal',(0,0,-.004),.090,.008,cream);link(platform,studio)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.009));floor=link(bpy.context.object,studio);floor.name='Studio_Floor';floor.data.materials.append(blush)
world=bpy.data.worlds.new('LL_Soap_World');world.use_nodes=True;world.node_tree.nodes.get('Background').inputs[0].default_value=(.85,.78,.68,1);world.node_tree.nodes.get('Background').inputs[1].default_value=.45;scene.world=world
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for name,loc,power,size in [('Key',(-.3,-.4,.55),2.5,.35),('Fill',(.4,-.1,.3),1.0,.25),('Rim',(.1,.3,.45),2.0,.25)]:
 d=bpy.data.lights.new('LL_'+name,'AREA');d.energy=power;d.shape='DISK';d.size=size;o=bpy.data.objects.new('LL_'+name,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.11))
for name,loc in [('Hero',(.28,-.55,.30)),('Front',(0,-.6,.24)),('Back',(-.32,.55,.31))]:
 d=bpy.data.cameras.new('Soap_'+name);d.type='ORTHO';d.ortho_scale=.31
 o=bpy.data.objects.new('Camera_'+name,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.105))
scene.camera=bpy.data.objects['Camera_Hero']
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1000;scene.render.resolution_y=1100;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.filepath=os.path.join(OUT,'soap-hero.png')
scene.view_settings.view_transform='Filmic';scene.view_settings.look='Medium High Contrast';scene.view_settings.exposure=0;scene.view_settings.gamma=1
# Show the asset, not the pre-existing user's scene, in the review workspace.
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_perspective='CAMERA'
# Export model only, with world-aligned base pivot. Studio remains editable .blend.
bpy.ops.object.select_all(action='DESELECT')
for o in models.objects:o.select_set(True)
bpy.context.view_layer.objects.active=body
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT,'soap-review-v01.blend'),copy=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,'soap-v01.glb'),export_format='GLB',use_selection=True,export_apply=True)
print('SOAP_REVIEW_READY',len(models.objects),'model objects; blend + model-only GLB saved to',OUT)
