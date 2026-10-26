import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/oxygen-bleach-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Oxygen_Bleach_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Oxygen_Bleach_Model_v01'); studio=bpy.data.collections.new('LL_Oxygen_Bleach_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
    for q in list(o.users_collection): q.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.55):
    m=bpy.data.materials.new('LL_Oxygen_Bleach_'+n); m.use_nodes=True; p=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
blue=mat('Warm_Cream_Canister',(.94,.84,.68),.42); cream=mat('Clear_Cream_Label',(.98,.91,.73),.68); sage=mat('Powder_Blue_Lid',(.55,.70,.82),.42); ink=mat('Sage_Typography',(.22,.32,.25),.9); dark=mat('Dark_Typography',(.12,.10,.08),.9); bg=mat('Warm_Peach_Studio',(.84,.70,.61),.9)
def cyl(n,r,d,z,ma,bev=.003):
    bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=r,depth=d,location=(0,0,z)); o=link(bpy.context.object); o.name=n; o.data.materials.append(ma); o.data.use_auto_smooth=True; b=o.modifiers.new('Rounded edge','BEVEL'); b.width=bev; b.segments=5; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL'); return o
# Continuous rounded base, curved shoulder and neck: one closed mesh.
profile=[(0,0),(.049,0),(.054,.001),(.058,.004),(.060,.009),(.060,.115),(.0598,.119),(.059,.122),(.058,.124),(.058,.129),(0,.129)]
verts=[]; faces=[]; count=96
for rad,z in profile:
    for i in range(count):
        a=2*math.pi*i/count; verts.append((rad*math.cos(a),rad*math.sin(a),z))
for j in range(len(profile)-1):
    for i in range(count):
        a=j*count+i; b=j*count+(i+1)%count; faces.append((a,b,b+count,a+count))
me=bpy.data.meshes.new('Rounded_Wide_Canister_Mesh'); me.from_pydata(verts,[],faces); me.update()
o=bpy.data.objects.new('Warm_Cream_Powder_Canister',me); model.objects.link(o); me.materials.append(blue)
for poly in me.polygons: poly.use_smooth=True
cyl('Powder_Blue_Screw_Lid',.064,.027,.137,sage,.003)
cyl('Lid_Seam_Ring',.0645,.003,.125,sage,.001)
# Fine embossed grip bars on the screw cap.
for i in range(32):
    a=2*math.pi*i/32
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8,ring_count=6,location=(.0638*math.cos(a),.0638*math.sin(a),.137),scale=(.00055,.00055,.008))
    o=link(bpy.context.object); o.name='Lid_Grip'; o.data.materials.append(sage)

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
wrapped_type('Product','OKSIJENLI',.073,.0080)
wrapped_type('Subtitle','AGARTICI',.061,.0080)
# Single recognizable four-point sparkle, separated from both title lines.
outline=[]; cx=0; cz=.043; radius=.011
# Concave quadrants connect sharp tips with smooth inward-curving edges.
tips=[(0,radius),(radius,0),(0,-radius),(-radius,0)]
for i,p0 in enumerate(tips):
    p3=tips[(i+1)%4]; p1=(p0[0]*.18,p0[1]*.18); p2=(p3[0]*.18,p3[1]*.18)
    for k in range(24):
        t=k/24
        u=(1-t)**3*p0[0]+3*(1-t)**2*t*p1[0]+3*(1-t)*t*t*p2[0]+t**3*p3[0]
        z=(1-t)**3*p0[1]+3*(1-t)**2*t*p1[1]+3*(1-t)*t*t*p2[1]+t**3*p3[1]
        outline.append((u,z+cz))
v=[mapped(0,cz,.06095)]+[mapped(u,z,.06095) for u,z in outline]
f=[(0,(i+1)%len(outline)+1,i+1) for i in range(len(outline))]
me=bpy.data.meshes.new('Four_Point_Sparkle_Mesh'); me.from_pydata(v,[],f); me.update(); me.materials.append(ink)
o=bpy.data.objects.new('Clear_Four_Point_Sparkle',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
cyl('Review_Pedestal',.12,.01,-.005,cream,.002); link(bpy.context.object,studio); bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.011)); floor=link(bpy.context.object,studio); floor.data.materials.append(bg)
w=bpy.data.worlds.new('Oxygen_Bleach_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3.0,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
    d=bpy.data.lights.new('Oxygen_Bleach_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('Oxygen_Bleach_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
for n,loc,scale in [('Hero',(.24,-.48,.24),.27),('Front',(0,-.52,.20),.24)]:
    d=bpy.data.cameras.new('Oxygen_Bleach_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('Oxygen_Bleach_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.07))
s.camera=bpy.data.objects['Oxygen_Bleach_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/oxygen-bleach-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/oxygen-bleach-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['Oxygen_Bleach_Camera_Front']; s.render.filepath=OUT+'/oxygen-bleach-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('OXYGEN_BLEACH_READY')
