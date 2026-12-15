#!/usr/bin/env bash
# Claude Code SessionStart hook (see .claude/settings.json). Runs at the start of every session,
# local or cloud. Keeps it quick and quiet: its output goes into Claude's context.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}" || exit 0

# Pinned libraries
if [ ! -e lib/BOSL2/std.scad ]; then
  git submodule update --init --recursive >/dev/null 2>&1 || echo "session_start: could not fetch lib/BOSL2 submodule"
fi

# Cloud session without the environment setup script: install the toolchain once (slow, not cached).
if [ "${CLAUDE_CODE_REMOTE:-}" = "true" ] && ! command -v openscad >/dev/null 2>&1; then
  echo "session_start: OpenSCAD missing in this cloud session, running setup-cloud.sh (add it as the environment's setup script to cache this)."
  bash ./setup-cloud.sh >/dev/null 2>&1 || echo "session_start: setup-cloud.sh failed; run ./setup.sh manually"
fi

# Tell Claude how tool commands will run here.
if command -v openscad >/dev/null 2>&1; then
  echo "Toolchain: native ($(openscad --version 2>&1 | head -1)). tools/run runs commands directly."
elif command -v docker >/dev/null 2>&1; then
  echo "Toolchain: Docker. Prefix build/check/render/openscad commands with tools/run."
else
  echo "Toolchain: none found. Install Docker, or run ./setup.sh (Debian/Ubuntu)."
fi
exit 0
