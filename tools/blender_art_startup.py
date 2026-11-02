"""Blender startup: enable the free library and register shared local art assets.

No keys, paid providers, network calls or generation jobs are configured here.
"""
import os
import bpy
from bpy.app.handlers import persistent

LIBRARY_NAME = "Little Laundry Art"
LIBRARY_PATH = os.path.expanduser("~/Library/Application Support/LittleLaundryTools/blender-assets")


@persistent
def enable_free_library(_unused=None):
    for scene in bpy.data.scenes:
        if hasattr(scene, "blendermcp_use_polyhaven"):
            scene.blendermcp_use_polyhaven = True


def register():
    enable_free_library()
    # Avoid duplicate callbacks when the setup is run again from the live editor.
    for handler in list(bpy.app.handlers.load_post):
        if handler.__module__ == __name__:
            bpy.app.handlers.load_post.remove(handler)
    bpy.app.handlers.load_post.append(enable_free_library)
    libs = bpy.context.preferences.filepaths.asset_libraries
    library = next((entry for entry in libs if entry.name == LIBRARY_NAME), None)
    if library is None:
        bpy.ops.preferences.asset_library_add(directory=LIBRARY_PATH)
        library = libs[-1]
        library.name = LIBRARY_NAME
    library.path = LIBRARY_PATH


def unregister():
    if enable_free_library in bpy.app.handlers.load_post:
        bpy.app.handlers.load_post.remove(enable_free_library)


if __name__ == "__main__":
    register()
