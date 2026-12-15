#!/usr/bin/env bash
# Regenerate the STLs from scad/adapter.scad (needs OpenSCAD + BOSL2; run via tools/build.sh or source tools/env.sh first).
set -euo pipefail
cd "$(dirname "$0")/.."
openscad -D 'part="adapter"' -o stl/adapter.stl scad/adapter.scad
openscad -D 'part="coupon"'  -o stl/fit-test-coupon.stl scad/adapter.scad
