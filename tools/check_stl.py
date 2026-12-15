#!/usr/bin/env python3
"""Printability check for STLs that are already in print orientation (z=0 is the bed).

For each file it reports and checks:
  - watertight mesh
  - sits on the bed (zmin ~ 0)
  - fits the Bambu A1 bed (256 x 256 x 256 mm)
  - support-free: slicing at 0.2 mm, the area of each layer that is NOT over the
    previous layer (grown by 0.22 mm) must stay under --max-unsupported mm2.
    Short horizontal holes and bridges show up here as a few mm2; review those, don't panic.
  - filament estimate (PETG, 1.27 g/cm3, ~55 % of solid volume at 4 walls / 30 % infill)

Usage: tools/check_stl.py <files...> [--max-unsupported 1.0]
Exit code 1 if any file fails. Promoted from bresser-scope-camera-mount/tools/check_printable.py.
"""
import argparse, sys
import numpy as np, trimesh
from shapely.geometry import Polygon

LAYER, GROW = 0.2, 0.22
BED = (256.0, 256.0, 256.0)
DENSITY, FILL = 1.27, 0.55


def slice_poly(mesh, z):
    s = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    if s is None:
        return None
    poly = None
    for loop in s.discrete:
        if len(loop) < 4:
            continue
        pg = Polygon(loop[:, :2]).buffer(0)
        poly = pg if poly is None else poly.symmetric_difference(pg)  # even-odd -> holes
    return poly


def check(path, max_unsup):
    m = trimesh.load(path, force="mesh")
    (x0, y0, z0), (x1, y1, z1) = m.bounds
    size = (x1 - x0, y1 - y0, z1 - z0)
    worst, worst_z, prev = 0.0, 0.0, None
    for z in np.arange(z0 + LAYER / 2, z1, LAYER):
        cur = slice_poly(m, z)
        if cur is None or cur.is_empty:
            prev = None
            continue
        if prev is not None:
            a = cur.difference(prev.buffer(GROW)).area
            if a > worst:
                worst, worst_z = a, z
        prev = cur
    grams = abs(m.volume) / 1000 * DENSITY * FILL
    problems = []
    if not m.is_watertight:
        problems.append("not watertight")
    if abs(z0) > 0.05:
        problems.append(f"zmin={z0:.2f} (not on bed)")
    if any(s > b for s, b in zip(size, BED)):
        problems.append("larger than A1 bed")
    if worst > max_unsup:
        problems.append(f"unsupported {worst:.1f} mm2 @ z={worst_z:.1f}")
    status = "OK" if not problems else "CHECK: " + "; ".join(problems)
    print(f"{path}: {size[0]:.0f}x{size[1]:.0f}x{size[2]:.0f} mm, ~{grams:.0f} g -> {status}")
    return not problems


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--max-unsupported", type=float, default=1.0)
    a = ap.parse_args()
    results = [check(f, a.max_unsupported) for f in a.files]
    sys.exit(0 if all(results) else 1)
