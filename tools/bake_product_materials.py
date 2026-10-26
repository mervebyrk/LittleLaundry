"""Bake procedural lemon surfaces into portable GLB base-color/normal maps."""
import bpy

def bake_lemon(meshes):
    # Share one pulp texture rather than baking 180 tiny juice cells individually.
    pulp=[o for o in meshes if any(s.material and 'Fresh_Lemon_Pulp' in s.material.name for s in o.material_slots)]
    bpy.ops.object.select_all(action='DESELECT')
    for o in pulp: o.select_set(True)
    if pulp:
        bpy.context.view_layer.objects.active=pulp[0]; bpy.ops.object.join()
    meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith(('Whole_Lemon_','Half_From_','Juicy_Segment_','Juice_Vesicle'))]
    for ob in meshes:
        source=ob.data.materials[0]
        if not source or not source.use_nodes: continue
        p=next((n for n in source.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
        if p is None or not p.inputs['Base Color'].is_linked: continue
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.1519,island_margin=.025); bpy.ops.object.mode_set(mode='OBJECT')
        ma=source.copy(); ma.name=source.name+'_Runtime_'+ob.name; ob.data.materials[0]=ma
        n=ma.node_tree.nodes; links=ma.node_tree.links; p=next(n for n in n if n.type=='BSDF_PRINCIPLED'); out=next(n for n in n if n.type=='OUTPUT_MATERIAL')
        color=bpy.data.images.new(ob.name+'_Albedo',width=512,height=512,alpha=False)
        target=n.new('ShaderNodeTexImage'); target.image=color; n.active=target
        emission=n.new('ShaderNodeEmission'); links.new(p.inputs['Base Color'].links[0].from_socket,emission.inputs['Color']); links.new(emission.outputs[0],out.inputs['Surface'])
        bpy.context.scene.cycles.samples=1; bpy.context.scene.render.bake.margin=8
        bpy.ops.object.bake(type='EMIT'); color.pack()
        links.new(p.outputs[0],out.inputs['Surface']); n.remove(emission)
        normal=bpy.data.images.new(ob.name+'_Normal',width=512,height=512,alpha=False); normal.colorspace_settings.name='Non-Color'
        normal_tex=n.new('ShaderNodeTexImage'); normal_tex.image=normal; n.active=normal_tex
        bpy.ops.object.bake(type='NORMAL'); normal.pack()
        normal_map=n.new('ShaderNodeNormalMap'); links.new(normal_tex.outputs['Color'],normal_map.inputs['Color']); links.new(normal_map.outputs['Normal'],p.inputs['Normal']); links.new(target.outputs['Color'],p.inputs['Base Color'])
        print('BAKED_RUNTIME_MATERIAL',ob.name,flush=True)
