"""Original offline material study; run with Blender --background --factory-startup.
Not a production asset or cloth simulation. No external add-ons, models or APIs.
"""
import bpy
import math
import sys
from pathlib import Path
from mathutils import Vector

root = Path(__file__).resolve().parents[2]
output = root / 'docs/art-direction/v0.3.0/material-study.png'
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

# Palette is converted from sRGB to scene-linear before shading.
def linear(v): return v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4

def material(name, color, roughness=.8, grain=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    shader = next(n for n in nodes if n.type == 'BSDF_PRINCIPLED')
    rgb = [int(color[i:i+2], 16) / 255 for i in (0,2,4)]
    shader.inputs['Base Color'].default_value = tuple(linear(c) for c in rgb) + (1,)
    shader.inputs['Roughness'].default_value = roughness
    if grain:
        noise = nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = grain
        noise.inputs['Detail'].default_value = 2
        bump = nodes.new('ShaderNodeBump')
        bump.inputs['Strength'].default_value = .15
        bump.inputs['Distance'].default_value = .015
        mat.node_tree.links.new(noise.outputs['Fac'], bump.inputs['Height'])
        mat.node_tree.links.new(bump.outputs['Normal'], shader.inputs['Normal'])
    return mat

paper = material('Warm cotton / cream', 'F6EBD9', .93, 95)
sage = material('Woven sage cotton', 'A7BEA0', .94, 95)
wood = material('Warm wood', 'D7AA82', .85, 9)
enamel = material('Matte enamel / plum', '624C71', .55)
stitch = material('Dark sage stitching', '5F8067', .9)

def box(name, location, scale, mat, bevel=.08):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    mod = obj.modifiers.new('Soft handmade edges', 'BEVEL')
    mod.width = bevel
    mod.segments = 4
    obj.modifiers.new('Weighted corner normals', 'WEIGHTED_NORMAL')
    return obj

box('Wood display plinth', (0,0,.06), (3.4,2.5,.12), wood)
for index, mat in enumerate([sage,paper,sage]):
    obj=box('Folded towel %d'%index, (-.35,.05,.21+index*.18), (1.65,1.2,.18), mat,.085)
    obj.rotation_euler.z = (-.025 if index%2 else .02)
# Visible stitching is a silhouette detail; texture stays low amplitude.
for y in [-.44,-.4]:
    box('Sewn towel edge',(-.35,y,.69),(1.38,.012,.009),stitch,.004)
# Simple enamel tin illustrates a different material using the same light.
bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.34, depth=.68, location=(1,.28,.46))
tin=bpy.context.object
tin.name='Matte enamel tin'
tin.data.materials.append(enamel)
bevel=tin.modifiers.new('Soft tin rim','BEVEL'); bevel.width=.025; bevel.segments=3
for poly in tin.data.polygons: poly.use_smooth=True
bpy.ops.mesh.primitive_torus_add(major_radius=.32, minor_radius=.025, major_segments=64, minor_segments=12, location=(1,.28,.81))
bpy.context.object.data.materials.append(paper)

scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=24
scene.render.resolution_x=640
scene.render.resolution_y=480
scene.render.resolution_percentage=100
scene.render.film_transparent=True
scene.render.image_settings.file_format='PNG'
scene.render.image_settings.color_mode='RGBA'
scene.world.color=(.3,.3,.3)
# Original warm top-left softbox plus a weak fill.
for name, location, power, size in [('Window key',(-3,-4,6),430,4),('Soft fill',(4,1,4),120,5)]:
    bpy.ops.object.light_add(type='AREA', location=location)
    light=bpy.context.object
    light.name=name; light.data.energy=power; light.data.shape='DISK'; light.data.size=size
    light.rotation_euler=(Vector((0,0,.3))-light.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(3.8,-6,4.7))
camera=bpy.context.object
camera.name='Orthographic material study'
camera.rotation_euler=(Vector((0,0,.35))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.type='ORTHO'; camera.data.ortho_scale=4.65
scene.camera=camera
scene.view_settings.view_transform='Standard'
scene.view_settings.look='Medium High Contrast'
scene.render.filepath=str(output)
bpy.ops.wm.save_as_mainfile(filepath=str(Path(__file__).with_name('material-study.blend')))
bpy.ops.render.render(write_still=True)
print('MATERIAL STUDY READY: original Blender 3.6 CPU render; no cloud services; '+str(output))
