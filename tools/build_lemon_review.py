import bpy, math, os
from mathutils import Vector

ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/lemon-v01'; os.makedirs(OUT, exist_ok=True)
s=bpy.data.scenes.new('LL_Lemon_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Lemon_Model_v01'); studio=bpy.data.collections.new('LL_Lemon_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
    for q in list(o.users_collection): q.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.5):
    m=bpy.data.materials.new('LL_Lemon_'+n); m.diffuse_color=(*c,1); m.use_nodes=True; p=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
yellow=mat('Natural_Pastel_Yellow',(0.88,.68,.20),.62); rind=mat('Pale_Cream_Rind',(1.0,.90,.60),.58); pith=mat('Pith',(1.0,.96,.78),.75); pulp=mat('Buttery_Juicy_Wedges',(1.0,.78,.25),.42); sage=mat('Sage_Leaf',(.34,.52,.32),.7); stem=mat('Natural_Stem',(.30,.25,.13),.8); bg=mat('Warm_Peach_Studio',(.84,.70,.61),.9); pedestal=mat('Pedestal_Cream',(.98,.91,.73),.7)
def uv(name,loc,scale,ma,seg=64,rings=32):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, location=loc); o=link(bpy.context.object); o.name=name; o.scale=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma)
    for f in o.data.polygons:f.use_smooth=True
    return o
# Continuous whole fruit: pointed ends and a smooth, softly irregular peel.
v=[]; f=[]; rings=96; segments=96
for j in range(rings+1):
    t=math.pi*j/rings; taper=1-.30*math.cos(t)**4
    for i in range(segments):
        a=2*math.pi*i/segments; wobble=1+.012*math.sin(5*a+2*t)*math.sin(t)
        v.append((-.025+.057*math.cos(t),.009+.034*math.sin(t)*taper*math.cos(a)*wobble,.032+.032*math.sin(t)*taper*math.sin(a)*wobble))
for j in range(rings):
    for i in range(segments):
        a=j*segments+i; b=j*segments+(i+1)%segments; f.append((a,b,b+segments,a+segments))
me=bpy.data.meshes.new('Continuous_Lemon_Peel'); me.from_pydata(v,[],f); me.update(); me.materials.append(yellow)
o=bpy.data.objects.new('Whole_Lemon',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
noise=yellow.node_tree.nodes.new('ShaderNodeTexNoise'); noise.inputs['Scale'].default_value=380; noise.inputs['Detail'].default_value=2
bump=yellow.node_tree.nodes.new('ShaderNodeBump'); bump.inputs['Strength'].default_value=.20; bump.inputs['Distance'].default_value=.00022
yellow.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height']); yellow.node_tree.links.new(bump.outputs['Normal'],next(n for n in yellow.node_tree.nodes if n.type=='BSDF_PRINCIPLED').inputs['Normal'])
def tube(name,points,radius,material):
    cu=bpy.data.curves.new(name,'CURVE'); cu.dimensions='3D'; cu.bevel_depth=radius; cu.bevel_resolution=4
    sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(points)-1)
    for p,co in zip(sp.bezier_points,points): p.co=co; p.handle_left_type='AUTO'; p.handle_right_type='AUTO'
    ob=bpy.data.objects.new(name,cu); model.objects.link(ob); cu.materials.append(material)
tube('Attached_Short_Stem',[(.029,.009,.035),(.036,.010,.043),(.042,.011,.049)],.0014,stem)
# Pointed leaf, curved through its center and pinched at its attachment.
v=[]; f=[]; length=32; across=12
for j in range(length+1):
    t=j/length; width=.009*math.sin(math.pi*t)**.8
    for i in range(across+1):
        q=2*i/across-1
        v.append((.039+.038*t,.011+width*q,.047+.024*t+.004*math.sin(math.pi*t)-.003*q*q*math.sin(math.pi*t)))
for j in range(length):
    for i in range(across):
        a=j*(across+1)+i; f.append((a,a+1,a+across+2,a+across+1))
me=bpy.data.meshes.new('Pointed_Curved_Leaf'); me.from_pydata(v,[],f); me.update(); me.materials.append(sage)
o=bpy.data.objects.new('Attached_Sage_Leaf',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
solid=o.modifiers.new('Leaf thickness','SOLIDIFY'); solid.thickness=.00025
tube('Leaf_Center_Vein',[(.040,.011,.048),(.058,.011,.063),(.075,.011,.071)],.00025,rind)
# Grounded cut half with a yellow hemisphere, cream pith, and actual wedge sectors.
cx,cy=.053,-.035; radius=.027; cutz=.025
v=[]; f=[]; n=96; rows=40
for j in range(rows+1):
    t=math.pi/2*j/rows
    for i in range(n):
        a=2*math.pi*i/n; v.append((cx+radius*math.sin(t)*math.cos(a),cy+radius*math.sin(t)*math.sin(a),cutz-.025*math.cos(t)))
for j in range(rows):
    for i in range(n):
        a=j*n+i; b=j*n+(i+1)%n; f.append((a,b,b+n,a+n))
me=bpy.data.meshes.new('Half_Lemon_Peel'); me.from_pydata(v,[],f); me.update(); me.materials.append(yellow)
o=bpy.data.objects.new('Cut_Lemon_Half',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=.0265,depth=.0007,location=(cx,cy,cutz+.0001)); ob=link(bpy.context.object); ob.name='Cream_Pith_Cut_Surface'; ob.data.materials.append(pith)
for i in range(10):
    a0=2*math.pi*i/10+.025; a1=2*math.pi*(i+1)/10-.025
    v=[(cx+.002*math.cos((a0+a1)/2),cy+.002*math.sin((a0+a1)/2),cutz+.0008)]
    for j in range(17):
        a=a0+(a1-a0)*j/16; v.append((cx+.023*math.cos(a),cy+.023*math.sin(a),cutz+.0008))
    me=bpy.data.meshes.new('Juicy_Wedge'); me.from_pydata(v,[],[tuple(range(len(v)))]); me.update(); me.materials.append(pulp)
    ob=bpy.data.objects.new('Radial_Pulp_Wedge_%02d'%i,me); model.objects.link(ob)
    so=ob.modifiers.new('Juice segment thickness','SOLIDIFY'); so.thickness=.0005
    be=ob.modifiers.new('Soft segment edge','BEVEL'); be.width=.00025; be.segments=3
# studio base, backdrop, lights, cameras
bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=.12,depth=.01,location=(0,0,-.005)); link(bpy.context.object,studio).data.materials.append(pedestal)
bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.011)); link(bpy.context.object,studio).data.materials.append(bg)
w=bpy.data.worlds.new('Lemon_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
 d=bpy.data.lights.new('Lemon_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('Lemon_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.05))
for n,loc,scale in [('Hero',(.22,-.46,.29),.25),('Front',(0,-.52,.27),.23)]:
 d=bpy.data.cameras.new('Lemon_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('Lemon_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.035))
s.camera=bpy.data.objects['Lemon_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/lemon-hero.png'; bpy.ops.wm.save_as_mainfile(filepath=OUT+'/lemon-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['Lemon_Camera_Front']; s.render.filepath=OUT+'/lemon-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('LEMON_READY')
