import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/vinegar-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Vinegar_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Vinegar_Model_v01'); studio=bpy.data.collections.new('LL_Vinegar_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
 for x in list(o.users_collection): x.objects.unlink(o)
 c.objects.link(o); return o
def mat(n,c,r=.45,trans=0):
 m=bpy.data.materials.new('LL_Vinegar_'+n); m.use_nodes=True; p=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=r
 if 'Transmission Weight' in p.inputs:p.inputs['Transmission Weight'].default_value=trans
 if 'Transmission' in p.inputs:p.inputs['Transmission'].default_value=trans
 if trans:p.inputs['IOR'].default_value=1.46
 return m
glass=mat('Amber_Glass',(.76,.50,.19),.14,.82); liquid=mat('Warm_Gold_Vinegar',(.74,.43,.12),.26,.40); wood=mat('Rounded_Wood_Cork',(.42,.20,.07),.42); paper=mat('Cream_Label',(.96,.84,.62),.62); ink=mat('Warm_Brown_Ink',(.25,.08,.025),.45); applemat=mat('Apple_Terracotta',(.64,.23,.10),.5);leaf=mat('Apple_Leaf',(.20,.38,.12),.45); bg=mat('Peach_Backdrop',(.83,.67,.57),.8)
def smooth(o):
 for p in getattr(o.data,'polygons',[]):p.use_smooth=True
 return o
def bevel(o,w=.002): o.data.use_auto_smooth=True; b=o.modifiers.new('Rounded edges','BEVEL');b.width=w;b.segments=4;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL');return o
def cyl(n,loc,r,d,ma): bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=r,depth=d,location=loc);o=link(bpy.context.object);o.name=n;o.data.materials.append(ma);smooth(o);return bevel(o)
def lathe(n,prof,ma,ys=.78):
 N=96;v=[];f=[]
 for z,r in prof:
  for j in range(N): a=2*math.pi*j/N;v.append((r*math.cos(a),r*ys*math.sin(a),z))
 for i in range(len(prof)-1):
  for j in range(N):a=i*N+j;b=i*N+(j+1)%N;f.append((a,b,b+N,a+N))
 f += [tuple(reversed(range(N))),tuple((len(prof)-1)*N+j for j in range(N))];me=bpy.data.meshes.new(n+'_Mesh');me.from_pydata(v,[],f);me.update();me.materials.append(ma);o=bpy.data.objects.new(n,me);model.objects.link(o);smooth(o);return o
prof=[(.002,.048),(.006,.061),(.014,.070),(.030,.074),(.070,.073),(.092,.070),(.108,.062),(.119,.050),(.125,.032),(.145,.026)]
body=lathe('Vinegar_Bottle_Squat_Amber',prof,glass); sol=body.modifiers.new('Thick glass shell','SOLIDIFY');sol.thickness=.0025;sol.offset=-1; sub=body.modifiers.new('Soft flowing body','SUBSURF');sub.levels=1;sub.render_levels=2
lathe('Warm_Gold_Vinegar_Fill',[(.008,.045),(.013,.058),(.025,.067),(.070,.068),(.090,.064),(.101,.056)],liquid)
bpy.ops.mesh.primitive_torus_add(major_radius=.059,minor_radius=.003,major_segments=64,minor_segments=12,location=(0,0,.006));heel=link(bpy.context.object);heel.name='Thick_Amber_Glass_Heel';heel.scale.y=.78;heel.data.materials.append(glass);smooth(heel)
cyl('Neck_Glass',(0,0,.137),.027,.027,glass)
cyl('Wood_Cork',(0,0,.153),.030,.026,wood)
cap=cyl('Cork_Raised_Lip',(0,0,.168),.034,.007,wood)
next(m for m in cap.modifiers if m.type=='BEVEL').width=.003
# procedural cork grain
nt=wood.node_tree;bs=next(x for x in nt.nodes if x.type=='BSDF_PRINCIPLED');noise=nt.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=18;noise.inputs['Detail'].default_value=3;ramp=nt.nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].color=(.20,.07,.02,1);ramp.color_ramp.elements[1].color=(.67,.38,.14,1);nt.links.new(noise.outputs['Fac'],ramp.inputs[0]);nt.links.new(ramp.outputs['Color'],bs.inputs['Base Color'])
# closed curved D handle with joined sockets
curve=bpy.data.curves.new('Closed_Curved_D_Handle','CURVE');curve.dimensions='3D';curve.bevel_depth=.006;curve.bevel_resolution=5;sp=curve.splines.new('BEZIER');pts=[(.027,.006,.139),(.060,.006,.152),(.096,.006,.140),(.108,.006,.113),(.094,.006,.087),(.068,.006,.076)];sp.bezier_points.add(len(pts)-1)
for p,co in zip(sp.bezier_points,pts):p.co=co;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
handle=bpy.data.objects.new('Closed_Curved_D_Handle',curve);model.objects.link(handle);curve.materials.append(glass)
curve.use_fill_caps=True
# Handle ends are embedded in the vessel; avoid disconnected decorative sockets.
# conforming label and wrapped mesh text
rows=28;cols=64;z0=.030;z1=.105;v=[];f=[]
def rad(z):
 for (a,x),(b,y) in zip(prof,prof[1:]):
  if a<=z<=b:return x+(y-x)*(z-a)/(b-a)
 return prof[0][1] if z<prof[0][0] else prof[-1][1]
for q in range(rows+1):
 z=z0+(z1-z0)*q/rows;r=rad(z);half=.054 if min(z-z0,z1-z)>=.007 else .054-.007+math.sqrt(max(0,.007**2-(.007-min(z-z0,z1-z))**2))
 for j in range(cols+1):a=(-1+2*j/cols)*half/r;v.append((r*math.sin(a),-r*.78*math.cos(a)-.0007,z))
for q in range(rows):
 for j in range(cols):i=q*(cols+1)+j;f.append((i,i+1,i+cols+2,i+cols+1))
me=bpy.data.meshes.new('Cream_Label_WrapMesh');me.from_pydata(v,[],f);me.materials.append(paper);lab=bpy.data.objects.new('Cream_Label_SIRKE',me);model.objects.link(lab);so=lab.modifiers.new('Label thickness','SOLIDIFY');so.thickness=.00025
def fy(x,z):r=rad(z);return -r*.78*math.sqrt(max(0,1-(x/r)**2))-.0015
def text(n,body,z,size):
 bpy.ops.object.select_all(action='DESELECT')
 c=bpy.data.curves.new(n,'FONT');c.body=body;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.00003;o=bpy.data.objects.new(n,c);model.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.convert(target='MESH');o=bpy.context.object
 for q in o.data.vertices:x,y,d=q.co;zz=z+y;r=rad(zz);xx=r*math.sin(x/r);q.co=(xx,fy(xx,zz)-d,zz)
 o.data.materials.append(ink)
text('Label_Brand','Little Laundry',.091,.006);text('Label_Product','SIRKE',.074,.014);text('Label_Subtitle','ELMA SIRKESI',.039,.0044)
# A small sculpted apple emblem, kept clear of the product lettering.
for x in [-.0025,.0025]:
 bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=(x,fy(x,.052)-.0008,.052),scale=(.0055,.0015,.0065))
 o=link(bpy.context.object);o.name='Apple_Emblem_Lobe';o.data.materials.append(applemat);smooth(o)
stem=cyl('Apple_Stem',(0,fy(0,.060)-.001,.060),.00065,.004,ink)
bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=10,location=(.006,fy(.006,.061)-.001,.061),scale=(.004,.0007,.002))
o=link(bpy.context.object);o.name='Apple_Leaf';o.rotation_euler[1]=-.45;o.data.materials.append(leaf);smooth(o)
# studio
cyl('Review_Pedestal',(0,0,-.002),.12,.01,paper);link(bpy.context.object,studio);bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.007));floor=link(bpy.context.object,studio);floor.data.materials.append(bg)
w=bpy.data.worlds.new('Vinegar_Warm_World');w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.82,.75,.67,1);w.node_tree.nodes['Background'].inputs[1].default_value=.32;s.world=w
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.2,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:d=bpy.data.lights.new('Vinegar_'+n,'AREA');d.energy=en;d.shape='DISK';d.size=size;o=bpy.data.objects.new('Vinegar_'+n,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.08))
for n,loc,scale in [('Hero',(.27,-.49,.25),.30),('Front',(0,-.54,.20),.28)]:d=bpy.data.cameras.new('Vinegar_'+n);d.type='ORTHO';d.ortho_scale=scale;o=bpy.data.objects.new('Vinegar_Camera_'+n,d);studio.objects.link(o);o.location=loc;aim(o,(0,0,.085))
s.camera=bpy.data.objects['Vinegar_Camera_Hero'];s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=True;s.render.threads_mode='FIXED';s.render.threads=4;s.render.resolution_x=1000;s.render.resolution_y=1100;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='Filmic';s.view_settings.look='Medium High Contrast';s.view_settings.exposure=0;s.render.filepath=OUT+'/vinegar-hero.png';bpy.ops.wm.save_as_mainfile(filepath=OUT+'/vinegar-review-v01.blend',copy=True);print('VINEGAR_READY')
