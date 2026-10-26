import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/glycerin-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Glycerin_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Glycerin_Model_v01'); studio=bpy.data.collections.new('LL_Glycerin_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
    for q in list(o.users_collection): q.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.55):
    m=bpy.data.materials.new('LL_Glycerin_'+n); m.use_nodes=True; p=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
blue=mat('Blush_Peach_Satin_Bottle',(.86,.52,.48),.34); cream=mat('Cream_Label',(.98,.91,.73),.68); sage=mat('Soft_Sage_Dropper',(.48,.64,.49),.48); ink=mat('Botanical_Ink',(.18,.30,.20),.9); dark=mat('Brown_Ink',(.105,.070,.045),.9); bg=mat('Warm_Peach_Studio',(.84,.70,.61),.9)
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
o=bpy.data.objects.new('Rounded_Peach_Bottle',me); model.objects.link(o); me.materials.append(blue)
for poly in me.polygons: poly.use_smooth=True
cyl('Cream_Collar_Ring',.0365,.003,.134,cream,.001)
# Cream collar and attached soft-sage squeeze/dropper bulb.
# The neck is deliberately centered on the bottle axis so the closure reads as one object.
cyl('Cream_Collar',.036,.014,.140,cream,.002)
# Continuous molded rubber bulb, seated directly in the collar.
profile=[(0,.145),(.016,.145),(.018,.148),(.020,.153),(.022,.161),(.022,.175),(.020,.184),(.016,.191),(.009,.196),(0,.198)]
v=[]; f=[]; n=64
for rad,z in profile:
    for i in range(n):
        t=2*math.pi*i/n; v.append((rad*math.cos(t),rad*math.sin(t),z))
for j in range(len(profile)-1):
    for i in range(n):
        a=j*n+i; b=j*n+(i+1)%n; f.append((a,b,b+n,a+n))
me=bpy.data.meshes.new('Continuous_Squeeze_Bulb'); me.from_pydata(v,[],f); me.update(); me.materials.append(sage)
o=bpy.data.objects.new('Soft_Sage_Squeeze_Bulb',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
# Fine molded grip ring beneath the bulb.

for i in range(32):
    a=2*math.pi*i/32
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8,ring_count=6,location=(.0358*math.cos(a),.0358*math.sin(a),.140),scale=(.00055,.00055,.0045))
    o=link(bpy.context.object); o.name='Cap_Grip'; o.data.materials.append(cream)

# Rounded paper label, mapped to the cylindrical body.
r=.06035; halfwidth=.041; bottom=.020; top=.096; corner=.006
labelverts=[]; labelfaces=[]; cols=96; rows=64
for j in range(rows+1):
    z=bottom+(top-bottom)*j/rows
    dz=max(bottom+corner-z,z-(top-corner),0)
    width=halfwidth-corner+math.sqrt(max(0,corner*corner-dz*dz)) if dz>0 else halfwidth
    for i in range(cols+1):
        u=-width+2*width*i/cols; a=u/r
        labelverts.append((r*math.sin(a),-r*math.cos(a),z))
for j in range(rows):
    for i in range(cols):
        q=j*(cols+1)+i; labelfaces.append((q,q+1,q+cols+2,q+cols+1))
me=bpy.data.meshes.new('Rounded_Wrapped_Label_Mesh'); me.from_pydata(labelverts,[],labelfaces); me.update(); me.materials.append(cream)
lab=bpy.data.objects.new('Rounded_Cream_Paper_Label',me); model.objects.link(lab)
for poly in me.polygons: poly.use_smooth=True
sol=lab.modifiers.new('Paper thickness','SOLIDIFY'); sol.thickness=.00012
# Fine sage border follows both rounded corners and bottle curvature.
def mapped(u,z,rad=.06065):
    a=u/r; return (rad*math.sin(a),-rad*math.cos(a),z)
cu=bpy.data.curves.new('Rounded_Label_Border','CURVE'); cu.dimensions='3D'; cu.bevel_depth=.00022; cu.bevel_resolution=3
coords=[]; hw=.0375; lo=.0235; hi=.0925; cr=.005
for cx,cz,start in [(hw-cr,hi-cr,0),(-hw+cr,hi-cr,90),(-hw+cr,lo+cr,180),(hw-cr,lo+cr,270)]:
    for k in range(17):
        t=math.radians(start+90*k/16); coords.append((cx+cr*math.cos(t),cz+cr*math.sin(t)))
uv=coords; coords=[]
for i,p0 in enumerate(uv):
    p1=uv[(i+1)%len(uv)]
    for k in range(24):
        t=k/24; coords.append(mapped(p0[0]*(1-t)+p1[0]*t,p0[1]*(1-t)+p1[1]*t))
sp=cu.splines.new('POLY'); sp.points.add(len(coords)-1)
for p,co in zip(sp.points,coords): p.co=(*co,1)
sp.use_cyclic_u=True; ob=bpy.data.objects.new('Sage_Label_Outline',cu); model.objects.link(ob); cu.materials.append(ink)
# Measure proportional glyph advances before placing type tangent to the surface.
def width_of(body,size):
    data=bpy.data.curves.new('Measure','FONT'); data.body=body; data.size=size
    ob=bpy.data.objects.new('Measure',data); model.objects.link(ob); bpy.context.view_layer.update(); width=ob.dimensions.x
    bpy.data.objects.remove(ob,do_unlink=True); bpy.data.curves.remove(data); return width
def wrapped_type(name,body,z,size):
    total=width_of(body,size)
    for i,ch in enumerate(body):
        if ch==' ': continue
        previous=width_of(body[:i],size) if i else 0
        upto=width_of(body[:i+1],size); glyph=width_of(ch,size)
        u=upto-glyph/2-total/2
        a=u/r; co=mapped(u,z,.06085)
        bpy.ops.object.text_add(location=co,rotation=(math.pi/2,0,a)); o=link(bpy.context.object); o.name=name+'_'+str(i)
        o.data.body=ch; o.data.size=size; o.data.align_x='CENTER'; o.data.align_y='CENTER'; o.data.extrude=0; o.data.materials.append(dark)
wrapped_type('Brand','Little Laundry',.084,.0052)
wrapped_type('Product','GLISERIN',.0725,.0090)
wrapped_type('Subtitle','NEMLENDIRICI BAKIM',.030,.0032)
# A single unambiguous filled droplet, gently curved to hug the paper.
def bez(p0,p1,p2,p3,t): return tuple((1-t)**3*p0[i]+3*(1-t)**2*t*p1[i]+3*(1-t)*t*t*p2[i]+t**3*p3[i] for i in (0,1))
segments=[((0,.063),(.002,.058),(.012,.052),(.011,.046)),((.011,.046),(.010,.035),(-.010,.035),(-.011,.046)),((-.011,.046),(-.012,.052),(-.002,.058),(0,.063))]
outline=[bez(*seg,k/32) for seg in segments for k in range(32)]
v=[mapped(0,.048,.06095)]+[mapped(u,z,.06095) for u,z in outline]; f=[]
for i in range(len(outline)): f.append((0,i+1,(i+1)%len(outline)+1))
me=bpy.data.meshes.new('Clear_Droplet_Mesh'); me.from_pydata(v,[],f); me.update(); me.materials.append(ink)
o=bpy.data.objects.new('Clear_Sage_Droplet_Symbol',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
cyl('Review_Pedestal',.12,.01,-.005,cream,.002); link(bpy.context.object,studio); bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.011)); floor=link(bpy.context.object,studio); floor.data.materials.append(bg)
w=bpy.data.worlds.new('Glycerin_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.0,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
    d=bpy.data.lights.new('Glycerin_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('Glycerin_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
for n,loc,scale in [('Hero',(.24,-.48,.26),.29),('Front',(0,-.52,.22),.27)]:
    d=bpy.data.cameras.new('Glycerin_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('Glycerin_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.09))
s.camera=bpy.data.objects['Glycerin_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/glycerin-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/glycerin-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['Glycerin_Camera_Front']; s.render.filepath=OUT+'/glycerin-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('GLYCERIN_READY')
