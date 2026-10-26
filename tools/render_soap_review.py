import bpy,os
base='/Users/mervebayrak/Documents/GitHub/LittleLaundry/assets/3d/reviews/soap-v01'
s=bpy.data.scenes['LL_Soap_Review_v01'];bpy.context.window.scene=s
s.render.threads_mode='FIXED';s.render.threads=4
for camera,filename in [('Hero','soap-hero.png'),('Front','soap-front.png'),('Back','soap-back.png')]:
 s.camera=bpy.data.objects['Camera_'+camera];s.render.filepath=os.path.join(base,filename)
 bpy.ops.render.render(write_still=True,scene=s.name)
 print('RENDER_SAVED',filename,flush=True)
