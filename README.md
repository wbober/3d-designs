# 3d-designs

Wojciech's 3D-printable designs. Each folder is one project with its OpenSCAD source, print-ready STLs and instructions.

| Project | What |
|---|---|
| [bike-lamp-clamp](bike-lamp-clamp) | Handlebar clamp with a T-slot for a bike lamp |
| [bresser-pan-tilt-head](bresser-pan-tilt-head) | Motorised pan-tilt head for the Bresser 20-60 scope, Pi Zero driven |
| [bresser-scope-camera-mount](bresser-scope-camera-mount) | Pi camera and iPhone mounts for the Bresser scope eyepiece |
| [karcher-wd3-g34-adapter](karcher-wd3-g34-adapter) | Kärcher WD3 vacuum to G3/4 thread adapter, for blowing out a sprinkler system |

## Working on the designs

Your machine needs only **git** and **Docker** (OrbStack, Docker Desktop or Colima). `tools/run` runs every tool inside the repo's container image, which builds on first use:

```sh
git clone --recurse-submodules https://github.com/wbober/3d-designs && cd 3d-designs
tools/run tools/build.sh bresser-pan-tilt-head
tools/run tools/check_stl.py bresser-pan-tilt-head/stl/*.stl
```

If OpenSCAD and the Python tools are already installed, `tools/run` uses them directly. The full setup is also available as a dev container (VS Code / Cursor: "Reopen in Container", or GitHub Codespaces), with Claude Code included, and as `./setup.sh` for Debian/Ubuntu.

### With Claude Code
- **Desktop app on your Mac:** open the repo folder. Claude follows `CLAUDE.md` and runs builds through `tools/run`, so only Docker is needed.
- **Desktop app on a homelab machine with Docker:** clone the repo there. In the Desktop app, choose New environment → SSH → Add SSH connection, enter `user@homelab`, and pick the repo folder. Claude Code and `tools/run` then run on the homelab. The machine needs an SSH server with SFTP and an x86_64 or arm64 CPU; the Desktop app installs Claude Code there itself. Pointing your Mac's Docker at the homelab (`DOCKER_HOST=ssh://...`) does **not** work, because the container can't see your Mac's files. `tools/run` refuses that setup.
- **Cloud (claude.ai/code, phone):** in the environment settings, set the setup script to the contents of `setup-cloud.sh`, so the tools are installed once and cached.

For the OpenSCAD desktop app, point it at the pinned library: start it with `OPENSCADPATH=<repo>/lib`, or copy `lib/BOSL2` into OpenSCAD's library folder (File → Show Library Folder).

Instructions for coding agents are in [CLAUDE.md](CLAUDE.md).
