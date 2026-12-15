# Toolchain for wbober/3d-designs: OpenSCAD (CLI), xvfb for PNG renders, Python CAD/mesh tools.
# BOSL2 is NOT baked in: it comes from the lib/BOSL2 git submodule, so its version is pinned by the repo.
FROM mcr.microsoft.com/devcontainers/python:3.12-bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends openscad xvfb xauth \
 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt && rm /tmp/requirements.txt

# Libraries resolve from the repo's lib/ folder (workspace is mounted at /workspaces/3d-designs)
ENV OPENSCADPATH=/workspaces/3d-designs/lib
