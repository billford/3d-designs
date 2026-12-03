"""Weld an STL onto the 3-decimal grid that the lint and slicers round to, and
prove every edge is then shared by exactly two triangles.

    python weld_stl.py part.stl          # rewrites it in place, binary

Why: the knight's hulls cross at shallow angles, and OpenSCAD's boolean
leaves vertex pairs under 0.001mm apart. They are exact, but rounded to
3dp they merge, and the lint counted 22 edges each seen 4 times
(DESIGN-NOTES, "Near-neighbour vertices", 2026-11-06). Same job as
Dragon Egg Box/box.py's weld(), for an STL from OpenSCAD.
"""
import re
import sys

import numpy as np


def read_stl(path):
    d = open(path, "rb").read()
    if d[:5] == b"solid" and b"facet" in d[:400]:
        return np.array(re.findall(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", d), float).reshape(-1, 3, 3)
    n = int(np.frombuffer(d[80:84], np.uint32)[0])
    return np.frombuffer(d[84:], dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")], count=n)["v"].astype(float)


def weld(tri, places=3):
    V, inv = np.unique(np.round(tri.reshape(-1, 3), places), axis=0, return_inverse=True)
    F = inv.reshape(-1, 3)
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), axis=1)
    _, counts = np.unique(e, axis=0, return_counts=True)
    bad = int((counts != 2).sum())
    assert bad == 0, f"{bad} edges not shared by exactly two triangles at {places}dp"
    return V[F]


def write_stl(tri, path):
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    rec = np.zeros(len(tri), dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")])
    rec["n"], rec["v"] = n, tri
    with open(path, "wb") as f:
        f.write(b"\0" * 80 + np.uint32(len(tri)).tobytes() + rec.tobytes())


if __name__ == "__main__":
    for p in sys.argv[1:]:
        before = read_stl(p)
        tri = weld(before)
        write_stl(tri, p)
        print(f"{p}: welded, {len(before) - len(tri)} collapsed triangles dropped, watertight at 3dp")
