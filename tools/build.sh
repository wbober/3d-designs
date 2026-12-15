#!/usr/bin/env bash
# Rebuild a project's STLs by running its own build script.
#   tools/build.sh <project>    e.g. tools/build.sh bresser-pan-tilt-head
#   tools/build.sh all
# Convention: every project has tools/build_stl.sh or tools/build_stl.py that writes into its stl/.
set -euo pipefail
source "$(dirname "$0")/env.sh"
cd "$REPO_ROOT"

build_one() {
  local p="${1%/}"
  if   [ -x "$p/tools/build_stl.sh" ]; then echo "== $p (build_stl.sh)"; "$p/tools/build_stl.sh"
  elif [ -f "$p/tools/build_stl.py" ]; then echo "== $p (build_stl.py)"; python3 "$p/tools/build_stl.py"
  else echo "!! $p has no tools/build_stl.sh or tools/build_stl.py" >&2; return 1; fi
}

[ $# -eq 1 ] || { echo "usage: $0 <project>|all" >&2; exit 2; }
if [ "$1" = all ]; then
  for d in */; do
    if [ -d "$d/stl" ]; then build_one "$d"; fi
  done
else
  build_one "$1"
fi
