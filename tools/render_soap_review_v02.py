import bpy,os
OUT='/Users/mervebayrak/Documents/GitHub/LittleLaundry/assets/3d/reviews/soap-v02'
s=bpy.data.scenes['LL_Soap_Review_v02'];bpy.context.window.scene=s;s.render.threads_mode='FIXED';s.render.threads=4
for n,f in [('Hero','soap-hero.png'),('Front','soap-front.png'),('Back','soap-back.png')]:
 s.camera=bpy.data.objects['Camera_v02_'+n];s.render.filepath=os.path.join(OUT,f);bpy.ops.render.render(write_still=True,scene=s.name);print('RENDER_SAVED',f,flush=True)
