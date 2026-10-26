import bpy, os
from mathutils import Vector

ROOT = '/Users/mervebayrak/Documents/GitHub/LittleLaundry'
SRC = ROOT + '/assets/3d/reviews/vinegar-v01/vinegar-review-v01.blend'
OUT = ROOT + '/assets/3d/reviews/vinegar-v02'
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=SRC)
s = bpy.data.scenes['LL_Vinegar_Review_v01']; bpy.context.window.scene = s
s.name='LL_Vinegar_Review_v02'
model = bpy.data.collections.get('LL_Vinegar_Model_v01')

# Replace only the previous handle curve; all bottle, cork, label, materials,
# lights and world data remain from the approved v01 scene.
for o in list(model.objects):
    if 'Handle' in o.name or 'handle' in o.name:
        bpy.data.objects.remove(o, do_unlink=True)

curve = bpy.data.curves.new('Compact_Smooth_D_Handle_v02', 'CURVE')
curve.dimensions = '3D'; curve.bevel_depth = .006; curve.bevel_resolution = 6
curve.use_fill_caps = True
sp = curve.splines.new('BEZIER')
# Upper attachment stays below cork bottom (0.140); the glass shoulder is
# contacted near z .106 and the compact loop peaks at z .112.
pts = [(.055,.006,.106), (.080,.006,.112), (.112,.006,.108),
       (.120,.006,.094), (.110,.006,.076), (.090,.006,.066),
       (.066,.006,.063)]
sp.bezier_points.add(len(pts)-1)
for p, co in zip(sp.bezier_points, pts):
    p.co = co; p.handle_left_type = 'AUTO'; p.handle_right_type = 'AUTO'
handle = bpy.data.objects.new('Compact_Smooth_D_Handle_v02', curve)
model.objects.link(handle)
curve.materials.append(bpy.data.materials.get('LL_Vinegar_Amber_Glass'))

model.name='LL_Vinegar_Model_v02'
# Preserve the existing hero/front cameras and add a close detail view.
cam = bpy.data.cameras.new('Vinegar_Camera_HandleDetail')
detail = bpy.data.objects.new('Vinegar_Camera_HandleDetail', cam); bpy.data.collections['LL_Vinegar_Studio_v01'].objects.link(detail)
detail.location = (.155, -.34, .145); detail.rotation_euler = (Vector((.085,0,.092))-detail.location).to_track_quat('-Z','Y').to_euler(); cam.type='ORTHO'; cam.ortho_scale=.145

# Measure the evaluated geometry, including the tube radius and spline overshoot.
bpy.context.view_layer.update()
depsgraph=bpy.context.evaluated_depsgraph_get()
evaluated=handle.evaluated_get(depsgraph);mesh=evaluated.to_mesh()
handle_top=max((evaluated.matrix_world@v.co).z for v in mesh.vertices)
evaluated.to_mesh_clear()
cork=bpy.data.objects['Wood_Cork'];cork_bottom=min((cork.matrix_world@Vector(c)).z for c in cork.bound_box)
clearance=cork_bottom-handle_top
assert clearance>=.012, 'Handle must remain visibly below the cork'
# Both endpoint tube sections overlap the known glass shoulder/body profile.
profile=[(.002,.048),(.006,.061),(.014,.070),(.030,.074),(.070,.073),(.092,.070),(.108,.062),(.119,.050),(.125,.032),(.145,.026)]
for x,y,z in [pts[0],pts[-1]]:
 for (za,ra),(zb,rb) in zip(profile,profile[1:]):
  if za<=z<=zb:
   radius=ra+(rb-ra)*(z-za)/(zb-za)
   gap=(x*x+(y/.78)**2)**.5-radius
   assert gap < -.003, 'Handle cut end must be fully buried in the glass body'
   print('HANDLE_ANCHOR_GAP_MM',round(gap*1000,2),flush=True)
print('CORK_CLEARANCE_MM',round(clearance*1000,2),flush=True)
s.render.threads_mode='FIXED';s.render.threads=4;s.cycles.samples=24;s.cycles.use_denoising=True
s.camera=bpy.data.objects['Vinegar_Camera_Hero'];s.render.filepath=OUT+'/vinegar-hero.png'
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/vinegar-review-v02.blend',copy=True)
for camera,filename in [(bpy.data.objects['Vinegar_Camera_Hero'],'vinegar-hero.png'),(detail,'vinegar-handle-detail.png')]:
 s.camera=camera;s.render.filepath=OUT+'/'+filename
 bpy.ops.render.render(write_still=True,scene=s.name)
 print('RENDER_SAVED',filename,flush=True)
print('VINEGAR_V02_READY',flush=True)
