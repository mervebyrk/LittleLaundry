import bpy, os
ROOT='/Users/mervebayrak/Documents/GitHub/LittleLaundry';OUT=ROOT+'/assets/3d/reviews/vinegar-v01';s=bpy.data.scenes['LL_Vinegar_Review_v01'];bpy.context.window.scene=s
for name,file in [('Vinegar_Camera_Hero','vinegar-hero.png'),('Vinegar_Camera_Front','vinegar-front.png')]:
 s.camera=bpy.data.objects[name];s.render.filepath=OUT+'/'+file;bpy.ops.render.render(write_still=True,scene=s.name);print('RENDER_SAVED',file,flush=True)
