#!/bin/bash
# Setup script for a Claude Code cloud environment (claude.ai/code -> environment -> Setup script).
# Paste this file's contents there (or "Choose file"). It runs as root on Ubuntu before Claude starts,
# and the result is cached, so later sessions start with the tools already installed.
# Keep the package list in sync with requirements.txt and .devcontainer/Dockerfile.
# The BOSL2 submodule is fetched per session by the SessionStart hook in .claude/settings.json.
set -e
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openscad xvfb xauth >/dev/null
pip install -q --break-system-packages numpy trimesh shapely manifold3d matplotlib pillow networkx scipy \
  || pip install -q numpy trimesh shapely manifold3d matplotlib pillow networkx scipy
openscad --version
