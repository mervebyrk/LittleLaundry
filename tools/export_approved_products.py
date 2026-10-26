"""Export runtime-only meshes and transparent UI thumbnails from approved sources.
Blender -b --factory-startup --python tools/export_approved_products.py
Review scenes are read but never saved by this tool.
"""
import bpy, os, json, sys
from mathutils import Vector
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PRODUCTS=[('liquid_soap','soap-v02','soap-review-v02'),('salt','salt-v02','salt-review-v02'),('vinegar','vinegar-v02','vinegar-review-v02'),('baking_soda','baking-soda-v01','baking-soda-review-v01'),('talc','talc-v01','talc-review-v01'),('alcohol','alcohol-v02','alcohol-review-v02'),('gall_soap','gall-soap-v01','gall-soap-review-v01'),('glycerin','glycerin-v01','glycerin-review-v01'),('oxygen_bleach','oxygen-bleach-v01','oxygen-bleach-review-v01'),('lemon','lemon-v02','lemon-review-v02')]
OUT=os.path.join(ROOT,'assets/3d/products'); THUMBS=os.path.join(ROOT,'assets/art/products_3d')
os.makedirs(OUT,exist_ok=True); os.makedirs(THUMBS,exist_ok=True)
report=[]
for pid,folder,source in PRODUCTS:
    only=next((a.split('=',1)[1] for a in sys.argv if a.startswith('--only=')),None)
    if only and pid!=only: continue
    bpy.ops.wm.open_mainfile(filepath=os.path.join(ROOT,'assets/3d/reviews',folder,source+'.blend'))
    scene=next(s for s in bpy.data.scenes if any('model' in c.name.lower() for c in s.collection.children))
    bpy.context.window.scene=scene
    cols=[c for c in scene.collection.children if 'model' in c.name.lower()]
    candidates={o for c in cols for o in c.all_objects}
    objects=[o for o in candidates if o.type in {'MESH','CURVE','SURFACE','FONT'} and not any(w in o.name.lower() for w in ('pedestal','backdrop','floor','camera','studio'))]
    assert objects, pid+' has no model geometry'
    # Render original procedural materials with original studio lights, without props.
    for ob in scene.objects:
        if ob.type not in {'CAMERA','LIGHT'}: ob.hide_render=ob not in objects
    coords=[ob.matrix_world @ Vector(p) for ob in objects for p in ob.bound_box]
    low=Vector(tuple(min(p[i] for p in coords) for i in range(3))); high=Vector(tuple(max(p[i] for p in coords) for i in range(3)))
    center=(low+high)/2; extent=high-low
    cam=scene.camera
    cam.location=center+Vector((0,-.6,.14)); cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO'; cam.data.ortho_scale=max(extent.x,extent.z,extent.y)*1.32
    scene.render.film_transparent=True; scene.render.resolution_x=384; scene.render.resolution_y=384; scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG'; scene.render.image_settings.color_mode='RGBA'; scene.render.filepath=os.path.join(THUMBS,pid+'.png')
    scene.render.engine='CYCLES'; scene.cycles.samples=12; scene.cycles.use_denoising=True; scene.render.threads_mode='FIXED'; scene.render.threads=4
    if '--skip-thumbnails' not in sys.argv: bpy.ops.render.render(write_still=True,scene=scene.name)
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects: ob.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    # Fonts, curves, paper thickness and bevels become real runtime meshes.
    bpy.ops.object.convert(target='MESH')
    meshes=[o for o in bpy.context.selected_objects if o.type=='MESH']
    if pid=='lemon':
        sys.path.insert(0,os.path.dirname(__file__))
        from bake_product_materials import bake_lemon
        bake_lemon(meshes)
        # Re-select only renderable objects in the chosen model collections.
        bpy.ops.object.select_all(action='DESELECT')
        meshes=[o for c in cols for o in c.all_objects if o.type=='MESH' and not any(w in o.name.lower() for w in ('pedestal','backdrop','floor','camera','studio'))]
        for ob in meshes: ob.select_set(True)
    # Bound mobile complexity before joining: preserve silhouette and printed labels.
    for ob in meshes:
        if len(ob.data.polygons)>10000:
            dec=ob.modifiers.new('Runtime mesh reduction','DECIMATE'); dec.ratio=max(.20,10000/len(ob.data.polygons))
            bpy.context.view_layer.objects.active=ob; bpy.ops.object.modifier_apply(modifier=dec.name)
    # Joining bakes parent transforms and shares one draw surface per material.
    bpy.context.view_layer.objects.active=meshes[0]; bpy.ops.object.join()
    ob=bpy.context.object; ob.name='Product_'+pid
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,pid+'.glb'),export_format='GLB',use_active_scene=True,use_selection=True,export_apply=True,export_cameras=False,export_lights=False,export_materials='EXPORT')
    triangles=sum(len(p.vertices)-2 for p in ob.data.polygons)
    report.append({'id':pid,'source':folder+'/'+source+'.blend','triangles':triangles,'bytes':os.path.getsize(os.path.join(OUT,pid+'.glb'))})
    print('PRODUCT_EXPORTED',pid,triangles,flush=True)
report_path=os.path.join(OUT,'export-report.json')
if only and os.path.exists(report_path):
    with open(report_path) as f: previous=json.load(f)
    updated={row['id']:row for row in report}
    report=[updated.get(row['id'],row) for row in previous]
with open(report_path,'w') as f: json.dump(report,f,indent=2)
print('ALL_PRODUCTS_EXPORTED',flush=True)
