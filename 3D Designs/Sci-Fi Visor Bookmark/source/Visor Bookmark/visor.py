"""VISOR bookmark: the visor seen straight on, sitting above the top of the
pages like a pair of glasses, on a stem that goes down into the book.

Draws the art in 2D (mm, y pointing DOWN, like an SVG), then writes
visor_geom.scad, which visor.scad turns into the printable parts:

    .venv/bin/python visor.py          # visor_geom.scad + view_visor.png

The plate is black, and it shows through as the dark gaps between the slats.
Silver (frame) and gold (slats, temple studs) are flush 0.6mm inlays in the
top layers, the method proven on the Halloween bookmarks (DESIGN-NOTES,
2026-10-05: 0.55mm lines and 0.35mm gaps printed clean as inlays).
"""
import math
import sys

from shapely import affinity
from shapely.geometry import Point, Polygon, box
from shapely.ops import unary_union

EMPTY = Polygon()

# ------------------------------------------------------------------ sizes
W = 112          # the visor, end to end (the temple studs stick out past it)
CX = W / 2
VH = 28          # the visor's height
RIM_T = 6.0      # silver brow along the top
RIM_B = 4.5      # silver rim along the bottom
END = 7.0        # silver temple blocks at each end
NOSE_W = 22      # the arch over the nose, where the stem joins
NOSE_H = 7
STUD_R = 4.2     # gold temple studs, half outside the ends
GROOVE = 0.6     # the black line along the brow, as on the prop's raised edge
STEM_W = 34      # goes into the book; a paperback page is ~105mm wide
STEM_L = 150     # below the visor
STEM_R = 5
BORDER = 0.9     # silver line round the stem
HALO = 0.5       # black gap between touching silver and gold
# slats: evenly spaced in ANGLE round a curved band, so they bunch toward the
# ends and the flat print reads as wrapping round a head
SLATS = 50
WRAP = math.radians(60)
SLAT_FILL = 0.6  # gold share of each pitch
MIN_LINE, MIN_GAP = 0.55, 0.35   # the inlay limits proven on the Halloween bookmarks


def rbox(x0, y0, x1, y1, r):
    return box(x0 + r, y0 + r, x1 - r, y1 - r).buffer(r, quad_segs=12)


def draw():
    nose = Point(CX, VH).buffer(1, quad_segs=24)
    nose = affinity.scale(nose, NOSE_W / 2, NOSE_H)            # half-ellipse above the bottom edge
    band = rbox(0, 0, W, VH, 3).difference(nose)
    studs = unary_union([Point(x, VH / 2).buffer(STUD_R, quad_segs=24) for x in (0, W)])
    # the stem starts above the nose arch, so the arch is black (the nose) and joined
    stem = rbox(CX - STEM_W / 2, VH - NOSE_H - 1, CX + STEM_W / 2, VH + STEM_L, STEM_R)
    outline = unary_union([band, studs, stem]).buffer(0)

    # silver: the band minus its window, the temple blocks
    window = box(END, RIM_T, W - END, VH).difference(nose.buffer(RIM_B, quad_segs=24))
    window = window.intersection(box(END, RIM_T, W - END, VH - RIM_B))
    groove = box(END - 1.5, 2.4, W - END + 1.5, 2.4 + GROOVE)
    silver = band.difference(window).difference(groove)

    # gold slats in the window, rounded ends like the rods on the prop
    R = (W / 2 - END - 1.0) / math.sin(WRAP)
    gold = []
    worst = (9, 9)
    for i in range(SLATS):
        t = -WRAP + (i + 0.5) * 2 * WRAP / SLATS
        pitch = R * math.cos(t) * 2 * WRAP / SLATS
        w = pitch * SLAT_FILL
        worst = min(worst, (w, pitch - w))
        x = CX + R * math.sin(t)
        gold.append(box(x - w / 2, RIM_T + 1.2, x + w / 2, VH - RIM_B - 1.2).buffer(w / 2 * 0.99, quad_segs=6)
                    .intersection(box(x - w / 2, 0, x + w / 2, VH)))
    assert worst[0] >= MIN_LINE and worst[1] >= MIN_GAP, f"end slats too fine: {worst}"
    gold = unary_union(gold).intersection(window.buffer(-0.6))
    gold = unary_union([gold, studs])
    silver = silver.difference(studs.buffer(HALO, quad_segs=24))

    # a silver line round the stem, clear of the visor
    sb = stem.intersection(box(0, VH - 10, W, VH + STEM_L + 1))
    ring = sb.buffer(-1.5).difference(sb.buffer(-1.5 - BORDER))
    silver = unary_union([silver, ring.intersection(box(0, VH + 3, W, VH + STEM_L))])

    layers = {}
    for name, g in (("silver", silver), ("gold", gold)):
        r = MIN_GAP / 2   # drop slivers the printer can't lay down
        layers[name] = g.buffer(-r, quad_segs=6).buffer(r, quad_segs=6).intersection(outline).buffer(0)
    return outline, layers


def _polys(g):
    return [g] if isinstance(g, Polygon) else [p for p in getattr(g, "geoms", []) if isinstance(p, Polygon)]


def scad_poly(g, H):
    out = []
    for p in _polys(g):
        if p.is_empty or p.area < 0.05:
            continue
        p = p.simplify(0.02)
        pts, paths = [], []
        for ring in [p.exterior, *p.interiors]:
            xy = list(ring.coords)[:-1]
            paths.append(list(range(len(pts), len(pts) + len(xy))))
            pts += [[round(x, 3), round(H - y, 3)] for x, y in xy]
        out.append("polygon(points=%s, paths=%s);" % (pts, paths))
    return "\n".join(out)


def write_scad(outline, layers, path):
    minx, miny, maxx, maxy = outline.bounds
    H = maxy                                    # scad y = H - y, so the stem's foot is at y 0
    pocket = unary_union(list(layers.values())).buffer(0.02, quad_segs=4)   # no pinch edges where inlays touch
    with open(path, "w") as f:
        f.write("// generated by visor.py - edit the python, not this file\n")
        f.write(f"geom_h = {H:.3f};       // overall height, stem foot at y 0\n")
        f.write(f"geom_stem_x = {CX:.3f};  // the stem's center line\n\n")
        for name, g in (("outline2d", outline), ("silver2d", layers["silver"]),
                        ("gold2d", layers["gold"]), ("pocket2d", pocket)):
            f.write(f"module {name}() {{\n{scad_poly(g, H)}\n}}\n\n")


def render(outline, layers, path, scale=10):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import PathPatch
    from matplotlib.path import Path as MPath
    minx, miny, maxx, maxy = outline.bounds
    fig = plt.figure(figsize=((maxx - minx + 8) * scale / 100, (maxy - miny + 8) * scale / 100), dpi=100)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(minx - 4, maxx + 4); ax.set_ylim(maxy + 4, miny - 4); ax.axis("off")
    fig.patch.set_facecolor("#e8e4dc")
    for g, c in ((outline, "#161616"), (layers["silver"], "#9a9ea3"), (layers["gold"], "#c9a227")):
        verts, codes = [], []
        for p in _polys(g):
            for ring in [p.exterior, *p.interiors]:
                xy = list(ring.coords)
                verts += xy
                codes += [MPath.MOVETO] + [MPath.LINETO] * (len(xy) - 2) + [MPath.CLOSEPOLY]
        if verts:
            ax.add_patch(PathPatch(MPath(verts, codes), facecolor=c, edgecolor="none"))
    fig.savefig(path, facecolor=fig.get_facecolor())
    plt.close(fig)


if __name__ == "__main__":
    outline, layers = draw()
    write_scad(outline, layers, "visor_geom.scad")
    render(outline, layers, "view_visor.png")
    b = outline.bounds
    print(f"outline {b[2] - b[0]:.1f} x {b[3] - b[1]:.1f} mm;",
          {k: f"{v.area:.0f} mm2" for k, v in layers.items()}, file=sys.stderr)
