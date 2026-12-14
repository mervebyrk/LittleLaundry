#!/bin/sh
# Runs the game directly (without the editor) with the OpenGL 3 compatibility renderer.
set -eu

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEFAULT_GODOT="$PROJECT_DIR/.local-recovery/mobile-toolchain/godot-4.7.2/Godot.app/Contents/MacOS/Godot"
if [ ! -x "$DEFAULT_GODOT" ]; then
	DEFAULT_GODOT=/Applications/Godot.app/Contents/MacOS/Godot
fi
GODOT="${GODOT:-$DEFAULT_GODOT}"

exec "$GODOT" --path "$PROJECT_DIR" \
	--rendering-driver opengl3 --rendering-method gl_compatibility "$@"
