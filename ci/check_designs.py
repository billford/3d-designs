#!/usr/bin/env python3
"""Prove that the published STLs come from the published sources.

    python ci/check_designs.py                 # every design
    python ci/check_designs.py --since REF     # only designs changed since a git ref
    python ci/check_designs.py "Wolf Fidget"   # by name

Needs numpy and a 2026 OpenSCAD (the sources use fonts and speed the 2021
release lacks). Three designs also need ci/requirements.txt.

ci/renders.json says which source and part make each STL:
  scad, part, who   the file to render and its -D values
  run               a script that writes shapes the .scad needs, run first
  clean             a mesh cleaner the design's build.sh runs on the render
  tol               volume allowance in mm3, if not 0.5. The bookmarks' lettering
                    is in Georgia, which Linux lacks, so they fall back to DejaVu
Everything is built in a temporary copy of the design. For every STL:
  - it must have an entry there, so a new one can't go unchecked
  - the mesh must be closed: every edge shared by an even number of faces
  - a fresh render must match it in volume and size
Rendering also runs each model's own assert() checks.
"""
import argparse
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
DESIGNS = ROOT / "3D Designs"
OPENSCAD = os.environ.get("OPENSCAD", "openscad").split()
SIZE_TOL = 0.02    # mm. Some STLs are welded onto a 0.001 mm grid after rendering


def load(path):
    b = path.read_bytes()
    if b[:5] == b"solid" and b"facet" in b[:300]:
        v = [l.split()[1:4] for l in b.decode().splitlines() if l.strip().startswith("vertex")]
        return np.array(v, float).reshape(-1, 3, 3)
    n = struct.unpack("<I", b[80:84])[0]
    rec = np.frombuffer(b[84:84 + n * 50], np.dtype([("n", "<3f4"), ("v", "<9f4"), ("a", "<u2")]))
    return rec["v"].reshape(-1, 3, 3).astype(float)


def measure(t):
    volume = np.einsum("ij,ij->i", t[:, 0], np.cross(t[:, 1], t[:, 2])).sum() / 6
    p = t.reshape(-1, 3)
    return volume, p.min(0), p.max(0)


def open_edges(t):
    _, i = np.unique(np.round(t.reshape(-1, 3), 4), axis=0, return_inverse=True)
    f = i.reshape(-1, 3)
    f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
    e = np.sort(np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1)
    return int((np.unique(e, axis=0, return_counts=True)[1] % 2).sum())


def check(job):
    design, name, how, tmp = job
    here = Path(tmp) / design
    shipped = load(here / "stl" / name)
    if not len(shipped):
        return "empty STL"
    n = open_edges(shipped)
    if n:
        return f"mesh is not closed: {n} open edges"
    out = Path(tmp) / f"{design}_{name}".replace("/", "_")    # beside the copies, so names can't clash
    cmd = [*OPENSCAD, "--render", "-q", "-o", str(out)]
    for k in ("who", "part"):
        if k in how:
            cmd += ["-D", f'{k}="{how[k]}"']
    try:
        p = subprocess.run([*cmd, str(here / how["scad"])], capture_output=True, text=True, timeout=1200)
    except subprocess.TimeoutExpired:
        return "render took over 20 minutes"
    # OpenSCAD exits 0 after a failed assert() if anything else made geometry
    if p.returncode or not out.exists() or "ERROR:" in p.stderr:
        return "the source does not render: " + (p.stderr.strip()[-500:] or "OpenSCAD gave no reason")
    if "clean" in how:
        p = subprocess.run([sys.executable, str(here / how["clean"]), str(out)], capture_output=True, text=True)
        if p.returncode:
            return f"{how['clean']} refused it: {(p.stdout + p.stderr).strip()[-500:]}"
    (v1, lo1, hi1), (v2, lo2, hi2) = measure(load(out)), measure(shipped)
    off = max(np.abs(lo1 - lo2).max(), np.abs(hi1 - hi2).max())
    if abs(v1 - v2) > max(how.get("tol", 0.5), 1e-4 * abs(v2)) or off > SIZE_TOL:
        return f"does not match its source: {v2:.1f} mm3 shipped, {v1:.1f} rendered; size off by {off:.3f} mm"
    return None


def changed(since):
    """Designs touched since `since`, or all of them if the checks changed."""
    r = subprocess.run(["git", "diff", "--name-only", "-z", since, "HEAD"], cwd=ROOT, capture_output=True, text=True)
    if r.returncode:
        return None      # unknown ref (first push, rewritten branch): check everything
    paths = r.stdout.split("\0")
    if any(p.startswith(("ci/", ".github/workflows/designs")) for p in paths):
        return None
    return {p.split("/")[1] for p in paths if p.startswith("3D Designs/") and p.count("/") > 1}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("names", nargs="*")
    ap.add_argument("--since")
    args = ap.parse_args()
    book = json.loads((ROOT / "ci" / "renders.json").read_text())
    here = sorted(d.name for d in DESIGNS.iterdir() if d.is_dir())
    todo = args.names or here
    if args.since and not args.names:
        only = changed(args.since)
        todo = here if only is None else [d for d in here if d in only]
    unknown = set(todo) - set(here)
    if unknown:
        sys.exit(f"no such design: {', '.join(sorted(unknown))}")

    bad, jobs = [], []
    with tempfile.TemporaryDirectory() as tmp:
        for d in todo:
            stls = {str(p.relative_to(DESIGNS / d / "stl")) for p in (DESIGNS / d / "stl").rglob("*.stl")}
            listed = book.get(d, {})
            bad += [f"{d}/{s}: not in ci/renders.json - say which source and part make it" for s in sorted(stls - set(listed))]
            bad += [f"{d}/{s}: in ci/renders.json but not published" for s in sorted(set(listed) - stls)]
            shutil.copytree(DESIGNS / d, Path(tmp) / d, ignore=shutil.ignore_patterns("images"))
            for how in listed.values():     # a script may write its .scad into a folder build.sh makes
                (Path(tmp) / d / how["scad"]).parent.mkdir(parents=True, exist_ok=True)
            for script, *rest in sorted({tuple(h["run"]) for h in listed.values() if "run" in h}):
                script = Path(tmp) / d / script
                p = subprocess.run([sys.executable, script.name, *rest], cwd=script.parent, capture_output=True, text=True)
                if p.returncode:
                    bad.append(f"{d}: {script.name} failed: {p.stderr.strip()[-500:]}")
            jobs += [(d, s, listed[s], tmp) for s in sorted(stls & set(listed))]
        print(f"{len(todo)} designs, {len(jobs)} STLs", flush=True)
        with ThreadPoolExecutor(os.cpu_count()) as ex:
            for (d, s, *_), err in zip(jobs, ex.map(check, jobs)):
                print(f"  {'FAIL' if err else 'ok  '} {d}/{s}", flush=True)
                if err:
                    bad.append(f"{d}/{s}: {err}")
    if bad:
        sys.exit(f"\n{len(bad)} problem(s):\n" + "\n".join(f"  - {b}" for b in bad))


if __name__ == "__main__":
    main()
