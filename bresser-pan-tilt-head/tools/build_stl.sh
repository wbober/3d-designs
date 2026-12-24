#!/usr/bin/env bash
# Export every printable part to stl/. Needs OpenSCAD + BOSL2 (run via tools/build.sh, or source tools/env.sh first).
set -euo pipefail
cd "$(dirname "$0")/.."
for p in base gear_plate pinion arm cradle sector worm tilt_bracket worm_post spacer axle_tube gopro_socket; do
  echo "-> $p"
  openscad -D "part=\"$p\"" -o "stl/$p.stl" scad/pan_tilt.scad
done
