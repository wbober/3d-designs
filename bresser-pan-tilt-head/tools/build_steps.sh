#!/usr/bin/env bash
# Re-render images/steps/step1..9.png for ASSEMBLY.md (run from the repo root via tools/run).
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p bresser-pan-tilt-head/images/steps
for s in 1 2 3 4 5 6 7 8 9; do
  case $s in 1|2|3|4) cam="300,-260,200,0,0,10";; 5) cam="380,-330,260,0,0,40";; 6) cam="300,-300,200,0,0,60";; *) cam="440,-380,300,0,0,100";; esac
  tools/render.sh bresser-pan-tilt-head/scad/assembly_steps.scad bresser-pan-tilt-head/images/steps/step$s.png \
    -D 'part="none"' -D tilt_view=0 -D pan_view=0 -D "step=$s" --camera=$cam
done
