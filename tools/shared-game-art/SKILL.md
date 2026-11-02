---
name: game-art-tools
description: Use the locally installed Material Maker, Aseprite Wizard and shared Blender art library for Godot asset production or reuse their setup in another Godot project.
---

# Shared game art tools

This Mac has a reusable setup under `~/Library/Application Support/LittleLaundryTools` and a command at `~/.local/bin/ll-art-tools`.

Run `ll-art-tools --doctor` to inspect installation files. File presence does not prove the application launches or that an import/export has succeeded.

When the user requests these tools in another Godot project, close its editor before running `ll-art-tools --project "/absolute/project/path"`. The command installs Aseprite Wizard and a small Material Maker launcher menu into that project, preserves other enabled plugins, and backs up replaced files. Do not install into unrelated projects. The script is also available as `game_art_tools.py` in the shared tools directory if PATH does not include the command.

Material Maker is a standalone app, not a globally embedded Godot plugin. Its `.ptex` source graphs should normally live outside runtime imports; export the final textures/materials for the game. On this Intel HD 6000 Mac, versions 1.8, 1.7 and 1.5 crashed. Running 1.5 source with Godot 4.6 opened its UI, but its compute shader production path cannot work in Compatibility/OpenGL. **Material Maker 1.3 (Godot 3.5.2/GLES3) successfully exported a 256px sample albedo PNG and Godot 4 material.** The shared `material-maker-status.json` points the launcher to `/Applications/Material Maker 1.3.app`. Older-version nodes/formats may differ; do not claim modern compute features work. Its export logged upstream scene setup/exit cleanup errors despite producing the verified PNG. Re-test actual exports for a new graph. Do not infer usability from file presence alone.

Aseprite Wizard is cached at `~/Library/Application Support/LittleLaundryTools/godot-addons/AsepriteWizard`. It needs a separate Aseprite executable; it was absent at initial setup. The default macOS path is `/Applications/Aseprite.app/Contents/MacOS/aseprite`. Use the Godot editor's Aseprite command-path setting for another installation. Do not claim actual `.aseprite` import was tested without this executable and a successful import.

The local Blender Asset Browser library is `Little Laundry Art`, backed by `~/Library/Application Support/LittleLaundryTools/blender-assets`. The Blender 3.6 startup helper enables the free Poly Haven integration on file load. In another Blender major version, inspect its configuration before copying this helper. Check Blender MCP status before use; paid generators and credential-based libraries were intentionally left off. Never infer working credentials from an enabled checkbox.

Preserve the current project's visual direction, camera, alpha, scale, pivots and editable source files. For raster generation, use the available imagegen workflow. Verify imported assets and animation inside the actual game; a video concept or app screenshot is not proof of a working game asset.
