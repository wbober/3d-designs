# 3d-designs: instructions for agents

Wojciech's 3D-printable designs. One folder per project. Read this file, then the project's `PROJECT.md` (if it has one) before changing anything.

## Owner and working style
- Owner: Wojciech. Prints on a **Bambu A1** (256 × 256 × 256 mm bed). Default material **PETG** (PLA for quick first prototypes).
- **Present a plan before changing files.** Keep answers concise; use images and diagrams to explain designs.
- Treat measured values as data from the owner. Mark anything you assume as an assumption, in the SCAD comment and in `PROJECT.md`.
- Never break a working variant while building another (for example, keep the Pi version of the scope mount intact when working on the iPhone version).

## Design rules (hard)
- **Everything must print without supports.** 45° max overhang. Use teardrop or diamond horizontal holes, roofed slots, 45° corbels, blind pilot holes with a skin, and counterbores with a 45° step.
- STLs in `stl/` are **already in print orientation**: on the bed at z = 0, no rotation needed in the slicer.
- Bought parts should be easy to get (hardware store, AliExpress, Amazon). Avoid glue and heat inserts unless there's no alternative.
- Parametric OpenSCAD source is the truth. Put dimensions the owner may need to change at the top of the file.

## Repo layout
```
<project>/
  PROJECT.md        handoff for agents: measurements, decisions, print feedback, open items
  README.md         for people: what it is, BOM, printing, assembly
  scad/             OpenSCAD source (select parts with -D 'part="..."')
  stl/              print-ready parts, committed
  images/           renders used in the README
  tools/build_stl.sh or build_stl.py   rebuilds that project's stl/
  LICENSE           MIT
lib/BOSL2/          pinned git submodule; never edit, bump on purpose only
tools/              shared scripts (below)
```

## Environment
**Always run toolchain commands through `tools/run`** (OpenSCAD, `tools/build.sh`, `tools/check_stl.py`, `tools/render.sh`, Python that imports trimesh/manifold3d):
- If OpenSCAD and the Python tools are installed (dev container, cloud session, CI), `tools/run` runs the command directly.
- Otherwise it runs it inside the dev container image with Docker and the repo mounted. The image builds on first use (a few minutes) and rebuilds when `.devcontainer/Dockerfile` or `requirements.txt` change.
- File reading, editing and git stay on the host. Don't use `tools/run` for those.
- Each `tools/run` call is a fresh container. Write outputs inside the repo, not `/tmp`, or they vanish.
- The SessionStart hook (`.claude/settings.json` → `tools/session_start.sh`) fetches the BOSL2 submodule and reports which mode applies.

Setups:
| Where | Toolchain from |
|---|---|
| Claude desktop app or terminal on the owner's Mac | Docker via `tools/run` (OrbStack / Docker Desktop) |
| Claude desktop app SSH session to the owner's homelab | Docker on the homelab via `tools/run` |
| VS Code dev container (Claude Code installed in it) | The container itself |
| Claude Code cloud session | `setup-cloud.sh` as the environment's setup script (cached); the hook installs it if missing |
| CI | `setup.sh` |

`tools/env.sh` sets `OPENSCADPATH` to `lib/`, so `include <BOSL2/...>` resolves to the pinned copy; `tools/run` sources it for you.

## Commands
```sh
tools/run tools/build.sh <project>                 # rebuild one project's STLs (or: all)
tools/run tools/check_stl.py <project>/stl/*.stl   # watertight, on bed, fits A1, support-free, grams
tools/run tools/render.sh <file.scad> <project>/images/out.png -D 'part="assembly"' --camera=x,y,z,rx,ry,rz,dist
tools/run openscad -D 'part="base"' -o <project>/stl/base.stl <project>/scad/<file>.scad   # one part
tools/run bash                                     # shell with the toolchain
```
- `check_stl.py` flags any layer area over 1 mm² that isn't sitting on the layer below. Short horizontal holes and bridges show up as a few mm². Judge them, and record known flags in `PROJECT.md`, rather than chasing zero.
- Collisions between parts: intersect them in a scratch SCAD (`intersection() { a(); b(); }`), export, and check the result is empty or has zero volume.
- PNG renders need a display; `tools/env.sh` picks an `xvfb-run` wrapper (`$OPENSCAD_PNG`) when headless.

## Definition of done for a design change
1. Edit the SCAD, then `tools/run tools/build.sh <project>`.
2. `tools/run tools/check_stl.py` on the changed STLs; check collisions if parts move against each other.
3. Re-render any README image that no longer matches.
4. Update `PROJECT.md` (what changed, why, what's still unverified) and the README BOM if hardware changed.
5. Commit only that project's files. Don't commit STLs or images of other projects that a full rebuild happened to rewrite.

## Git
- Commit titles start with the project name in brackets: `[bresser-pan-tilt-head] Fix base orientation`. Repo-wide changes use `[repo]`.
- CI (`.github/workflows/build.yml`) rebuilds every project and posts a printability report on each push. The report doesn't fail the build, because some known flags are accepted.
