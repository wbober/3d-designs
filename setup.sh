#!/usr/bin/env bash
# One-shot toolchain setup for Debian/Ubuntu machines without Docker
# (cloud agent sessions, CI runners, a fresh Linux box).
# Inside the dev container this has already been done by the Dockerfile.
set -euo pipefail
cd "$(dirname "$0")"

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

if ! command -v openscad >/dev/null || ! command -v xvfb-run >/dev/null; then
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq openscad xvfb python3-pip git >/dev/null
fi

pip3 install -q -r requirements.txt 2>/dev/null \
  || pip3 install -q --break-system-packages -r requirements.txt

# Pinned libraries (BOSL2) live in lib/ as git submodules
git submodule update --init --recursive

echo "OK: $(openscad --version 2>&1)  BOSL2 $(git -C lib/BOSL2 rev-parse --short HEAD)"
echo "Next: source tools/env.sh, then tools/build.sh <project> and tools/check_stl.py <project>/stl/*.stl"
