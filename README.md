# 3d-designs

Wojciech's 3D-printable designs. Each folder is one project with its OpenSCAD source, print-ready STLs and instructions.

| Project | What |
|---|---|
| [bike-lamp-clamp](bike-lamp-clamp) | Handlebar clamp with a T-slot for a bike lamp |
| [bresser-pan-tilt-head](bresser-pan-tilt-head) | Motorised pan-tilt head for the Bresser 20-60 scope, Pi Zero driven |
| [bresser-scope-camera-mount](bresser-scope-camera-mount) | Pi camera and iPhone mounts for the Bresser scope eyepiece |
| [karcher-wd3-g34-adapter](karcher-wd3-g34-adapter) | Kärcher WD3 vacuum to G3/4 thread adapter, for blowing out a sprinkler system |

## Working on the designs

Open the repo in its dev container (VS Code / Cursor: "Reopen in Container", or GitHub Codespaces), or run `./setup.sh` on a Debian/Ubuntu machine. Then:

```sh
git submodule update --init      # fetches the pinned BOSL2 library into lib/
source tools/env.sh
tools/build.sh bresser-pan-tilt-head
tools/check_stl.py bresser-pan-tilt-head/stl/*.stl
```

For the OpenSCAD desktop app, point it at the pinned library: start it with `OPENSCADPATH=<repo>/lib`, or copy `lib/BOSL2` into OpenSCAD's library folder (File → Show Library Folder).

Instructions for coding agents are in [CLAUDE.md](CLAUDE.md).
