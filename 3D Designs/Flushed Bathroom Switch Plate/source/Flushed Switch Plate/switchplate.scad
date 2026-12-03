// "Flushed?" bathroom switch plate: a 2-gang Decora plate, with "Flushed?"
// and a row of bubbles on a panel above the switches. Started 2026-11-30.
//
// The two switches don't sit at the same height: the smart switch (viewer's
// RIGHT) and the old rocker (viewer's LEFT) hold the plate's screw bosses at
// different distances from the wall, so a flat plate screwed to the smart
// switch alone stood ~1.9mm off the wall at the left edge (owner: "about 2.5
// credit cards", 2026-11-30). The plate tips like a lever about the right
// gang, so the step AT THE STRAP is that over ~1.4-1.8: about 1.1-1.3mm.
// The gauge settles the real number.
//
// How the step is built: the plate is `step` deeper than the Sherlock plate,
// the high gang's bosses are `step` shorter, and the low gang's screw heads
// sit `step` deeper in their holes. So both screws reach exactly as far past
// the plate as on the Sherlock plate, whose stock screws were a thread short
// without its head recess (2026-10-16). Shortening one gang's bosses alone
// left 3.6mm of boss under a 4.4mm countersink (assert, 2026-11-30).
//
// Each gang's opening, screws, countersinks and hollow are the Sherlock
// Double Switch Plate's, which fitted the owner's 2-gang box (2026-11-04).
//
// ONE PRINT of several parts, flush inlays on the face (load them together as
// ONE object, already in position):
//   body         - the plate, white
//   text         - "FLUSHED?", navy
//   bubbles      - the bubbles, aqua
//   mark_silver  - the BX mark's B, between the bottom screws
//   mark_red     - the BX mark's x
// The art is drawn by art.py into art.scad (owner's pick, 2026-11-30: the
// bubbles make the top edge, chunky navy lettering).
//
// SEPARATE TEST PRINT:
//   gauge      - one color: a plain standard plate with the step. Screw it
//                on; it must sit flat on the wall at both side edges.
//   view_plate, view_gauge - pictures. Never slice them.
//
// Print orientation: FACE DOWN, back up: the hollow opens upward, so nothing
// overhangs, and the countersinks are cones inside the overhang limit.

use <../Makers Mark/mark.scad>
include <art.scad>

part = "view_plate";    // body | text | bubbles | mark_silver | mark_red | gauge | view_plate | view_gauge

/* [The step: the one number this plate exists for] */
// How much further from the wall the viewer's LEFT switch's strap sits than
// the RIGHT switch's, in whole 0.2mm layers. Negative if it's the other way
// round. 0 is a flat plate, for two switches that sit level: most walls.
// The designer's own bathroom plate is step = 1.2 (printed 2026-12-02).
step = 0;

/* [The switches: the Sherlock double's, gauged 2026-10-16 and 2026-11-04] */
gang = 46.04;           // 1.812" between the gangs' centers
open_w = 33.3;          // Decora opening, 1.31" x 2.63"
open_h = 66.7;
open_fit = 0.15;        // per side: printed holes come out small
screw_c = 96.8;         // Decora plate screws, center to center (3-13/16")
screw_drop = 0;         // standard. The Sherlock plate's 1.0 (its own box) put the gauge's
                        // holes 1mm off here: only two screws would go in (2026-12-01). The
                        // owner's old standard plate took all four.
screw_d = 4.0;          // #6-32 clearance, with some slack: the positions here are not gauged yet
head_d = 7.0;           // #6-32 oval head plus clearance
cs_angle = 82;          // countersink, included angle, the screw's own
head_recess = 1.2;      // the head sits this far below the face (stock screws were short)
base_depth = 6.0;       // the Sherlock plate's wall-to-face depth; 6.0 sat flush
hollow_w = 58 + gang;   // clears both straps and their plaster ears
hollow_h = 108;
strap_gap = 1.2;        // the LOW gang's bosses stop this short of the wall

/* [Plate] */
face_t = 2.4;           // the face over the hollow: carries the countersinks
inlay = 0.6;            // 3 layers, face down: proven on the bookmarks. Navy is dark
                        // and the aqua sits on white, so neither looks tinted
panel_wall = 3.0;       // the rim left round the panel's hollow, at the top
boss_r = 4.5;
layer_h = 0.2;
// The door casing is a fraction of an inch to the right (photos 2026-11-30),
// so the plate is no wider than the standard 2-gang plate (4.56").
plate_w = 115.9;
plate_h = 114.3;        // standard 2-gang height (4.5"): the gauge's; art.py adds the panel
corner_r = 3;

/* [Makers mark] */
mark_w = 20;            // the red x is 9.0 mm3 at 18, and Studio rescales parts under ~9 (DESIGN-NOTES 2026-11-11)
mark_at = [0, -48.4];   // viewer's frame: centered between the bottom screws (heads at x +-23, r 3.5)

$fn = 64;

// ---- derived ----
depth = base_depth + abs(step);
ow = open_w + 2 * open_fit;
oh = open_h + 2 * open_fit;
cs_h = (head_d - screw_d) / 2 / tan(cs_angle / 2);
overhang_limit = atan(0.42 / (2 * layer_h));

assert(cs_angle / 2 <= overhang_limit,
    str("countersink wall is ", cs_angle / 2, " deg from vertical: over the ", overhang_limit, " limit"));
assert(abs(step / layer_h - round(step / layer_h)) < 1e-6, "step is not whole layers");
// every boss keeps 1.2mm below its countersink, and both screws reach the same
for (x = [-1, 1]) assert(recess(x) + cs_h + 1.2 <= boss_h(x),
    str("boss at x ", x, " is ", boss_h(x), "mm: too short for its countersink"));
assert(abs((boss_h(left_x) - recess(left_x)) - (boss_h(right_x) - recess(right_x))) < 1e-6,
    "the two gangs' screws don't reach the same distance");
assert(boss_r - head_d / 2 >= 0.8, "the boss's wall round the screw head is too thin");
assert(screw_c / 2 - boss_r >= oh / 2 + 1.2, "screw bosses run into the opening");
assert(gang - ow >= 1.2 * 4, str("only ", gang - ow, "mm between the two openings"));
assert(hollow_w / 2 >= gang / 2 + ow / 2 + 1.2 && hollow_h / 2 >= screw_c / 2 + screw_drop + boss_r, "hollow too small");
assert(plate_w / 2 - hollow_w / 2 >= 1.2, "the plate's side walls are under 1.2mm");
assert(abs(inlay / layer_h - round(inlay / layer_h)) < 1e-6, "inlay is not whole layers");
assert(face_t - inlay >= 1.2, "under 1.2mm of plate behind the inlays");
assert(mark_w / 2 <= gang / 2 - head_d / 2 - 1.2, "the mark runs into the bottom screw heads");

// ---- the plate, in the PRINT frame: face on the bed at z = 0, back at z = depth ----
// Turned over to face the wall's viewer, it flips left-right (about y), so the
// viewer's LEFT gang is at print x = +gang/2.
left_x = gang / 2;      // the old switch, viewer's left
right_x = -gang / 2;    // the smart switch, viewer's right
high_x = step >= 0 ? left_x : right_x;   // the gang whose strap sits further from the wall

screw_ys = [-(screw_c / 2 + screw_drop), screw_c / 2];   // bottom, top (y up)
gang_xs = [right_x, left_x];

module screw_holes() for (x = gang_xs, y = screw_ys) translate([x, y, 0]) {
    translate([0, 0, -1]) cylinder(d = screw_d, h = depth + 2);
    translate([0, 0, -0.01]) cylinder(d = head_d + 0.02, h = recess(x) + 0.02);
    translate([0, 0, recess(x)]) cylinder(d1 = head_d + 0.02, d2 = screw_d, h = cs_h + 0.01);
}

// boss height off the face, and how deep the screw head sits: the high gang's
// boss is `step` shorter; the low gang's head sits `step` deeper instead.
// (x = -1 / 1 in the asserts stands for the right / left gang)
function side(x) = x > 0 ? left_x : right_x;
function boss_h(x) = depth - strap_gap - (side(x) == high_x ? abs(step) : 0);
function recess(x) = head_recess + (side(x) == high_x ? 0 : abs(step));

// the hollow runs on up behind the lettering panel when there is one, to
// save plastic: the panel's rim still sits on the wall all round
module hollow(top = hollow_h / 2) difference() {
    translate([-hollow_w / 2, -hollow_h / 2, face_t]) cube([hollow_w, hollow_h / 2 + max(top, hollow_h / 2), depth]);
    for (x = gang_xs, y = screw_ys) translate([x, y, 0]) cylinder(r = boss_r, h = boss_h(x));
}

module opening() for (x = gang_xs) translate([x - ow / 2, -oh / 2, -1]) cube([ow, oh, depth + 2]);


module gauge2d() offset(r = corner_r) square([plate_w - 2 * corner_r, plate_h - 2 * corner_r], center = true);

module body(top = hollow_h / 2) difference() {
    linear_extrude(depth) children();
    hollow(top);
    opening();
    screw_holes();
}

// The art is drawn in the viewer's frame; printed face down, the plate is
// turned over left-right, so it is mirrored in x once, here.
module flipped() mirror([1, 0, 0]) children();
module at_mark() translate([-mark_at[0], mark_at[1], 0]) children();

module body_part() difference() {
    body(panel_top - panel_wall) flipped() outline2d();
    translate([0, 0, -1]) linear_extrude(inlay + 1) flipped() inlay2d();
    at_mark() bx_mark_pocket(mark_w, depth = inlay, face = "bottom");
}

module art(which) intersection() {
    linear_extrude(inlay) flipped() if (which == "text") text2d(); else bubbles2d();
    difference() { translate([-500, -500, -1]) cube([1000, 1000, 10]); opening(); screw_holes(); }
}

module mark(which) at_mark() bx_mark_inlay(mark_w, which, depth = inlay, face = "bottom");

if (part == "body") body_part();
else if (part == "text") art("text");
else if (part == "bubbles") art("bubbles");
else if (part == "mark_silver") mark("B");
else if (part == "mark_red") mark("x");
else if (part == "gauge") body() gauge2d();
else if (part == "view_gauge") rotate([0, 180, 0]) color("#e8e4dc") body() gauge2d();
else if (part == "view_plate") rotate([0, 180, 0]) {    // turned over, as on the wall
    color("#f7f3f0") body_part();
    color("#1b2a5c") art("text");
    color("#62c6dd") art("bubbles");
    color("#c0c0c0") mark("B");
    color("#C12E1F") mark("x");
}
else assert(false, str("unknown part ", part));
