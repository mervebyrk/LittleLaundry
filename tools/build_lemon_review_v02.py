"""Actual lemon review: shared 90 x 62 mm fruit profile and matching cut half."""
import bpy, bmesh, math, os, random
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'
OUT=ROOT+'/assets/3d/reviews/lemon-v02'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Lemon_Review_v02'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Lemon_Model_v02'); studio=bpy.data.collections.new('LL_Lemon_Studio_v02'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,col=model):
    for c in list(o.users_collection): c.objects.unlink(o)
    col.objects.link(o); return o
def material(name,color,rough=.5):
    m=bpy.data.materials.new(name); m.use_nodes=True; m.diffuse_color=(*color,1)
    p=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*color,1); p.inputs['Roughness'].default_value=rough
    return m,p
peel,ps=material('Natural_Lemon_Peel',(.85,.62,.025),.47)
pith,_=material('Cream_White_Pith',(.93,.88,.65),.66)
pulp,pp=material('Fresh_Lemon_Pulp',(.95,.68,.07),.30)
pp.inputs['Subsurface'].default_value=.12; pp.inputs['Subsurface Radius'].default_value=(.002,.001,.0005); pp.inputs['IOR'].default_value=1.36; pp.inputs['Clearcoat'].default_value=.08
membrane,_=material('Pale_Segment_Membrane',(.94,.85,.47),.5)
seedmat,_=material('Ivory_Seeds',(.77,.66,.39),.38)
leafmat,_=material('Natural_Green_Leaf',(.12,.26,.035),.45)
veinmat,_=material('Leaf_Vein',(.23,.35,.065),.65)
stemmat,_=material('Short_Woody_Stem',(.20,.14,.045),.8)
base,_=material('Cream_Pedestal',(.98,.91,.73),.7)
bg,_=material('Warm_Peach_Backdrop',(.84,.70,.61),.9)
# Use Generated coordinates explicitly: pore size is independent of fruit orientation.
n=peel.node_tree.nodes; l=peel.node_tree.links; tex=n.new('ShaderNodeTexCoord')
noise=n.new('ShaderNodeTexNoise'); noise.inputs['Scale'].default_value=4.5; noise.inputs['Detail'].default_value=3
l.new(tex.outputs['Generated'],noise.inputs['Vector'])
ramp=n.new('ShaderNodeValToRGB'); ramp.color_ramp.elements[0].position=.16; ramp.color_ramp.elements[0].color=(.54,.33,.008,1); ramp.color_ramp.elements[1].position=.85; ramp.color_ramp.elements[1].color=(.96,.75,.045,1)
l.new(noise.outputs['Fac'],ramp.inputs['Fac']); l.new(ramp.outputs['Color'],ps.inputs['Base Color'])
pores=n.new('ShaderNodeTexVoronoi'); pores.inputs['Scale'].default_value=95; pores.feature='F1'; l.new(tex.outputs['Generated'],pores.inputs['Vector'])
bump=n.new('ShaderNodeBump'); bump.inputs['Strength'].default_value=.34; bump.inputs['Distance'].default_value=.00032; bump.invert=True
l.new(pores.outputs['Distance'],bump.inputs['Height']); l.new(bump.outputs['Normal'],ps.inputs['Normal'])
# Fine cellular juice pattern, not a flat painted disk.
n=pulp.node_tree.nodes; l=pulp.node_tree.links
noise=n.new('ShaderNodeTexNoise'); noise.inputs['Scale'].default_value=32; noise.inputs['Detail'].default_value=3
ramp=n.new('ShaderNodeValToRGB'); ramp.color_ramp.elements[0].color=(.64,.42,.035,1); ramp.color_ramp.elements[1].color=(1,.86,.27,1)
l.new(noise.outputs['Fac'],ramp.inputs['Fac']); l.new(ramp.outputs['Color'],pp.inputs['Base Color'])
cell=n.new('ShaderNodeTexVoronoi'); cell.feature='DISTANCE_TO_EDGE'; cell.inputs['Scale'].default_value=30
bump=n.new('ShaderNodeBump'); bump.inputs['Strength'].default_value=.28; bump.inputs['Distance'].default_value=.00022; l.new(cell.outputs['Distance'],bump.inputs['Height']); l.new(bump.outputs['Normal'],pp.inputs['Normal'])
def mesh(name,v,f,ma,parent=None):
    me=bpy.data.meshes.new(name); me.from_pydata(v,[],f); me.update()
    bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
    ob=bpy.data.objects.new(name,me); model.objects.link(ob); me.materials.append(ma)
    for p in me.polygons: p.use_smooth=True
    if parent: ob.parent=parent
    return ob
def tube(name,points,r,ma,parent=None):
    cu=bpy.data.curves.new(name,'CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=3
    sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(points)-1)
    for p,co in zip(sp.bezier_points,points): p.co=co; p.handle_left_type='AUTO'; p.handle_right_type='AUTO'
    ob=bpy.data.objects.new(name,cu); model.objects.link(ob); cu.materials.append(ma)
    if parent: ob.parent=parent
    return ob
# Shared softly rounded end nipples, shoulders and equatorial diameter.
PROFILE=[(-1,0),(-.96,.13),(-.89,.20),(-.80,.43),(-.63,.74),(-.37,.95),(0,1),(.37,.95),(.63,.74),(.80,.43),(.89,.20),(.96,.13),(1,0)]
L=.090; R=.031
def radius(t):
    for i in range(len(PROFILE)-1):
        if PROFILE[i][0]<=t<=PROFILE[i+1][0]: break
    p0=PROFILE[max(0,i-1)][1]; p1=PROFILE[i][1]; p2=PROFILE[i+1][1]; p3=PROFILE[min(len(PROFILE)-1,i+2)][1]
    u=(t-PROFILE[i][0])/(PROFILE[i+1][0]-PROFILE[i][0])
    return R*max(0,.5*((2*p1)+(-p0+p2)*u+(2*p0-5*p1+4*p2-p3)*u*u+(-p0+3*p1-3*p2+p3)*u*u*u))
def fruit(name,low,high,parent=None):
    v=[]; f=[]; rows=144 if low<0 else 72; seg=128
    for j in range(rows+1):
        t=low+(high-low)*j/rows; rr=radius(t)
        for i in range(seg):
            a=2*math.pi*i/seg; wob=1+.007*math.sin(5*a+3*t)*(1-t*t)
            v.append((L/2*t,rr*math.cos(a)*wob,rr*math.sin(a)*wob))
    for j in range(rows):
        for i in range(seg):
            a=j*seg+i; b=j*seg+(i+1)%seg; f.append((a,b,b+seg,a+seg))
    return mesh(name,v,f,peel,parent)
whole=bpy.data.objects.new('Whole_Lemon_Root',None); model.objects.link(whole); whole.location=(-.035,.017,.0312)
fruit('Whole_Lemon_90x62mm',-1,1,whole)
half=bpy.data.objects.new('Matching_Half_Lemon_Root',None); model.objects.link(half); half.location=(.052,-.035,.0312); half.rotation_euler[2]=math.radians(107)
half['cut_diameter_m']=2*R; half['length_m']=L/2
fruit('Half_From_Same_Profile_45x62mm',0,1,half)
def ring(name,inner,outer,x,ma):
    v=[]; f=[]; count=128
    for rad in (inner,outer):
        for i in range(count):
            a=2*math.pi*i/count; v.append((x,rad*math.cos(a),rad*math.sin(a)))
    for i in range(count): f.append((i,(i+1)%count,(i+1)%count+count,i+count))
    return mesh(name,v,f,ma,half)
ring('Yellow_Rind_Cut_Edge',.0299,.031,-.00015,peel)
ring('Thin_White_Pith_Ring',0,.0299,-.00022,pith)
# Irregular radial wedges with modestly domed, juicy cut surfaces.
random.seed(18); count=10; bounds=[2*math.pi*i/count+random.uniform(-.035,.035) for i in range(count)]; bounds.append(bounds[0]+2*math.pi)
for i in range(count):
    a0=bounds[i]+.010; a1=bounds[i+1]-.010; v=[]; f=[]; nr=16; na=20
    for j in range(nr+1):
        t=j/nr; rad=.0015+(.0277-.0015)*t
        for k in range(na+1):
            q=k/na; a=a0+(a1-a0)*q+.008*math.sin(t*math.pi)
            x=-.00042-.00048*math.sin(math.pi*t)*math.sin(math.pi*q)
            v.append((x,rad*math.cos(a),rad*math.sin(a)))
    for j in range(nr):
        for k in range(na):
            a=j*(na+1)+k; f.append((a,a+1,a+na+2,a+na+1))
    mesh('Juicy_Segment_%02d'%i,v,f,pulp,half)
    a=bounds[i]
    tube('Fine_Radial_Membrane_%02d'%i,[(-.0005,.001*math.cos(a),.001*math.sin(a)),(-.00055,.015*math.cos(a+.008),.015*math.sin(a+.008)),(-.00035,.0283*math.cos(a),.0283*math.sin(a))],.00014,membrane,half)
# Tiny native vesicles catching highlights on the exposed pulp.
for i in range(180):
    j=i%count; a=random.uniform(bounds[j]+.035,bounds[j+1]-.035); rad=random.uniform(.005,.0255)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8,ring_count=6,location=(-.0009,rad*math.cos(a),rad*math.sin(a)))
    ob=link(bpy.context.object); ob.name='Juice_Vesicle'; ob.scale=(.00018,.00030,.00085); ob.rotation_euler[0]=a-math.pi/2; ob.data.materials.append(pulp); ob.parent=half
    for p in ob.data.polygons: p.use_smooth=True
for a,rad in [(1.1,.014),(3.6,.017)]:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=16,location=(-.0010,rad*math.cos(a),rad*math.sin(a)))
    ob=link(bpy.context.object); ob.name='Natural_Ivory_Seed'; ob.scale=(.0008,.0013,.0031); ob.rotation_euler[0]=a-math.pi/2; ob.data.materials.append(seedmat); ob.parent=half
    for p in ob.data.polygons: p.use_smooth=True
# Short stem and actual broad pointed leaf, attached at the lemon's nub.
tube('Short_Attached_Stem',[(-.043,0,.001),(-.047,.001,.004),(-.049,.002,.008)],.0012,stemmat,whole)
v=[]; f=[]; rows=40; cols=12
for j in range(rows+1):
    t=j/rows; width=.008*math.sin(math.pi*t)**.85
    for k in range(cols+1):
        q=2*k/cols-1
        v.append((-.048+.029*t,.002+width*q,.007+.022*t+.003*math.sin(math.pi*t)-.003*q*q*math.sin(math.pi*t)))
for j in range(rows):
    for k in range(cols):
        a=j*(cols+1)+k; f.append((a,a+1,a+cols+2,a+cols+1))
ob=mesh('Curved_Pointed_Leaf',v,f,leafmat,whole); sol=ob.modifiers.new('Thin leaf','SOLIDIFY'); sol.thickness=.00016
tube('Leaf_Center_Vein',[(-.048,.002,.0075),(-.0335,.002,.0215),(-.019,.002,.0293)],.00018,veinmat,whole)
# Warm studio; geometry is independent of the review setup.
bpy.ops.mesh.primitive_cylinder_add(vertices=128,radius=.12,depth=.01,location=(0,0,-.005)); ob=link(bpy.context.object,studio); ob.data.materials.append(base); ob.data.use_auto_smooth=True
be=ob.modifiers.new('Soft pedestal edge','BEVEL'); be.width=.002; be.segments=4; ob.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.010)); link(bpy.context.object,studio).data.materials.append(bg)
w=bpy.data.worlds.new('Lemon_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for name,loc,en,size in [('Key',(-.3,-.4,.45),3,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
    d=bpy.data.lights.new(name,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; ob=bpy.data.objects.new(name,d); studio.objects.link(ob); ob.location=loc; aim(ob,(0,0,.035))
for name,loc in [('Hero',(.20,-.46,.28)),('Front',(0,-.52,.25))]:
    d=bpy.data.cameras.new(name); d.type='ORTHO'; d.ortho_scale=.25; ob=bpy.data.objects.new('Lemon_Camera_'+name,d); studio.objects.link(ob); ob.location=loc; aim(ob,(0,0,.030))
s.camera=bpy.data.objects['Lemon_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=32; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4
s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'
s.render.filepath=OUT+'/lemon-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/lemon-review-v02.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name)
s.camera=bpy.data.objects['Lemon_Camera_Front']; s.render.filepath=OUT+'/lemon-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('LEMON_V02_READY')
