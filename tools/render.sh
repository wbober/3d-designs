#!/usr/bin/env bash
# Render a PNG from a SCAD file (works headless).
#   tools/render.sh <file.scad> <out.png> [extra openscad args...]
# Example:
#   tools/render.sh bresser-pan-tilt-head/scad/pan_tilt.scad /tmp/front.png \
#     -D 'part="assembly"' --camera=560,-480,380,0,0,90
set -euo pipefail
source "$(dirname "$0")/env.sh"
[ $# -ge 2 ] || { echo "usage: $0 <file.scad> <out.png> [openscad args]" >&2; exit 2; }
src="$1"; out="$2"; shift 2
$OPENSCAD_PNG -o "$out" --imgsize=1600,1200 --colorscheme=Tomorrow "$@" "$src"
