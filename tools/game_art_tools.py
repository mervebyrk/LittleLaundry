#!/usr/bin/env python3
"""Reuse shared art tools in any Godot 4 project without global engine patches."""
import argparse
import datetime
import json
import pathlib
import re
import shutil
import subprocess

SHARED = pathlib.Path.home() / "Library/Application Support/LittleLaundryTools"
PLUGINS = ("AsepriteWizard", "laundry_art_tools")


def install(project):
    project = project.expanduser().resolve()
    config = project / "project.godot"
    if not config.is_file():
        raise SystemExit(f"Godot project.godot not found: {project}")
    if (project / "addons").is_symlink():
        raise SystemExit("Refusing to write through a symlinked addons directory")
    sources = {name: SHARED / "godot-addons" / name for name in PLUGINS}
    for source in sources.values():
        if not (source / "plugin.cfg").is_file():
            raise SystemExit(f"Shared plugin missing: {source}")
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    backup = project / ".art-tools-backups" / stamp
    backup.mkdir(parents=True)
    shutil.copy2(config, backup / "project.godot")
    for name, source in sources.items():
        target = project / "addons" / name
        if target.is_symlink():
            raise SystemExit(f"Refusing to replace symlink: {target}")
        if target.exists():
            shutil.move(str(target), str(backup / name))
        try:
            shutil.copytree(source, target)
        except Exception:
            if target.exists():
                shutil.rmtree(target)
            if (backup / name).exists():
                shutil.move(str(backup / name), str(target))
            raise
    text = config.read_text(encoding="utf-8")
    match = re.search(r"(?ms)^\[editor_plugins\]\s*\n(.*?)(?=^\[|\Z)", text)
    section = match.group(1) if match else ""
    enabled = re.search(r'(?m)^enabled\s*=\s*PackedStringArray\(([^\n]*)\)', section)
    paths = re.findall(r'"([^"\n]+)"', enabled.group(1)) if enabled else []
    for name in PLUGINS:
        path = f"res://addons/{name}/plugin.cfg"
        if path not in paths:
            paths.append(path)
    setting = "enabled=PackedStringArray(" + ", ".join(f'"{p}"' for p in paths) + ")"
    section = section[:enabled.start()] + setting + section[enabled.end():] if enabled else section + "\n" + setting + "\n\n"
    text = text[:match.start(1)] + section + text[match.end(1):] if match else text + "\n[editor_plugins]\n" + section
    config.write_text(text, encoding="utf-8")
    print(f"Installed and enabled: {', '.join(PLUGINS)} in {project}")
    print(f"Backup: {backup}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=pathlib.Path, help="Install shared plugins into this Godot project")
    parser.add_argument("--material-maker", action="store_true", help="Open Material Maker")
    parser.add_argument("--doctor", action="store_true", help="Show tool readiness without credentials")
    args = parser.parse_args()
    if args.project:
        install(args.project)
    if args.material_maker:
        app = "/Applications/Material Maker.app"
        launch_args = ["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3"]
        status_file = SHARED / "material-maker-status.json"
        if status_file.is_file():
            status = json.loads(status_file.read_text(encoding="utf-8"))
            if status.get("usable") is False:
                raise SystemExit(status.get("reason", "Material Maker installed but unavailable on this machine"))
            app = status.get("application", app)
            launch_args = status.get("launch_args", launch_args)
        subprocess.run(["/usr/bin/open", "-a", app, "--args"] + launch_args, check=True)
    if args.doctor or not (args.project or args.material_maker):
        print("Material Maker:", pathlib.Path("/Applications/Material Maker.app").is_dir())
        print("Material Maker 1.7 compatibility install:", pathlib.Path("/Applications/Material Maker 1.7.app").is_dir())
        print("Aseprite application:", pathlib.Path("/Applications/Aseprite.app/Contents/MacOS/aseprite").is_file())
        for name in PLUGINS:
            print(name + ":", (SHARED / "godot-addons" / name / "plugin.cfg").is_file())
        print("Aseprite Wizard needs the separate Aseprite executable to import .aseprite files.")
        status_file = SHARED / "material-maker-status.json"
        if status_file.is_file():
            status = json.loads(status_file.read_text(encoding="utf-8"))
            print("Material Maker usable:", status.get("usable"))
            print(status.get("reason", ""))


if __name__ == "__main__":
    main()
