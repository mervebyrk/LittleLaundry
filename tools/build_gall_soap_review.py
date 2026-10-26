"""Build one isolated, real Blender model for the gall soap visual review."""
import bpy, os, math
from mathutils import Vector

ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'; OUT=ROOT+'/assets/3d/reviews/gall-soap-v01'; os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes.new('LL_Gall_Soap_Review_v01'); bpy.context.window.scene=s; s.unit_settings.system='METRIC'
model=bpy.data.collections.new('LL_Gall_Soap_Model_v01'); studio=bpy.data.collections.new('LL_Gall_Soap_Studio_v01'); s.collection.children.link(model); s.collection.children.link(studio)
def link(o,c=model):
    for q in list(o.users_collection): q.objects.unlink(o)
    c.objects.link(o); return o
def mat(n,c,r=.55):
    m=bpy.data.materials.new('GallSoap_'+n); m.diffuse_color=(*c,1); m.use_nodes=True; p=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value=(*c,1); p.inputs['Roughness'].default_value=r; return m
sage=mat('Rounded_Sage_Olive_Soap',(.42,.52,.29),.48); paper=mat('Cream_Paper_Band',(.96,.87,.68),.68); ink=mat('Warm_Brown_Ink',(.18,.10,.055),.72); leaf=mat('Botanical_Leaf_Ink',(.20,.34,.13),.62); ground=mat('Warm_Peach_Ground',(.84,.70,.61),.9)
def box(n,loc,dims,ma,bev=.01,c=model):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=link(bpy.context.object,c); o.name=n; o.dimensions=dims; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma); b=o.modifiers.new('Soft rounded edges','BEVEL'); b.width=bev; b.segments=8; o.data.use_auto_smooth=True; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL'); return o
def text(n,body,loc,size,ma,extr=.00015):
    cu=bpy.data.curves.new(n,'FONT'); cu.body=body; cu.align_x='CENTER'; cu.align_y='CENTER'; cu.size=size; cu.extrude=extr; cu.resolution_u=12; o=bpy.data.objects.new(n,cu); model.objects.link(o); o.location=loc; o.rotation_euler=(math.pi/2,0,0); cu.materials.append(ma); return o
# Soft bar with a thin open-ended paper sleeve, not a solid block.
bar=box('Single_Rounded_Soap_Bar',(0,0,.050),(.156,.058,.100),sage,.013)
noise=sage.node_tree.nodes.new('ShaderNodeTexNoise'); noise.inputs['Scale'].default_value=240
bump=sage.node_tree.nodes.new('ShaderNodeBump'); bump.inputs['Strength'].default_value=.10; bump.inputs['Distance'].default_value=.00007
sage.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height']); sage.node_tree.links.new(bump.outputs['Normal'],next(n for n in sage.node_tree.nodes if n.type=='BSDF_PRINCIPLED').inputs['Normal'])
# Rounded yz perimeter follows the bevelled soap surface.
perimeter=[]; hy=.02925; lo=-.00025; hi=.10025; cr=.013
for cy,cz,start in [(hy-cr,hi-cr,0),(-hy+cr,hi-cr,90),(-hy+cr,lo+cr,180),(hy-cr,lo+cr,270)]:
    for k in range(17):
        a=math.radians(start+90*k/16); perimeter.append((cy+cr*math.cos(a),cz+cr*math.sin(a)))
verts=[(x,y,z) for x in (-.049,.049) for y,z in perimeter]; count=len(perimeter)
faces=[(i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count)]
me=bpy.data.meshes.new('Paper_Wrap_Surface'); me.from_pydata(verts,[],faces); me.update(); me.materials.append(paper)
o=bpy.data.objects.new('Thin_Continuous_Cream_Sleeve',me); model.objects.link(o)
for poly in me.polygons: poly.use_smooth=True
solid=o.modifiers.new('Paper thickness','SOLIDIFY'); solid.thickness=.00018
# Crisp type on the broad flat front of the sleeve.
text('Brand_Name','Little Laundry',(0,-.02965,.076),.0064,ink,0)
text('Product_Name','SAFRA SABUNU',(0,-.02965,.064),.0100,ink,0)
text('Descriptor','DOGAL TEMIZLIK',(0,-.02965,.022),.0042,ink,0)
# Delicate border stays inside the flat portion of the bar.
for x in (-.043,.043): box('Printed_Side_Rule',(x,-.0296,.050),(.0004,.00015,.064),leaf,.00006)
for z in (.018,.082): box('Printed_Horizontal_Rule',(0,-.0296,z),(.086,.00015,.0004),leaf,.00006)
# A single connected sprig with pointed leaves, clearly readable at icon size.
cu=bpy.data.curves.new('Botanical_Stem','CURVE'); cu.dimensions='3D'; cu.bevel_depth=.00045; cu.bevel_resolution=3
sp=cu.splines.new('BEZIER'); sp.bezier_points.add(2)
for p,co in zip(sp.bezier_points,[(-.011,-.0299,.031),(0,-.0299,.042),(.011,-.0299,.053)]):
    p.co=co; p.handle_left_type='AUTO'; p.handle_right_type='AUTO'
o=bpy.data.objects.new('Botanical_Stem',cu); model.objects.link(o); cu.materials.append(leaf)
def pointed_leaf(name,start,end,width):
    x,z=start; ex,ez=end; dx=ex-x; dz=ez-z; length=math.hypot(dx,dz); nx=-dz/length; nz=dx/length
    v=[]
    for i in range(33):
        t=i/32; off=width*math.sin(math.pi*t); v.append((x+dx*t+nx*off,-.0300,z+dz*t+nz*off))
    for i in range(31,0,-1):
        t=i/32; off=-width*math.sin(math.pi*t); v.append((x+dx*t+nx*off,-.0300,z+dz*t+nz*off))
    me=bpy.data.meshes.new(name); me.from_pydata(v,[],[tuple(range(len(v)))]); me.materials.append(leaf)
    ob=bpy.data.objects.new(name,me); model.objects.link(ob)
pointed_leaf('Left_Leaf',(-.004,.038),(-.019,.045),.0038)
pointed_leaf('Right_Leaf',(.001,.043),(.018,.042),.0038)
pointed_leaf('Tip_Leaf',(.006,.048),(.008,.057),.0027)
root=bpy.data.objects.new('Gall_Soap_Asset_Root',None); model.objects.link(root); root['asset_id']='gall_soap'; root['status']='visual_review_pending'; root['scope']='one_product_only'
for o in list(model.objects):
    if o!=root: o.parent=root
root.rotation_euler[2]=math.radians(-8)
# Warm review studio matching the approved product family.
bpy.ops.mesh.primitive_cylinder_add(vertices=128,radius=.12,depth=.01,location=(0,0,-.005)); o=link(bpy.context.object,studio); o.name='Review_Pedestal'; o.data.materials.append(paper); b=o.modifiers.new('Soft rim','BEVEL'); b.width=.002; b.segments=4; o.data.use_auto_smooth=True; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
bpy.ops.mesh.primitive_plane_add(size=2,location=(0,0,-.010)); floor=link(bpy.context.object,studio); floor.data.materials.append(ground)
w=bpy.data.worlds.new('Gall_Soap_Warm_World'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.84,.76,.68,1); w.node_tree.nodes['Background'].inputs[1].default_value=.32; s.world=w
def aim(o,p): o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,en,size in [('Key',(-.3,-.4,.45),3,.24),('Fill',(.34,-.22,.26),.7,.30),('Rim',(.12,.28,.40),2,.20)]:
 d=bpy.data.lights.new('GallSoap_'+n,'AREA'); d.energy=en; d.shape='DISK'; d.size=size; o=bpy.data.objects.new('GallSoap_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.05))
for n,loc,scale in [('Hero',(.27,-.48,.24),.27),('Front',(0,-.53,.20),.24)]:
 d=bpy.data.cameras.new('GallSoap_'+n); d.type='ORTHO'; d.ortho_scale=scale; o=bpy.data.objects.new('GallSoap_Camera_'+n,d); studio.objects.link(o); o.location=loc; aim(o,(0,0,.05))
s.camera=bpy.data.objects['GallSoap_Camera_Hero']; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.threads_mode='FIXED'; s.render.threads=4; s.render.resolution_x=1000; s.render.resolution_y=1100; s.render.resolution_percentage=100; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='Filmic'; s.view_settings.look='Medium High Contrast'; s.render.filepath=OUT+'/gall-soap-hero.png'
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/gall-soap-review-v01.blend',copy=True); bpy.ops.render.render(write_still=True,scene=s.name); s.camera=bpy.data.objects['GallSoap_Camera_Front']; s.render.filepath=OUT+'/gall-soap-front.png'; bpy.ops.render.render(write_still=True,scene=s.name); print('GALL_SOAP_READY')
