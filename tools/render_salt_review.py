import bpy, os
OUT='/Users/mervebayrak/Documents/GitHub/LittleLaundry/assets/3d/reviews/salt-v01';s=bpy.data.scenes['LL_Salt_Review_v01'];bpy.context.window.scene=s
for n in ['Hero','Front','Back']:
 s.camera=bpy.data.objects['Salt_Camera_'+n];s.render.filepath=OUT+'/salt-'+n.lower()+'.png';bpy.ops.render.render(write_still=True,scene=s.name);print('RENDER_SAVED',n,flush=True)
