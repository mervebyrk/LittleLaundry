#!/bin/sh
# Opens the project in the Godot editor with the OpenGL 3 compatibility renderer.
set -eu

GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

exec "$GODOT" --editor --path "$PROJECT_DIR" \
	--rendering-driver opengl3 --rendering-method gl_compatibility "$@"
