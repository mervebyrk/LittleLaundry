"""Refine only the salt jar's spoon and its loop in a copy of the v01 file."""
import bpy, math, os
from mathutils import Vector
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry'
OUT=ROOT+'/assets/3d/reviews/salt-v02';os.makedirs(OUT,exist_ok=True)
s=bpy.data.scenes['LL_Salt_Review_v01'];bpy.context.window.scene=s;s.name='LL_Salt_Review_v02'
model=bpy.data.collections['LL_Salt_Model_v01'];model.name='LL_Salt_Model_v02'
studio=bpy.data.collections['LL_Salt_Studio_v01'];studio.name='LL_Salt_Studio_v02'
wood=bpy.data.materials['LL_Salt_Warm_Wood'].copy();wood.name='LL_Salt_Spoon_Fine_Wood'
for node in wood.node_tree.nodes:
 if node.type=='VECT_MATH' and node.operation=='MULTIPLY':node.inputs[1].default_value=(10,10,1.5)
for name in ['Wooden_Spoon_Handle','Wooden_Spoon_Bowl','Spoon_Hanging_Loop']:
 obj=bpy.data.objects.get(name)
 if obj:bpy.data.objects.remove(obj,do_unlink=True)
# One closed continuous mesh. At the bowl the front recedes into a real concavity;
# the back follows its curvature with physical wood thickness throughout.
profile=[(.036,.001),(.038,.005),(.043,.0095),(.051,.012),(.060,.0118),(.067,.009),(.073,.0045),(.079,.0028),(.090,.003),(.110,.0034),(.128,.0038),(.142,.0041),(.147,.0038),(.150,.001)]
# Shape-preserving cubic tangents avoid scalloped silhouette at the control rows.
h=[profile[i+1][0]-profile[i][0] for i in range(len(profile)-1)]
d=[(profile[i+1][1]-profile[i][1])/h[i] for i in range(len(h))]
m=[d[0]]
for i in range(1,len(profile)-1):
 if d[i-1]*d[i]<=0:m.append(0.0)
 else:
  w1=2*h[i]+h[i-1];w2=h[i]+2*h[i-1]
  m.append((w1+w2)/(w1/d[i-1]+w2/d[i]))
m.append(d[-1])
rows=[]
for i,((za,wa),(zb,wb)) in enumerate(zip(profile,profile[1:])):
 for step in range(4):
  t=step/4
  width=(2*t**3-3*t**2+1)*wa+(t**3-2*t**2+t)*h[i]*m[i]+(-2*t**3+3*t**2)*wb+(t**3-t**2)*h[i]*m[i+1]
  rows.append((za+(zb-za)*t,width))
rows.append(profile[-1]);C=32;R=len(rows);vs=[]
def center(z):return .084+(.129-z)*.12,-.012-(.129-z)*.07
for back in [False,True]:
 for z,w in rows:
  cx,cy=center(z);hollow=.006*math.exp(-((z-.054)/.014)**4)
  for col in range(C+1):
   u=-1+2*col/C;roundness=math.sqrt(max(0,1-u*u))
   y=cy+(.0012+.0007*roundness+hollow*.9*(1-u*u) if back else -.0012-.0007*roundness+hollow*(1-u*u))
   vs.append((cx+u*w,y,z))
B=R*(C+1);fs=[]
for row in range(R-1):
 for col in range(C):
  i=row*(C+1)+col;j=i+C+1
  fs.append((i,i+1,j+1,j));fs.append((B+i,B+j,B+j+1,B+i+1))
for row in range(R-1):
 left=row*(C+1);nleft=left+C+1;right=left+C;nright=right+C+1
 fs.extend([(left,nleft,B+nleft,B+left),(right,B+right,B+nright,nright)])
for col in range(C):
 i=col;fs.append((i,B+i,B+i+1,i+1))
 i=(R-1)*(C+1)+col;fs.append((i,i+1,B+i+1,B+i))
mesh=bpy.data.meshes.new('Spoon_Continuous_Closed_Mesh');mesh.from_pydata(vs,[],fs);mesh.update();mesh.materials.append(wood)
spoon=bpy.data.objects.new('Wooden_Spoon_Continuous',mesh);model.objects.link(spoon);spoon.parent=bpy.data.objects['Salt_Jar_Thick_Clear_Glass']
for face in mesh.polygons:face.use_smooth=True
sub=spoon.modifiers.new('Sculpted continuous wood','SUBSURF');sub.levels=2;sub.render_levels=2
spoon['revision']='v02 continuous handle/neck/bowl; real concavity'
# A fine warm cord loop takes the place of the thick white washer.
m=bpy.data.materials.new('LL_Salt_Spoon_Taupe_Cord');m.use_nodes=True
bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED');bs.inputs['Base Color'].default_value=(.44,.31,.17,1);bs.inputs['Roughness'].default_value=.85
curve=bpy.data.curves.new('Spoon_Cord_Loop','CURVE');curve.dimensions='3D';curve.bevel_depth=.00065;curve.bevel_resolution=3
spline=curve.splines.new('BEZIER');spline.bezier_points.add(15);spline.use_cyclic_u=True
cx,cy=center(.129)
for i,p in enumerate(spline.bezier_points):
 angle=2*math.pi*i/16;p.co=(cx+.005*math.cos(angle),cy+.0042*math.sin(angle),.129);p.handle_left_type='AUTO';p.handle_right_type='AUTO'
loop=bpy.data.objects.new('Spoon_Fine_Cord_Loop',curve);model.objects.link(loop);loop.parent=spoon.parent;curve.materials.append(m)
# Dedicated close-up makes the concave bowl and continuous transition reviewable.
d=bpy.data.cameras.new('Salt_Spoon_Detail');d.type='ORTHO';d.ortho_scale=.153
camera=bpy.data.objects.new('Salt_Camera_Spoon_Detail',d);studio.objects.link(camera);camera.location=(.20,-.46,.195)
camera.rotation_euler=(Vector((.090,-.012,.093))-camera.location).to_track_quat('-Z','Y').to_euler()
s.camera=bpy.data.objects['Salt_Camera_Hero'];s.render.filepath=OUT+'/salt-hero.png'
s.render.threads_mode='FIXED';s.render.threads=4;s.cycles.samples=24;s.cycles.use_denoising=True
# Sanity-check the unmodified closed mesh; edge valence must remain two.
import bmesh
bm=bmesh.new();bm.from_mesh(mesh);bad=sum(1 for edge in bm.edges if len(edge.link_faces)!=2);bm.free()
assert bad==0,'Spoon has non-manifold boundary edges'
print('SPOON_CLOSED_MESH',len(mesh.vertices),'verts',len(mesh.polygons),'faces; non-manifold edges:',bad,flush=True)
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/salt-review-v02.blend',copy=True)
for name,file in [('Salt_Camera_Hero','salt-hero.png'),('Salt_Camera_Spoon_Detail','spoon-detail.png')]:
 s.camera=bpy.data.objects[name];s.render.filepath=OUT+'/'+file;bpy.ops.render.render(write_still=True,scene=s.name);print('RENDER_SAVED',file,flush=True)
