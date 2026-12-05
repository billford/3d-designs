"""Weld an STL in place to the 3-decimal grid that mesh checkers and slicers
round to, and prove every edge is then shared by exactly two triangles.

    python weld_stl.py lid_hand.stl       # rewrites it in place, binary; needs numpy

Why: the hand is dozens of hulls unioned at shallow angles, and the boolean
leaves vertex pairs under 0.001 mm apart. They're exact, but at 3dp they merge,
and a mesh check counted 22 edges shared 4 or 6 times. Welding moves each
vertex by under 0.0005 mm and joins those edges.
"""
import argparse
import struct
import sys
from pathlib import Path

import numpy as np


def load(p: Path) -> np.ndarray:
    b = p.read_bytes()
    if b[:5] == b"solid" and b"facet" in b[:300]:
        v = [list(map(float, l.split()[1:])) for l in b.decode().splitlines() if l.strip().startswith("vertex")]
        return np.array(v).reshape(-1, 3, 3)
    n = struct.unpack("<I", b[80:84])[0]
    a = np.frombuffer(b[84:84 + n * 50], dtype=np.dtype([("n", "<3f4"), ("v", "<9f4"), ("a", "<u2")]))
    return a["v"].reshape(-1, 3, 3).astype(float)


def weld(tri: np.ndarray, places: int = 3) -> np.ndarray:
    V, inv = np.unique(np.round(tri.reshape(-1, 3), places), axis=0, return_inverse=True)
    F = inv.reshape(-1, 3)
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), axis=1)
    _, counts = np.unique(e, axis=0, return_counts=True)
    bad = int((counts != 2).sum())
    if bad:
        sys.exit(f"{bad} edges not shared by exactly two triangles at {places}dp: weld can't fix this mesh")
    return V[F]


def write(tri: np.ndarray, p: Path) -> None:
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    rec = np.zeros(len(tri), dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")])
    rec["n"], rec["v"] = n, tri
    p.write_bytes(b"\0" * 80 + np.uint32(len(tri)).tobytes() + rec.tobytes())


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("stl", type=Path)
    a = ap.parse_args()
    tri = weld(load(a.stl))
    write(tri, a.stl)
    print(f"welded {a.stl.name}: {len(tri)} triangles, watertight at 3dp")


if __name__ == "__main__":
    main()
