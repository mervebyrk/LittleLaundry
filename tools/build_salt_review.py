import bpy, math, os, random
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/salt-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Salt_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Salt_Model_v01'); studio=bpy.data.collections.new('LL_Salt_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
 for x in list(o.users_collection): x.objects.unlink(o)
 c.objects.link(o); return o
def mat(n,c,r=.4,trans=0):
 m=bpy.data.materials.new('LL_Salt_'+n); m.diffuse_color=(*c,1); m.use_nodes=True; p=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r
 if 'Transmission Weight' in p.inputs:p.inputs['Transmission Weight'].default_value=trans
 if 'Transmission' in p.inputs:p.inputs['Transmission'].default_value=trans
 if trans: p.inputs['IOR'].default_value=1.46
 return m
glass=mat('Warm_Clear_Glass',(.88,.95,.89),.10,.88); wood=mat('Warm_Wood',(0.34,.13,.045),.38); salt=mat('Coarse_White_Salt',(.95,.96,.93),.55); paper=mat('Cream_Label',(.96,.86,.68),.65); ink=mat('Warm_Brown_Ink',(.22,.08,.025),.5); leaf=mat('Botanical_Leaves',(.22,.38,.16),.5); bg=mat('Peach_Backdrop',(.83,.67,.57),.8)
def smooth(o):
 for p in getattr(o.data,'polygons',[]):p.use_smooth=True
 return o
def bevel(o,w=.002):
 b=o.modifiers.new('Rounded edges','BEVEL');b.width=w;b.segments=4;o.data.use_auto_smooth=True;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL');return o
def uv(n,loc,sc,ma):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,location=loc);o=link(bpy.context.object);o.name=n;o.scale=sc;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(ma);return smooth(o)
def cyl(n,loc,r,d,ma):
 bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=r,depth=d,location=loc);o=link(bpy.context.object);o.name=n;o.data.materials.append(ma);smooth(o);return bevel(o,.0015)
def tor(n,loc,R,r,ma):
 bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=64,minor_segments=16,location=loc);o=link(bpy.context.object);o.name=n;o.data.materials.append(ma);return smooth(o)
# Honey-maple wood uses subtle procedural grain; it is not a stack of raised rings.
nt=wood.node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
coord=nt.nodes.new('ShaderNodeTexCoord');mapping=nt.nodes.new('ShaderNodeVectorMath');mapping.operation='MULTIPLY';mapping.inputs[1].default_value=(3,22,4);nt.links.new(coord.outputs['Generated'],mapping.inputs[0])
noise=nt.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=3.5;noise.inputs['Detail'].default_value=2;nt.links.new(mapping.outputs[0],noise.inputs['Vector'])
ramp=nt.nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.12;ramp.color_ramp.elements[0].color=(.30,.12,.035,1);ramp.color_ramp.elements[1].position=.88;ramp.color_ramp.elements[1].color=(.68,.39,.16,1)
nt.links.new(noise.outputs['Fac'],ramp.inputs[0]);nt.links.new(ramp.outputs['Color'],bs.inputs['Base Color'])
bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.08;bump.inputs['Distance'].default_value=.00025;nt.links.new(noise.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs[0],bs.inputs['Normal'])
# Broad opening and lid, as in the approved pastel salt-jar reference.
prof=[(.003,.052),(.005,.061),(.010,.068),(.019,.071),(.080,.071),(.096,.069),(.104,.065),(.114,.065)]
def radius_at(z):
 for (za,ra),(zb,rb) in zip(prof,prof[1:]):
  if za<=z<=zb:return ra+(rb-ra)*(z-za)/(zb-za)
 return prof[0][1] if z<prof[0][0] else prof[-1][1]
N=96;vs=[];fs=[]
for z,r in prof:
 for j in range(N):
  a=2*math.pi*j/N;vs.append((r*math.cos(a),r*.82*math.sin(a),z))
for i in range(len(prof)-1):
 for j in range(N):
  a=i*N+j;b=i*N+(j+1)%N;fs.append((a,b,b+N,a+N))
fs += [tuple(reversed(range(N))),tuple((len(prof)-1)*N+j for j in range(N))]
me=bpy.data.meshes.new('SaltJar_ProfileMesh');me.from_pydata(vs,[],fs);me.update();me.materials.append(glass);jar=bpy.data.objects.new('Salt_Jar_Thick_Clear_Glass',me);model.objects.link(jar);smooth(jar)
sub=jar.modifiers.new('Flowing rounded glass','SUBSURF');sub.levels=1;sub.render_levels=2
sol=jar.modifiers.new('Thick glass shell','SOLIDIFY');sol.thickness=.0025;sol.offset=-1
tor('Heavy_Glass_Base',(0,0,.007),.061,.003,glass).scale.y=.82
tor('Glass_Rim',(0,0,.113),.065,.002,glass).scale.y=.82
# Salt bulk plus separate, faceted coarse crystals. Shared mesh keeps the scene light.
bulk=cyl('Salt_Bulk',(0,0,.044),.062,.066,salt);bulk.scale.y=.82
bpy.ops.mesh.primitive_cube_add(size=1);template=link(bpy.context.object);template.name='SaltCrystalTemplate'
be=template.modifiers.new('Soft crystalline edges','BEVEL');be.width=.07;be.segments=1
bpy.context.view_layer.objects.active=template;bpy.ops.object.modifier_apply(modifier=be.name)
crystal_mesh=template.data;crystal_mesh.materials.append(salt);bpy.data.objects.remove(template,do_unlink=True)
random.seed(12)
for i in range(420):
 a=random.random()*2*math.pi;rr=.061*math.sqrt(random.random())
 z=.082+.010*(1-(rr/.061)**2)+random.uniform(-.003,.003)
 o=bpy.data.objects.new('Salt_Crystal_%03d'%i,crystal_mesh);model.objects.link(o);o.location=(rr*math.cos(a),rr*.82*math.sin(a),z)
 o.scale=(random.uniform(.003,.006),random.uniform(.003,.005),random.uniform(.003,.006));o.rotation_euler=(random.random()*3,random.random()*3,random.random()*3)
for i in range(100):
 a=random.random()*2*math.pi;r=.062;z=random.uniform(.019,.077)
 o=bpy.data.objects.new('Salt_Side_Crystal_%03d'%i,crystal_mesh);model.objects.link(o);o.location=(r*math.cos(a),r*.82*math.sin(a),z);o.scale=(.004,.004,.004);o.rotation_euler=(random.random(),random.random(),random.random())
lid=cyl('Honey_Wood_Rounded_Lid',(0,0,.124),.074,.022,wood);lid.scale.y=.86
# Make the wide lid's bevel softer than the generic cylinder edge.
next(m for m in lid.modifiers if m.type=='BEVEL').width=.005
cyl('Wood_Lid_Inset',(0,0,.113),.064,.009,wood).scale.y=.82
# wrap label conforming to jar front
rows=24;cols=64;z0=.028;z1=.089;v=[];f=[]
for q in range(rows+1):
 z=z0+(z1-z0)*q/rows;r=radius_at(z);dz=min(z-z0,z1-z);corner=.006
 half=.050 if dz>=corner else .050-corner+math.sqrt(max(0,corner**2-(corner-dz)**2))
 for j in range(cols+1):
  a=(-1+2*j/cols)*half/r;v.append((r*math.sin(a),-r*.82*math.cos(a)-.0006,z))
for q in range(rows):
 for j in range(cols):i=q*(cols+1)+j;f.append((i,i+1,i+cols+2,i+cols+1))
me=bpy.data.meshes.new('Salt_Label_WrapMesh');me.from_pydata(v,[],f);me.update();me.materials.append(paper);lab=bpy.data.objects.new('Cream_Wrap_Label_TUZ',me);model.objects.link(lab);sol=lab.modifiers.new('Label thickness','SOLIDIFY');sol.thickness=.00025
def fy(x,z,extra=.0015):
 r=radius_at(z);return -r*.82*math.sqrt(max(0,1-(x/r)**2))-extra
def text(n,body,z,size):
 bpy.ops.object.select_all(action='DESELECT')
 c=bpy.data.curves.new(n,'FONT');c.body=body;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.00003;c.resolution_u=10
 o=bpy.data.objects.new(n,c);model.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.convert(target='MESH');o=bpy.context.object
 for vv in o.data.vertices:
  x,y,d=vv.co;zz=z+y;r=radius_at(zz);xx=r*math.sin(x/r);vv.co=(xx,fy(xx,zz)-d,zz)
 o.data.materials.append(ink);return o
text('Salt_Label_Brand','Little Laundry',.078,.006);text('Salt_Label_Product','TUZ',.061,.014);text('Salt_Label_Subtitle','KRISTAL TUZ',.037,.0043)
# geometric botanical leaves
for i,(x,z,ang) in enumerate([(-.034,.053,-.7),(-.028,.049,.6),(.034,.053,.7),(.028,.049,-.6)]):
 o=uv('Label_Leaf_%02d'%i,(x,fy(x,z,.002),z),(.003,.0008,.006),leaf);o.rotation_euler[1]=ang
# A small spoon hangs vertically next to the jar, with a truly concave bowl.
sp=cyl('Wooden_Spoon_Handle',(.086,-.010,.113),.0035,.082,wood)
vs=[];fs=[];R=12;C=48
for ri in range(R+1):
 r=max(.001,ri/R)
 for j in range(C):
  a=2*math.pi*j/C;vs.append((.086+.014*r*math.cos(a),-.010+.005-.009*r*r,.052+.021*r*math.sin(a)))
for ri in range(R):
 for j in range(C):
  a=ri*C+j;b=ri*C+(j+1)%C;fs.append((a,b,b+C,a+C))
me=bpy.data.meshes.new('Concave_Wooden_Spoon_Bowl');me.from_pydata(vs,[],fs);me.update();me.materials.append(wood)
o=bpy.data.objects.new('Wooden_Spoon_Bowl',me);model.objects.link(o);smooth(o);sol=o.modifiers.new('Spoon bowl thickness','SOLIDIFY');sol.thickness=.0015
peg=cyl('Spoon_Lid_Peg',(.077,-.010,.129),.0025,.016,wood);peg.rotation_euler[1]=math.pi/2
loop=tor('Spoon_Hanging_Loop',(.085,-.010,.129),.005,.0012,paper)
for o in list(model.objects):
 if o != jar:o.parent=jar
# studio
cyl('Review_Pedestal',(0,0,-.002),.12,.01,paper);ped=bpy.context.object;link(ped,studio)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.007));floor=link(bpy.context.object,studio);floor.data.materials.append(bg)
w=bpy.data.worlds.new('Salt_Warm_World');w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.82,.75,.67,1);w.node_tree.nodes['Background'].inputs[1].default_value=.32;s.world=w
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.30,-.40,.45),3.2,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:d=bpy.data.lights.new('Salt_'+n,'AREA');d.energy=en;d.shape='DISK';d.size=size;o=bpy.data.objects.new('Salt_'+n,d);studio.objects.link(o);o.location=loc;aim(o,(.008,0,.078))
for n,loc,scale in [('Hero',(.24,-.49,.24),.29),('Front',(0,-.54,.19),.27),('Back',(-.28,.46,.23),.29)]:d=bpy.data.cameras.new('Salt_'+n);d.type='ORTHO';d.ortho_scale=scale;o=bpy.data.objects.new('Salt_Camera_'+n,d);studio.objects.link(o);o.location=loc;aim(o,(.008,0,.078))
s.camera=bpy.data.objects['Salt_Camera_Hero'];s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=True;s.cycles.max_bounces=8;s.render.threads_mode='FIXED';s.render.threads=4;s.render.resolution_x=1000;s.render.resolution_y=1100;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='Filmic';s.view_settings.look='Medium High Contrast';s.view_settings.exposure=0
s.render.filepath=OUT+'/salt-hero.png';bpy.ops.wm.save_as_mainfile(filepath=OUT+'/salt-review-v01.blend',copy=True);print('SALT_READY')
