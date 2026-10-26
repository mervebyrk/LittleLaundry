"""Creates ONLY a new isolated SOAP review scene, preserving every pre-existing scene/object."""
import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'
OUT=os.path.join(ROOT,'assets/3d/reviews/soap-v02'); os.makedirs(OUT,exist_ok=True)
scene=bpy.data.scenes.new('LL_Soap_Review_v02'); bpy.context.window.scene=scene
scene.unit_settings.system='METRIC'; scene.unit_settings.scale_length=1
models=bpy.data.collections.new('LL_Soap_Model_v02'); scene.collection.children.link(models)
studio=bpy.data.collections.new('LL_Soap_Studio_v02'); scene.collection.children.link(studio)
def link(o,col=models):
    for c in list(o.users_collection): c.objects.unlink(o)
    col.objects.link(o); return o
def mat(name,col,rough=.4,metal=0,trans=0):
    m=bpy.data.materials.new('LL_Soap_v02_'+name); m.use_nodes=True
    n=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED')
    n.inputs['Base Color'].default_value=(*col,1); n.inputs['Roughness'].default_value=rough; n.inputs['Metallic'].default_value=metal
    if 'Transmission' in n.inputs: n.inputs['Transmission'].default_value=trans
    elif 'Transmission Weight' in n.inputs: n.inputs['Transmission Weight'].default_value=trans
    if 'IOR' in n.inputs: n.inputs['IOR'].default_value=1.45
    m.diffuse_color=(*col,1); return m
glass=mat('Frosted_Sage_Glass',(0.47,0.66,0.36),.19,0,.72)
cream=mat('Warm_Cream_Ceramic',(0.96,0.83,0.62),.3)
paper=mat('Cream_Paper',(0.97,0.90,0.72),.62)
ink=mat('Warm_Brown_Ink',(0.20,0.095,0.04),.5)
leaf=mat('Leaf_Green',(0.19,0.34,0.16),.42)
dark=mat('Nozzle_Interior',(0.055,0.07,0.038),.45)
liquid=mat('Soft_Sage_Liquid',(0.40,.59,.27),.36,0,.08)
blush=mat('Peach_Backdrop',(0.84,0.68,0.58),.8)
def smooth(o):
    if hasattr(o.data,'polygons'):
      for p in o.data.polygons:p.use_smooth=True
    return o
def bevel(o,w,seg=4):
    x=o.modifiers.new('Soft edges','BEVEL');x.width=w;x.segments=seg
    o.data.use_auto_smooth=True;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL'); return o
def uv(name,loc,scale,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, location=loc)
    o=link(bpy.context.object);o.name=name;o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(material);smooth(o);return o
def cyl(name,loc,r,d,material,bevelw=.0015):
    bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=r,depth=d,location=loc)
    o=link(bpy.context.object);o.name=name;o.data.materials.append(material);smooth(o);bevel(o,bevelw);return o
def torus(name,loc,major,minor,material):
    bpy.ops.mesh.primitive_torus_add(major_radius=major,minor_radius=minor,major_segments=64,minor_segments=12,location=loc)
    o=link(bpy.context.object);o.name=name;o.data.materials.append(material);smooth(o);return o
def box(name,loc,dims,material,b=.003):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=link(bpy.context.object);o.name=name;o.dimensions=dims;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(material);bevel(o,b,5);return o
def curve(name,points,radius,material):
    c=bpy.data.curves.new(name,'CURVE');c.dimensions='3D';c.resolution_u=16;c.bevel_depth=radius;c.bevel_resolution=4
    s=c.splines.new('BEZIER');s.bezier_points.add(len(points)-1)
    for p,co in zip(s.bezier_points,points):p.co=co;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
    o=bpy.data.objects.new(name,c);models.objects.link(o);o.data.materials.append(material);return o
root=bpy.data.objects.new('LL_Soap_Review_v02_Root',None);models.objects.link(root);root['asset_id']='liquid_soap';root['status']='visual_review_pending';root['scope']='soap_only_v02'
# A broad apothecary-style vessel with a flat rounded foot and generous shoulder.
# Cross section is elliptical; the height-to-width ratio follows the approved jar.
profile=[(.001,.039),(.002,.049),(.004,.056),(.008,.061),(.016,.064),(.073,.064),(.088,.0625),(.101,.056),(.111,.045),(.119,.029),(.125,.020),(.132,.020)]
def radius_at(z):
 for (za,ra),(zb,rb) in zip(profile,profile[1:]):
  if za<=z<=zb:return ra+(rb-ra)*(z-za)/(zb-za)
 return profile[0][1] if z<profile[0][0] else profile[-1][1]
def vessel(name,points,material,yscale=.75):
 N=96;vs=[];fs=[]
 for z,r in points:
  for j in range(N):
   a=2*math.pi*j/N;vs.append((r*math.cos(a),r*yscale*math.sin(a),z))
 for i in range(len(points)-1):
  for j in range(N):
   a=i*N+j;b=i*N+(j+1)%N;fs.append((a,b,b+N,a+N))
 fs.extend([tuple(reversed(range(N))),tuple((len(points)-1)*N+j for j in range(N))])
 me=bpy.data.meshes.new(name+'_Mesh');me.from_pydata(vs,[],fs);me.update()
 o=bpy.data.objects.new(name,me);models.objects.link(o);me.materials.append(material);smooth(o)
 sub=o.modifiers.new('Flowing shoulder','SUBSURF');sub.levels=1;sub.render_levels=2
 return o
body=vessel('Soap_Bottle_Sculpted',profile,glass)
wall=body.modifiers.new('Thick glass wall','SOLIDIFY');wall.thickness=.0025;wall.offset=-1
vessel('Sage_Soap_Fill',[(.006,.038),(.008,.051),(.013,.058),(.020,.060),(.075,.060),(.088,.058),(.089,.001)],liquid)
# A subtle stable flat foot and an elegant raised glass neck/rim.
torus('Thick_Glass_Heel',(0,0,.006),.053,.0035,glass)
cyl('Bottle_Neck',(0,0,.116),.021,.026,glass,.0025)
torus('Glass_Neck_Rim',(0,0,.128),.021,.0022,glass)
# Cream pump: tiered collar, round stem, curved spout (not a flat bar).
cyl('Pump_Collar_Lower',(0,0,.130),.026,.008,cream,.002)
cyl('Pump_Collar_Upper',(0,0,.137),.022,.007,cream,.002)
cyl('Pump_Stem',(0,0,.151),.007,.024,cream,.002)
# domed ergonomic actuator
uv('Pump_Actuator_Dome',(-.005,0,.164),(.029,.018,.0065),cream)
curve('Pump_Curved_Spout',[(-.018,0,.164),(-.038,0,.165),(-.055,0,.161),(-.063,0,.151)],.0048,cream)
cyl('Nozzle_Opening',(-.063,0,.1498),.0026,.0008,dark,.0002)
# Curved label on the front (-Y) conforming to the squat elliptical body.
vs=[];fs=[];rows=28;cols=64;z0=.025;z1=.097
for row in range(rows+1):
 z=z0+(z1-z0)*row/rows;dz=min(z-z0,z1-z);corner=.007
 full=.052
 half=full if dz>=corner else full-corner+math.sqrt(max(0,corner**2-(corner-dz)**2))
 r=radius_at(z)
 for col in range(cols+1):
  u=(-1+2*col/cols)*half;a=u/r
  vs.append((r*math.sin(a),-r*.75*math.cos(a)-.00055,z))
for row in range(rows):
 for col in range(cols):
  i=row*(cols+1)+col;fs.append((i,i+1,i+cols+2,i+cols+1))
me=bpy.data.meshes.new('Soap_v02_WrappedLabelMesh');me.from_pydata(vs,[],fs);me.update();me.materials.append(paper)
label=bpy.data.objects.new('Cream_Wrapped_Paper_Label',me);models.objects.link(label);sol=label.modifiers.new('Paper thickness','SOLIDIFY');sol.thickness=.00022
# Wrap printed letter geometry on the vessel; no floating text or tiny variable-font artifacts.
def front_y(x,z,extra=.001):
 r=radius_at(z);return -r*.75*math.sqrt(max(0,1-(x/r)**2))-extra
def text(name,body,z,size):
 c=bpy.data.curves.new(name,'FONT');c.body=body;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.00002;c.resolution_u=10
 o=bpy.data.objects.new(name,c);models.objects.link(o)
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
 bpy.ops.object.convert(target='MESH');o=bpy.context.object
 for v in o.data.vertices:
  x,y,d=v.co;zz=z+y;r=radius_at(zz);xx=r*math.sin(x/r)
  v.co=(xx,front_y(xx,zz,.001)-d,zz)
 o.data.materials.append(ink);return o
text('Label_Brand','Little Laundry',.085,.006)
text('Label_Product','SIVI SABUN',.073,.009)
text('Label_Small','BOTANIK BAKIM',.034,.0043)
curve('Botanical_Stem',[(x,front_y(x,z,.0014),z) for x,z in [(-.012,.042),(-.003,.052),(.008,.063)]],.00055,leaf)
for i,(x,z,a) in enumerate([(-.010,.048,-.65),(-.001,.054,.55),(.005,.060,-.55)]):
 o=uv('Label_Leaf_%02d'%i,(x,front_y(x,z,.0018),z),(.0034,.00065,.006),leaf);o.rotation_euler[1]=a
for o in list(models.objects):
 if o!=root:o.parent=root
# Neutral warm review studio, excluded from eventual game scope.
ped=cyl('Review_Pedestal',(0,0,-.004),.102,.010,cream,.003);link(ped,studio)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.009));floor=link(bpy.context.object,studio);floor.name='Warm_Studio_Floor';floor.data.materials.append(blush)
world=bpy.data.worlds.new('LL_Soap_v02_World');world.use_nodes=True;bg=world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(0.82,.75,.67,1);bg.inputs[1].default_value=.32;scene.world=world
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for name,loc,pow,size in [('Key',(-.30,-.40,.45),3.2,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2.0,.20)]:
 d=bpy.data.lights.new('LL_v02_'+name,'AREA');d.energy=pow;d.shape='DISK';d.size=size;o=bpy.data.objects.new('LL_v02_'+name,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.08))
for name,loc,scale in [('Hero',(.27,-.48,.25),.285),('Front',(0,-.53,.20),.265),('Back',(-.29,.45,.24),.285)]:
 d=bpy.data.cameras.new('Soap_v02_'+name);d.type='ORTHO';d.ortho_scale=scale;o=bpy.data.objects.new('Camera_v02_'+name,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.085))
scene.camera=bpy.data.objects['Camera_v02_Hero'];scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True;scene.render.threads_mode='FIXED';scene.render.threads=4
scene.render.resolution_x=1000;scene.render.resolution_y=1100;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG'
scene.view_settings.view_transform='Filmic';scene.view_settings.look='Medium High Contrast';scene.view_settings.exposure=0
scene.render.filepath=os.path.join(OUT,'soap-hero.png')
# Copy save: live user document, original Scene and v01 remain intact.
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT,'soap-review-v02.blend'),copy=True)
print('SOAP_V02_READY',len(models.objects),OUT)
