"""Create the pending room v01 review with native Blender geometry.

Run: Blender -b --factory-startup --python tools/build_laundry_room_review.py
"""
import bpy, os, math
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "3d", "reviews", "room-v01")
os.makedirs(OUT, exist_ok=True)
bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)

def mat(name, color, metallic=0.0, rough=.5):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    p=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"); p.inputs["Base Color"].default_value=(*color,1); p.inputs["Roughness"].default_value=rough; p.inputs["Metallic"].default_value=metallic
    return m
CREAM=mat("warm cream",(.91,.84,.70)); SAGE=mat("sage",(.42,.59,.48)); PEACH=mat("peach",(.91,.55,.42)); WOOD=mat("oak",(.48,.27,.12)); WHITE=mat("porcelain",(.96,.93,.84)); GLASS=mat("washer glass",(.12,.22,.24),.15,.18); WICKER=mat("woven basket",(.57,.37,.17)); TOWEL=mat("soft peach towel",(.85,.55,.47)); LEAF=mat("plant leaf",(.18,.38,.20)); SKY=mat("morning sky",(.60,.78,.79))
def cube(name, loc, scale, material, bevel=.03):
    bpy.ops.mesh.primitive_cube_add(location=loc); o=bpy.context.object; o.name=name; o.scale=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bevel: b=o.modifiers.new("soft edges","BEVEL"); b.width=bevel; b.segments=5
    o.data.use_auto_smooth=True; o.modifiers.new("Weighted normals","WEIGHTED_NORMAL"); o.data.materials.append(material); return o
def cyl(name, loc, radius, depth, material, rot=(math.pi/2,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=40,radius=radius,depth=depth,location=loc,rotation=rot); o=bpy.context.object; o.name=name; o.data.materials.append(material); b=o.modifiers.new("soft edges","BEVEL"); b.width=.018; b.segments=4; o.data.use_auto_smooth=True; o.modifiers.new("Weighted normals","WEIGHTED_NORMAL"); return o
def sphere(name, loc, scale, material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=loc); o=bpy.context.object; o.name=name; o.scale=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth=True
    return o

# 3 x 3m open-front room, with distinct washer and care/workfront stations.
cube("floor",(0,0,0),(1.5,1.5,.04),CREAM,.01); cube("back wall",(0,1.48,1.42),(1.5,.04,1.42),WHITE,.01); cube("left wall",(-1.48,0,1.42),(.04,1.5,1.42),CREAM,.01)
cube("sage washer",(-.72,1.12,.55),(.52,.34,.55),SAGE,.08); cyl("washer glass door",(-.72,.765,.55),.31,.035,GLASS); cyl("washer door rim",(-.72,.748,.55),.36,.025,WHITE); cyl("washer dial",(-.93,.74,.92),.045,.028,PEACH); cube("washer control panel",(-.55,.74,.92),(.12,.018,.055),WHITE,.01)
cube("wood work counter",(.62,1.08,.94),(.72,.38,.055),WOOD,.025); cube("counter cabinet",(.62,1.23,.48),(.66,.25,.43),CREAM,.04); cube("sink basin",(.93,.78,1.00),(.27,.22,.07),WHITE,.06); cyl("sink drain",(.93,.78,.99),.035,.012,GLASS,(0,0,0)); cube("faucet",(.93,1.03,1.20),(.025,.025,.22),WOOD,.01); cyl("faucet bend",(.93,.91,1.36),.055,.025,WOOD,(math.pi/2,0,0))
cube("floating shelf",(.56,1.34,1.75),(.75,.12,.04),WOOD,.02)
for i,color in enumerate((TOWEL,CREAM,SAGE)): cube("folded towel %d"%i,(.18+i*.24,1.20,1.84),(.10,.10,.045),color,.015)
cyl("woven laundry basket",(-.05,.62,.28),.30,.42,WICKER,(0,0,0)); cube("basket towel",(-.05,.62,.53),(.24,.20,.05),TOWEL,.04)
cube("window frame",(-.72,1.40,1.88),(.45,.025,.42),WOOD,.02); cube("morning sky",(-.72,1.365,1.88),(.39,.01,.35),SKY,.01); cube("window mullion",(-.72,1.345,1.88),(.018,.01,.36),WHITE,.005); cyl("plant pot",(1.15,.90,1.17),.12,.16,PEACH,(0,0,0))
for i in range(7):
    a=i*math.tau/7; sphere("sage leaf %d"%i,(1.15+math.cos(a)*.11,.90+math.sin(a)*.08,1.36),(.06,.035,.16),LEAF)
# Refinements: recessed door, real basin, curved tap and open woven basket.
for name in ['washer glass door','washer door rim','sink basin','sink drain','faucet','faucet bend','woven laundry basket','basket towel']:
    ob=bpy.data.objects.get(name)
    if ob: bpy.data.objects.remove(ob,do_unlink=True)
BRASS=mat('brushed warm brass',(.45,.30,.12),.72,.30)
DARK=mat('rubber seal',(.035,.055,.046),.0,.58)
OAK_LIGHT=mat('light honey oak',(.59,.39,.21),.0,.60)
FLOOR=mat('pale wood boards',(.69,.48,.29),.0,.64)
def tube(name,points,r,material):
    cu=bpy.data.curves.new(name,'CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=4
    sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(points)-1)
    for p,co in zip(sp.bezier_points,points): p.co=co; p.handle_left_type='AUTO'; p.handle_right_type='AUTO'
    ob=bpy.data.objects.new(name,cu); bpy.context.scene.collection.objects.link(ob); cu.materials.append(material); return ob
def torus(name,loc,major,minor,material,rotation=(math.pi/2,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=96,minor_segments=16,location=loc,major_radius=major,minor_radius=minor,rotation=rotation)
    ob=bpy.context.object; ob.name=name; ob.data.materials.append(material)
    for p in ob.data.polygons: p.use_smooth=True
    return ob
# Narrow floor seams and skirting give the room a believable scale.
for i in range(16):
    x=-1.40+i*.187
    cube('oak floor plank', (x,0,.052),(.092,1.46,.009),FLOOR,.003)
cube('back skirting',(0,1.405,.13),(1.45,.025,.065),OAK_LIGHT,.009)
cube('left skirting',(-1.405,0,.13),(.025,1.42,.065),OAK_LIGHT,.009)
# The pale ring is an annulus; the glass center remains visible.
torus('door cream rim',(-.72,.724,.55),.315,.039,WHITE)
torus('door inner seal',(-.72,.718,.55),.279,.012,DARK)
cyl('inset dark glass',(-.72,.742,.55),.275,.018,GLASS)
cyl('drum behind glass',(-.72,.760,.55),.235,.010,DARK)
tube('door pull',[(-.45,.688,.67),(-.415,.666,.60),(-.425,.670,.53)],.019,WHITE)
for x in (-.65,-.55,-.45): cyl('washer small setting',(x,.707,.92),.014,.012,BRASS)
# A real inset bowl with rounded inner walls.
basin=cube('hollow porcelain sink',(.96,.93,1.035),(.28,.23,.083),WHITE,.045)
cut=cube('sink cavity cutter',(.96,.93,1.081),(.235,.185,.087),WHITE,.060)
bpy.context.view_layer.objects.active=cut
bpy.ops.object.modifier_apply(modifier=cut.modifiers[0].name)
bpy.context.view_layer.objects.active=basin
bo=basin.modifiers.new('Actual sink recess','BOOLEAN'); bo.object=cut; bo.operation='DIFFERENCE'; bpy.ops.object.modifier_apply(modifier=bo.name); bpy.data.objects.remove(cut,do_unlink=True)
cyl('sink drain',(.96,.93,1.001),.027,.003,BRASS,(0,0,0))
tube('arched brass tap',[(.96,1.16,1.01),(.96,1.16,1.30),(.96,1.08,1.38),(.96,.96,1.33),(.96,.96,1.25)],.018,BRASS)
cyl('tap base',(.96,1.16,1.01),.045,.020,BRASS,(0,0,0))
# Distinct cabinet fronts and small wooden handles.
for x in (.30,.91):
    cube('sage cabinet front',(x,.960,.49),(.285,.025,.40),SAGE,.025)
    cube('cabinet handle',(x,.920,.77),(.08,.014,.012),BRASS,.008)
# Woven basket: open shell plus visible horizontal and vertical fibres.
bx,by=-.15,.38
for j in range(14):
    z=.13+j*.027; rr=.235+.028*j/13
    torus('basket horizontal weave',(bx,by,z),rr,.009,WICKER,(0,0,0))
for i in range(40):
    a=2*math.pi*i/40
    tube('basket upright fibre',[(bx+.235*math.cos(a),by+.235*math.sin(a),.125),(bx+.249*math.cos(a),by+.249*math.sin(a),.30),(bx+.264*math.cos(a),by+.264*math.sin(a),.488)],.0065,OAK_LIGHT)
torus('basket rolled rim',(bx,by,.491),.263,.016,WICKER,(0,0,0))
cyl('basket bottom',(bx,by,.126),.235,.018,WICKER,(0,0,0))
cube('folded linen in basket',(bx,by,.435),(.19,.17,.040),TOWEL,.033)
# A short folding ledge alongside the main care sink.
cube('care linen mat',(.37,.92,1.006),(.245,.23,.012),TOWEL,.015)
for i in range(3):
    cube('stacked folded linen',(.20,1.10,1.05+i*.054),(.15,.12,.024),CREAM if i%2 else TOWEL,.023)
# Shelf brackets, towel rail and an actual draped towel.
for x in (-.02,1.10): tube('shelf bracket',[(x,1.43,1.54),(x,1.14,1.70),(x,1.43,1.70)],.014,BRASS)
tube('towel rail',[(.06,.90,.75),(.06,.84,.75),(.48,.84,.75),(.48,.90,.75)],.012,BRASS)
cube('hanging sage towel',(.28,.826,.59),(.12,.012,.18),SAGE,.012)
# Window sill, additional horizontal mullion and a curtain to soften the corner.
cube('deep window sill',(-.72,1.28,1.45),(.50,.16,.028),OAK_LIGHT,.015)
cube('horizontal window mullion',(-.72,1.341,1.88),(.40,.012,.014),WHITE,.005)
for i in range(8):
    cube('soft curtain fold',(-1.17+i*.018,1.30,1.93),(.013,.025,.40),CREAM,.012)
# Replace blob leaves with pointed, slightly folded leaves.
for ob in list(bpy.data.objects):
    if ob.name.startswith('sage leaf'): bpy.data.objects.remove(ob,do_unlink=True)
for i in range(9):
    a=math.tau*i/9
    start=Vector((1.15,.90,1.24)); end=Vector((1.15+.18*math.cos(a),.90+.12*math.sin(a),1.49+.07*math.sin(i*1.9)))
    tube('plant stalk',[start,start.lerp(end,.6),end],.003,LEAF)
    side=Vector((-.040*math.sin(a),.040*math.cos(a),0)); middle=start.lerp(end,.65)
    verts=[start, middle+side, end, middle-side, middle+Vector((0,0,.018))]
    me=bpy.data.meshes.new('pointed leaf'); me.from_pydata(verts,[],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)]); me.materials.append(LEAF)
    ob=bpy.data.objects.new('pointed plant leaf',me); bpy.context.scene.collection.objects.link(ob)
# The already approved soap model stands at its real scale on the counter.
source=os.path.join(ROOT,'assets/3d/reviews/soap-v02/soap-review-v02.blend')
with bpy.data.libraries.load(source,link=False) as (data,loaded): loaded.collections=[n for n in data.collections if 'Model' in n]
for col in loaded.collections:
    bpy.context.scene.collection.children.link(col)
    pivot=bpy.data.objects.new('approved soap on counter',None); bpy.context.scene.collection.objects.link(pivot)
    for ob in list(col.objects):
        if ob.parent is None: ob.parent=pivot
    pivot.location=(.56,1.10,1.005)
# Ground contacts are measured against the floor-board surface z=.061.
for ob in bpy.context.scene.objects:
    if ob.name.startswith(('basket horizontal','basket upright','basket rolled','basket bottom','folded linen in basket')): ob.location.z-=.056
    if ob.name.startswith(('plant pot','plant stalk','pointed plant leaf')):
        ob.location.z-=.095; ob.location.x+=.05; ob.location.y+=.40
# Folding bench and drying pegs make all main workflow areas visible.
cube('folding bench top',(-.91,-.59,.66),(.43,.25,.040),OAK_LIGHT,.025)
for x in (-1.24,-.58):
    for y in (-.77,-.41):
        cube('bench leg',(x,y,.35),(.033,.033,.29),WOOD,.012)
cube('bench lower shelf',(-.91,-.59,.22),(.39,.21,.022),OAK_LIGHT,.012)
for i in range(3):
    cube('folded bench linen',(-.94,-.57,.73+i*.042),(.25,.15,.019),CREAM if i%2 else TOWEL,.017)
tube('wall drying peg rail',[(-1.36,-1.08,1.73),(-1.36,-.14,1.73)],.025,OAK_LIGHT)
for y in (-.96,-.67,-.37):
    tube('brass drying peg',[(-1.36,y,1.73),(-1.22,y,1.73),(-1.21,y,1.77)],.012,BRASS)
for y,material in [(-.96,CREAM),(-.37,TOWEL)]:
    cube('hanging drying linen',(-1.21,y,1.38),(.015,.11,.34),material,.015)
world=bpy.data.worlds.new("Warm world"); bpy.context.scene.world=world; world.use_nodes=True; world.node_tree.nodes["Background"].inputs["Color"].default_value=(.82,.75,.61,1); world.node_tree.nodes["Background"].inputs["Strength"].default_value=.22
def area(name,loc,energy,size,color,rot):
    bpy.ops.object.light_add(type="AREA",location=loc); l=bpy.context.object; l.name=name; l.data.energy=energy; l.data.shape="DISK"; l.data.size=size; l.data.color=color; l.rotation_euler=rot
area("morning window light",(-1.1,.1,2.5),220,2,(1,.78,.52),(math.radians(32),0,math.radians(-34))); area("soft fill",(1.2,-.4,2.1),120,2.2,(1,.88,.74),(math.radians(25),0,math.radians(145)))
def camera(name,loc,target,lens):
    bpy.ops.object.camera_add(location=loc); c=bpy.context.object; c.name=name; c.data.lens=lens; c.rotation_euler=(Vector(target)-c.location).to_track_quat('-Z','Y').to_euler(); return c
scene=bpy.context.scene; scene.render.engine="CYCLES"; scene.cycles.samples=24; scene.view_settings.exposure=-.5; scene.render.threads_mode="FIXED"; scene.render.threads=4; scene.cycles.use_denoising=True; scene.render.resolution_x=1100; scene.render.resolution_y=900; scene.render.resolution_percentage=100; scene.render.image_settings.file_format="PNG"; scene.view_settings.view_transform="Filmic"; scene.view_settings.look="Medium High Contrast"
main_camera=camera("main room camera",(3.9,-4.3,3.05),(0,.70,1.05),45)
care_camera=camera("care station camera",(2.8,-2.4,2.35),(.42,1.03,1.17),55)
scene.camera=main_camera
# Save first: no live artist scene is opened or modified by this factory-startup build.
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT,"room-review-v01.blend"),check_existing=False,copy=True)
scene.render.filepath=os.path.join(OUT,"room-main-v01.png"); bpy.ops.render.render(write_still=True)
scene.camera=care_camera; scene.render.filepath=os.path.join(OUT,"room-carestation-v01.png"); bpy.ops.render.render(write_still=True)
print("ROOM_REVIEW_RENDERED",OUT)
