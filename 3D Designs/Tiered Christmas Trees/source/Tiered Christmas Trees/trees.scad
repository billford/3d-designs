// Tiered Christmas Trees: three abstract stand-up trees, small, medium and
// large. Each is a stack of six-pointed tiers, twisted half a point per tier,
// green with red tips; a gold star pushes onto a peg on top. Started
// 2026-11-22.
//
// SEPARATE PRINTS, all on the P1S:
//   each tree: 1 object of 4 parts, loaded together (no supports, no brim)
//     tree_<size>_green, tree_<size>_red, tree_<size>_mark_silver, tree_<size>_mark_red
//   the stars: one file, yellow, printed flat:  stars_plate
//     (or one at a time: star_<size>)
//   <size> is small | medium | large.
// view_trees is a picture. Never slice it.
//
// The star is its own print so the tree stays two colors (and a star
// standing upright would have arms hanging flat); it slides onto the peg
// with the repo's proven 0.22mm clearance, no glue.

use <../Makers Mark/mark.scad>

part = "view_trees";  // tree_<size>_green | tree_<size>_red | tree_<size>_mark_silver | tree_<size>_mark_red | star_<size> | view_trees
size = "large";       // small | medium | large (for the tree_ and star_ parts above, it is read from `part`)

/* [Shape, at scale 1] */
R0     = 45;     // bottom tier's tip radius
tiers  = 5;
q      = 0.8;    // each tier this much the size of the one below
k      = 0.45;   // a tier's waist (top and bottom) to its tips
points = 6;
valley = 0.5;    // valley radius to tip radius
tip_r  = 1.5;    // tips rounded so they print, and do not prick
LIMIT  = 40;     // underside slope from vertical; 46.4 is the limit at 0.2mm
top_f  = 0.5;    // a tier's top rise to its underside rise
overlap = 0.6;   // tiers overlap the one below
red_f  = 0.12;   // the outer 12% of each tip is red
base_h = 4;

/* [Sizes] */
SCALES = [["small", 0.45], ["medium", 0.65], ["large", 0.86]];

/* [Peg and star] */
peg_w   = 3.0;   // square, set diamond-wise; fixed at every scale
peg_h   = 7;
clear   = 0.22;  // proven on the UFO dome's collar
finial  = 6;     // cone from the top tier to the peg
star_R  = 19;    // at scale 1
star_t  = 7;     // at the center; the hole needs it
star_edge = 2.4; // at the tips
collar_wall = 1.6; // round the peg hole on all sides. It was 1.07 at the sides and
                  // 0.75 over the roof with a fixed 7mm sleeve, and most of the
                  // 2026-11-24 batch spaghettied at the collar.

/* [stars_batch: one star per tree printed] */
n_large  = 11;   // 2026-11-24: the second batch, for Shredder's 11 large trees
n_medium = 0;
n_small  = 0;
star_gap = 10;   // between stars; 4 on the first batch, which lost stars to spaghetti

/* [Makers mark] */
mark_w = 18;     // the library's minimum is 17.07

layer = 0.2;
$fn = 48;

hole   = peg_w + 2 * clear;
hd     = hole / sqrt(2);                  // the diamond's half-diagonal
sleeve = 2 * (hd + collar_wall);          // the collar's width
hole_z = hd + collar_wall;                // the hole's center, above the bed
roof_z = hole_z + hd + collar_wall * sqrt(2);   // the ridge: the 45-degree roof sits collar_wall off the hole
function collar_len(r) = max(r + 4, peg_h + 1 + collar_wall);   // the hole ends inside the collar

function scale_of(n) = SCALES[search([n], SCALES)[0]][1];
function R_i(i) = R0 * pow(q, i);
function a_i(i) = R_i(i) * (1 - k) / tan(LIMIT);   // underside rise
function b_i(i) = top_f * a_i(i);
function pitch(i) = a_i(i) + b_i(i) - overlap;
function z_i(i) = i == 0 ? base_h : z_i(i - 1) + pitch(i - 1);   // at scale 1 (base is not scaled)
function tiers_for(n) = n == "small" ? 3 : n == "medium" ? 4 : tiers;

assert(LIMIT <= 46.4 - 4, "underside steeper than the 0.2mm limit allows, less a margin");
assert(k * R_i(1) <= k * R_i(0), "a tier must sit inside the top of the one below");

// A star's outline, counter-clockwise, each tip cut back `c` along its two
// edges so it is not a needle.
function unit(v) = v / norm(v);
function star_pts(R, n = points, v = valley, c = tip_r) =
    let(p = [for (j = [0 : 2 * n - 1]) let(a = 90 + j * 180 / n, r = j % 2 ? R * v : R) [r * cos(a), r * sin(a)]])
    [for (j = [0 : 2 * n - 1]) each (j % 2 ? [p[j]] :
        [p[j] + c * unit(p[(j + 2 * n - 1) % (2 * n)] - p[j]), p[j] + c * unit(p[(j + 1) % (2 * n)] - p[j])])];

// A closed solid through rings of equal length: rings[r] = [z, [[x, y]...]],
// each counter-clockwise from above. One polyhedron, no unions: unioning
// extrusions that met at a shared star left near-coincident edges.
module rings_solid(rings) {
    N = len(rings[0][1]); M = len(rings);
    polyhedron(
        points = [for (r = rings) for (q = r[1]) [q.x, q.y, r[0]]],
        faces = concat(
            [[for (i = [0 : N - 1]) i]],
            [[for (i = [N - 1 : -1 : 0]) (M - 1) * N + i]],
            [for (r = [0 : M - 2]) for (i = [0 : N - 1])
                let(j = (i + 1) % N) [r * N + j, r * N + i, (r + 1) * N + i, (r + 1) * N + j]]));
}

// One tier, at scale s: flares up at LIMIT to its tips, then slopes in to
// its waist again. linear_extrude's scale is radial, so the tips carry the
// steepest underside; the valleys are gentler.
module tier(i, s) {
    R = R_i(i) * s; a = a_i(i) * s; b = b_i(i) * s;
    rotate(i % 2 ? 180 / points : 0)
        rings_solid([[0, star_pts(R * k, c = tip_r * k)], [a, star_pts(R)], [a + b, star_pts(R * k, c = tip_r * k)]]);
}
function zs(i, s) = base_h + (z_i(i) - base_h) * s;
function top_z(n) = let(s = scale_of(n), t = tiers_for(n) - 1) zs(t, s) + (a_i(t) + b_i(t)) * s;
function base_r(n) = max(k * R0 * scale_of(n) * 1.1, 12);

module tree(n) {
    s = scale_of(n); t = tiers_for(n);
    cylinder(r = base_r(n), h = base_h + 0.5);
    for (i = [0 : t - 1]) translate([0, 0, zs(i, s)]) tier(i, s);
    // finial and peg
    tz = top_z(n); wr = k * R_i(t - 1) * s * valley;
    translate([0, 0, tz - 0.5]) cylinder(r1 = wr, r2 = peg_w * 0.75, h = finial + 0.5);
    translate([0, 0, tz + finial - 0.5]) rotate(45) translate([-peg_w / 2, -peg_w / 2, 0]) cube([peg_w, peg_w, peg_h + 0.5]);
}

// The red: each tier's tips beyond (1 - red_f) of its radius.
// `grow` moves the cut out: the green is cut 0.3 further out than the red,
// so the two overlap there. Cut on the same line they only touched, and
// each tree came out as up to 27 separate bodies (2026-11-22).
module red_zone(n, grow = 0) {
    s = scale_of(n);
    for (i = [0 : tiers_for(n) - 1]) translate([0, 0, zs(i, s)])
        difference() {
            cylinder(r = 2 * R0, h = (a_i(i) + b_i(i)) * s);
            translate([0, 0, -1]) cylinder(r = R_i(i) * s * (1 - red_f) + grow, h = 2 * R0, $fn = 96);
        }
}

module mark_spot() rotate(90) children();   // centered under the base

module tree_green(n) difference() { tree(n); red_zone(n, 0.3); mark_spot() bx_mark_pocket(mark_w, face = "bottom"); }
module tree_red(n) intersection() { tree(n); red_zone(n); }

// --- the star, printed flat: one point up (+y), back on the bed ----------
// Faceted: every face slopes up from the tips (star_edge) to the center
// (star_t), so none hangs.
module star(n) {
    s = scale_of(n); R = star_R * s; r = R * 0.42;
    difference() {
        union() {
            // one polyhedron: a center post and a ring of tips and valleys
            let(ring = [for (m = [0 : 9]) let(a = 90 + 36 * m, rr = m % 2 ? r : R) [rr * cos(a), rr * sin(a)]])
            polyhedron(
                points = concat([[0, 0, 0], [0, 0, star_t]],
                                [for (q = ring) [q.x, q.y, 0]], [for (q = ring) [q.x, q.y, star_edge]]),
                faces = concat(
                    [for (m = [0 : 9]) [0, 2 + m, 2 + (m + 1) % 10]],
                    [for (m = [0 : 9]) [1, 12 + (m + 1) % 10, 12 + m]],
                    [for (m = [0 : 9]) [2 + (m + 1) % 10, 2 + m, 12 + m, 12 + (m + 1) % 10]]));
            // the collar the peg goes into, between the two lower points:
            // flat underside, upright sides, a 45-degree roof
            translate([0, -r - 4, 0]) rotate([-90, 0, 0])
                linear_extrude(collar_len(r)) polygon([[-sleeve / 2, 0], [sleeve / 2, 0], [sleeve / 2, -(roof_z - sleeve / 2)], [0, -roof_z], [-sleeve / 2, -(roof_z - sleeve / 2)]]);
        }
        // diamond hole, its sides at 45 degrees, so its roof needs no bridge
        translate([0, -r - 4 - 0.01, hole_z]) rotate([-90, 0, 0]) rotate(45)
            translate([-hole / 2, -hole / 2, 0]) cube([hole, hole, peg_h + 1]);
    }
}

assert(collar_wall >= 1.2, str("the collar's walls round the peg hole are ", collar_wall, "mm; 1.2 is the minimum"));
assert(hole_z - hd >= 1.2, "the floor under the peg hole is under 1.2mm");

module by_part(p) {
    for (n = ["small", "medium", "large"]) {
        if (p == str("tree_", n, "_green")) tree_green(n);
        if (p == str("tree_", n, "_red")) tree_red(n);
        if (p == str("tree_", n, "_mark_silver")) mark_spot() bx_mark_inlay(mark_w, "B", face = "bottom");
        if (p == str("tree_", n, "_mark_red")) mark_spot() bx_mark_inlay(mark_w, "x", face = "bottom");
        if (p == str("star_", n)) star(n);
    }
}

for (n = ["small", "medium", "large"]) echo(n, tree_top = top_z(n), with_star = top_z(n) + finial + 2 * star_R * scale_of(n) * 0.95);

// Pictures of the set, one color each (view_trees_green / _red / _gold) so a
// renderer can color them; view_trees is all three together.
module view_set(c)
    for (x = [[-62, "small"], [0, "large"], [70, "medium"]]) translate([x[0], 0, 0]) {
        n = x[1];
        if (c == "green") tree_green(n);
        if (c == "red") tree_red(n);
        // the star in place, pushed down onto its peg
        if (c == "gold") translate([0, 0, top_z(n) + finial]) rotate([90, 0, 0])
            translate([0, star_R * scale_of(n) * 0.42 + 4, -hole_z]) star(n);
    }

if (part == "view_trees") { color("#1f8a3a") view_set("green"); color("#c12e1f") view_set("red"); color("gold") view_set("gold"); }
else if (part == "view_trees_green") view_set("green");
else if (part == "view_trees_red") view_set("red");
else if (part == "view_trees_gold") view_set("gold");
// All three stars in one file, spaced on the plate: one color, so one
// import and nothing for Studio's Arrange to move (which once threw parts
// off the plate).
else if (part == "stars_plate")
    for (x = [[-28, "small"], [0, "medium"], [34, "large"]]) translate([x[0], 0, 0]) star(x[1]);
// A star for every tree printed, in one file: large first, on a grid of the
// large star's cell, which fits the P1S and the H2D alike (2026-11-23: 8 + 11
// large, 10 medium, the small red one and the small green one).
else if (part == "stars_batch") {
    list = concat([for (i = [0 : n_large - 1]) "large"], [for (i = [0 : n_medium - 1]) "medium"],
                  [for (i = [0 : n_small - 1]) "small"]);
    R = star_R * scale_of("large");
    cw = 2 * R * sin(72) + star_gap;          // tip to tip, plus a gap
    ch = R * (1 + cos(36)) + star_gap;        // top point to the lower points
    cols = ceil(sqrt(len(list)));
    assert(cols * cw <= 230 && ceil(len(list) / cols) * ch <= 230, "stars_batch: more stars than a 256mm plate holds");
    for (k = [0 : len(list) - 1])
        translate([(k % cols - (cols - 1) / 2) * cw, (floor(k / cols) - (ceil(len(list) / cols) - 1) / 2) * ch, 0])
            star(list[k]);
}
else by_part(part);
