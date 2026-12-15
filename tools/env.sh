# Source this before running OpenSCAD by hand:  source tools/env.sh
# Points OpenSCAD at the repo's pinned libraries and picks a headless wrapper for PNG renders.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_ROOT
case ":${OPENSCADPATH:-}:" in
  *":$REPO_ROOT/lib:"*) ;;
  *) export OPENSCADPATH="$REPO_ROOT/lib${OPENSCADPATH:+:$OPENSCADPATH}" ;;
esac
# PNG export needs a display; on a headless box wrap openscad in xvfb-run.
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
  export OPENSCAD_PNG="xvfb-run -a openscad"
else
  export OPENSCAD_PNG="openscad"
fi
