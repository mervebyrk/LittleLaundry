"""Original warm-pastel station geometry and transparent Cycles/CPU renders.
Run: Blender -b --factory-startup --python tools/build_station_assets.py
The empty working surfaces allow the game to place its real garments on top.
"""
import bpy, math, os, json
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT=os.path.join(ROOT,'assets/art/stations'); os.makedirs(OUT,exist_ok=True)
SOURCE=os.path.join(ROOT,'assets/3d/reviews/stations-v07');os.makedirs(SOURCE,exist_ok=True)
open(os.path.join(SOURCE,'.gdignore'),'w').close()
layouts={}
def mat(name,col,metal=0,rough=.42):
 m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*col,1);p.inputs['Roughness'].default_value=rough;p.inputs['Metallic'].default_value=metal
 return m
cream=mat('Porcelain cream',(.82,.73,.57));sage=mat('Sage enamel',(.28,.44,.34),.15);wood=mat('Warm ash',(.51,.30,.16));edge=mat('Light ash',(.68,.47,.28));dark=mat('Smoked blue glass',(.035,.075,.075),.25,.18);brass=mat('Brushed brass',(.58,.39,.16),.65,.29);linen=mat('Oat linen',(.86,.80,.68),0,.82);ink=mat('Display',(.022,.045,.04),0,.3);led=mat('Soft display mint',(.48,.77,.57),0,.35)
def box(name,loc,dim,material,bevel=.04):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=name;o.dimensions=dim;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(material)
 b=o.modifiers.new('Soft manufactured edges','BEVEL');b.width=bevel;b.segments=5;o.data.use_auto_smooth=True if hasattr(o.data,'use_auto_smooth') else False;o.modifiers.new('Weighted surface normals','WEIGHTED_NORMAL');return o
def cyl(name,loc,r,depth,material):
 bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=r,depth=depth,location=loc,rotation=(math.pi/2,0,0));o=bpy.context.object;o.name=name;o.data.materials.append(material)
 b=o.modifiers.new('Rounded rim','BEVEL');b.width=.012;b.segments=3
 for p in o.data.polygons:p.use_smooth=True
 return o
def torus(name,loc,r,minor,material):
 bpy.ops.mesh.primitive_torus_add(major_segments=96,minor_segments=16,location=loc,major_radius=r,minor_radius=minor,rotation=(math.pi/2,0,0));o=bpy.context.object;o.name=name;o.data.materials.append(material)
 for p in o.data.polygons:p.use_smooth=True
 return o
def rail(name,points,r,material):
 c=bpy.data.curves.new(name,'CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=5;s=c.splines.new('POLY');s.points.add(len(points)-1)
 for p,co in zip(s.points,points):p.co=(*co,1)
 o=bpy.data.objects.new(name,c);bpy.context.collection.objects.link(o);c.materials.append(material);return o
def reset():
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def camera(loc,target,scale):
 bpy.ops.object.camera_add(location=loc);o=bpy.context.object;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();o.data.type='ORTHO';o.data.ortho_scale=scale;bpy.context.scene.camera=o
 return o
def render(name,loc,target,scale,points=None):
 scene=bpy.context.scene;camera(loc,target,scale);scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=32;scene.cycles.use_denoising=True
 scene.render.resolution_x=1000;scene.render.resolution_y=1000;scene.render.resolution_percentage=100;scene.render.film_transparent=True;scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGBA'
 scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.78,.81,.78,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.45
 for pos,power,size in [((-3,-4,6),550,4),((4,-1,4),350,3),((0,3,5),450,3)]:
  bpy.ops.object.light_add(type='AREA',location=pos);l=bpy.context.object;l.data.energy=power;l.data.shape='DISK';l.data.size=size;l.rotation_euler=(Vector(target)-l.location).to_track_quat('-Z','Y').to_euler()
 scene.view_settings.view_transform='Filmic';scene.render.filepath=os.path.join(OUT,name+'_render_v07.png')
 if points:
  scene.view_layers.update() if hasattr(scene.view_layers,'update') else None
  bpy.context.view_layer.update();projected=[]
  for point in points:
   v=world_to_camera_view(scene,scene.camera,Vector(point));projected.append([round(v.x,5),round(1-v.y,5)])
  layouts[name]=projected
 bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE,name+'_v07.blend'))
 bpy.ops.render.render(write_still=True)
reset()
box('Rounded washer body',(0,0,1.15),(1.85,1.15,2.15),cream,.13)
box('Sage control fascia',(0,-.584,1.91),(1.60,.04,.27),sage,.045)
box('Detergent drawer',(-.52,-.615,1.92),(.42,.025,.15),cream,.02)
box('Drawer grip',(-.52,-.637,1.93),(.24,.02,.025),brass,.009)
cyl('Program dial',(.05,-.635,1.93),.10,.06,brass)
box('Time display',(.48,-.618,1.93),(.32,.025,.12),ink,.015)
for x in [.38,.45,.52,.59]:box('Display segments',(x,-.635,1.93),(.025,.009,.045),led,.004)
cyl('Inner drum',(0,-.605,1.06),.58,.05,dark)
torus('Cream door surround',(0,-.65,1.06),.60,.065,cream)
torus('Sage door ring',(0,-.695,1.06),.52,.045,sage)
# Thin reflections leave a visibly hollow, dark drum; no opaque disc masks it.
rail('Door reflection',[(-.30,-.739,1.40),(-.38,-.739,1.30),(-.41,-.739,1.16)],.016,linen)
rail('Door handle',[(.48,-.76,1.30),(.54,-.80,1.25),(.54,-.80,1.01),(.49,-.76,.97)],.035,brass)
box('Lower service panel',(.55,-.585,.31),(.34,.02,.23),cream,.04)
for x in [-.64,.64]:box('Washer foot',(x,0,.07),(.18,.75,.14),sage,.025)
render('washer',(2.6,-8,3.5),(0,0,1.1),3.1)
reset()
# Empty rack: completed and current clothes are composed from the actual game data.
for x in [-1.18,1.18]:
 for y in [-.35,.35]:rail('Oak A-frame',[(x,y,.10),(x*.87,0,2.45)],.055,edge)
 rail('Lower brace',[(x,-.35,.38),(x,.35,.38)],.035,wood)
rail('Upper hanging rail',[(-1.10,0,2.40),(1.10,0,2.40)],.04,brass)
rail('Lower drying rail',[(-1.13,-.02,.78),(1.13,-.02,.78)],.035,wood)
for i in range(6):
 x=-.92+i*.368
 box('Upper peg',(x,-.02,2.40),(.055,.10,.16),wood,.012)
 box('Lower peg',(x,-.045,.78),(.045,.085,.12),wood,.01)
render('drying_rack',(0,-8,3.45),(0,0,1.24),3.15,[(-1.1,0,2.4),(1.1,0,2.4),(-1.1,0,.78),(1.1,0,.78)])
reset()
box('Rounded table top',(0,0,1.05),(2.65,1.85,.16),edge,.12)
box('Soft linen work mat',(0,-.03,1.148),(2.30,1.50,.035),linen,.075)
# Inlaid fold guides, kept faint so the active garment remains the target.
for x in [-.40,.40]:
 for y in [-.55,-.35,-.15,.05,.25,.45]:box('Fold guide stitch',(x,y,1.17),(.014,.10,.003),cream,.003)
for x in [-1.04,1.04]:
 for y in [-.65,.65]:box('Solid ash table leg',(x,y,.50),(.13,.13,.97),wood,.035)
box('Lower storage shelf',(0,.12,.24),(2.15,1.30,.09),wood,.035)
render('folding_table',(0,-5.8,7.8),(0,0,.70),3.4,[(-1.08,-.68,1.18),(1.08,-.68,1.18),(-1.08,.68,1.18),(1.08,.68,1.18)])
with open(os.path.join(OUT,'layouts.json'),'w') as f:json.dump(layouts,f,indent=2)
print('STATION_ASSETS_RENDERED',OUT,flush=True)
