#!/usr/bin/env bash
# Rebuild the artwork and every printable part. Run from anywhere: ./build.sh
#
# Needs python3 and OpenSCAD. The first run makes .venv/ here with shapely and
# matplotlib, for art.py. If the bambu_mcp export wrapper is present, parts go
# through it (rendered, linted, recorded); otherwise plain OpenSCAD renders
# them. Only the body and the gauge are linted: an inlay layer is dozens of
# separate islands by design.
set -euo pipefail
cd "$(dirname "$0")"

OPENSCAD=$(command -v openscad || echo /opt/homebrew/bin/openscad)
MCP="$HOME/Projects/mcp-bambu/.venv/bin/python"
[ -x .venv/bin/python ] || { python3 -m venv .venv && .venv/bin/pip install -q shapely matplotlib; }
.venv/bin/python art.py

for p in body text bubbles mark_silver mark_red gauge; do
    out="flushed_$p.stl"
    echo "==> $out"
    rm -f "$out"   # never let a failed render leave the previous STL behind
    if [ -x "$MCP" ]; then
        lint="--no-lint"; case $p in body|gauge) lint="" ;; esac
        "$MCP" -m bambu_mcp.export switchplate.scad -o "$out" -D part="$p" \
            --layer-height 0.2 --printer p1s $lint 2>&1 | grep -v '^rendering' || true
    else
        "$OPENSCAD" --render -D "part=\"$p\"" -o "$out" switchplate.scad
    fi
    [ -s "$out" ] || { echo "FAILED: $out"; exit 1; }
done
