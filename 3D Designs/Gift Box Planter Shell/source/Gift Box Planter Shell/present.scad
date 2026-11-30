// Gift Box Planter Shell: a wrapped gift box that a store-bought 9" round
// pot drops into - a shell for the pot, not a planter itself (owner named it,
// 2026-11-23; it began as "Christmas Present Planter"). Ribbon up the middle
// of each side, a lid line near the top, a bow in relief on the front of the
// lid. Started 2026-11-22, after the Christmas
// Grove (Cthulhu decorating himself) was dropped: "build a Christmas only
// theme instead".
//
// A cachepot, not self-watering: the pot drains into a sealed tray in the
// floor and sits clear of the runoff on ribs.
//
// PRINTED 2026-11-23 on the H2D, prime tower off, seam at the back: came out
// clean; light red stringing on one side, sanded off.
//
// SEPARATE PRINTS: 1 object of 4 parts, loaded together as one multi-color
// print on the H2D (it is too tall for the P1S). PLA in every color so they
// fuse; no supports, no brim.
//   present_box           - the box (white: the tree and garland round it are green)
//   present_ribbon        - ribbon and bow (red)
//   present_mark_silver   - BX mark inlays, under the floor
//   present_mark_red
// view_present is a picture. Never slice it.

use <../Makers Mark/mark.scad>

part = "view_present";  // present_box | present_ribbon | present_mark_silver | present_mark_red | view_present

/* [The pot it holds, measured 2026-11-22] */
pot_d = 229;     // 9", across the rim; the pot does not taper
pot_h = 229;     // 9", base to rim
clear = 4;       // each side: a cheap pot's rim is not round to 1mm, and it has to lift out
hide  = 6;       // box top above the pot's rim: the owner wants the rim hidden

/* [Box] */
wall    = 2.0;   // 5 loops at 0.42 fill it solid
floor_t = 2.0;   // 10 layers; the mark pocket takes 0.6 of it
corner  = 4;     // outer corner radius: a box, not a tub
rise    = 15;    // ribs the pot stands on; the runoff tray is under it
rib_t   = 2.4;
rib_gap = 40;    // between ribs, under the pot's base
rib_r   = 110;   // ribs stop inside this radius, so water runs round their ends

/* [Lid line] */
lid_h   = 78;    // tall enough to carry the bow, which sits on it
lid_out = 3.0;   // the lid's skirt stands this far proud of the box (2 hardly showed)
lid_ang = 40;    // its underside, from vertical

/* [Ribbon and bow] */
band_w  = 32;
band_t  = 1.6;   // proud of the box
band_in = 0.6;   // and this far into it, so the colors overlap
// The bow is sculpted on the front of the lid, not stood on the rim: standing,
// its loops could lean out only 42 deg and read as rabbit ears (2026-11-22).
bow_s   = 1.35;  // the owner asked for a bigger bow (2026-11-22): ~135mm across
bow_up  = 30;    // its center, below the rim
bow_t   = 2.5;   // loops and tails, proud of the ribbon
knot_t  = 3.5;   // the knot stands proud of the loops
hole_t  = 1.5;   // the loops' openings, recessed
taper   = 40;    // every relief edge, from vertical

/* [Makers mark] */
mark   = true;
mark_w = 24;

layer = 0.2;
LIMIT = 42;      // atan(0.42 / (2 * 0.2)) = 46.4 at 0.2mm, less a margin

$fn = 64;

inner = pot_d + 2 * clear;
W = inner + 2 * wall;
H = floor_t + rise + pot_h + hide;
lid_ch = lid_out / tan(lid_ang);           // height of the skirt's chamfer
y_front = -(W / 2 + lid_out + band_t);     // the ribbon's face on the lid

assert(lid_ang <= LIMIT, str("lid skirt underside ", lid_ang, " deg from vertical"));
assert(taper <= LIMIT, "relief taper");
assert(H <= 325, str("box ", H, "mm tall: over the H2D's 325"));
assert(20 * bow_s <= bow_up - 2 && (6 + 26 * cos(25)) * bow_s <= lid_h - bow_up - 2, "the bow must stay on the lid");
assert(49.5 * bow_s < W / 2 - 15, "the bow reaches round the corner");
assert(W + 2 * (lid_out + band_t) <= 320, "over the H2D's 320mm bed depth");
assert(rib_r < inner / 2 - 6, "ribs must stop short of the walls so water reaches the corners");
assert(wall >= 1.2 && rib_t >= 1.2, "thinner than prints reliably");

module rsq(s, r) offset(r = max(r, 0.01)) square(s - 2 * max(r, 0.01), center = true);

// The outside of the box, grown d sideways (negative shrinks).
// `over` runs it past the rim, for cutting.
module outer(d = 0, over = 0) {
    linear_extrude(H + over) rsq(W + 2 * d, corner + d);
    hull() {
        translate([0, 0, H - lid_h - lid_ch]) linear_extrude(0.01) rsq(W + 2 * d, corner + d);
        translate([0, 0, H - lid_h]) linear_extrude(lid_h + over) rsq(W + 2 * (lid_out + d), corner + lid_out + d);
    }
}

// The inside follows the lid out, so the wall jogs out at the skirt's angle
// and stays `wall` thick: a solid skirt put 1000g on the scale (2026-11-22).
module cavity() intersection() {
    outer(-wall, 1);
    translate([-W, -W, floor_t]) cube([2 * W, 2 * W, 2 * H]);
}

module ribs()
    for (y = [-2 * rib_gap : rib_gap : 2 * rib_gap]) {
        l = 2 * sqrt(rib_r * rib_r - y * y);
        translate([-l / 2, y - rib_t / 2, floor_t - 0.5]) cube([l, rib_t, rise + 0.5]);
    }

module band() {
    intersection() {
        union() {
            difference() { outer(band_t); outer(-band_in); }
            // under the floor too, as a real ribbon runs: it joins the four
            // bands into one piece, and they no longer share only the bow
            linear_extrude(band_in) rsq(W - 0.02, corner);
        }
        union() {
            cube([band_w, 2 * W, 3 * H], center = true);
            cube([2 * W, band_w, 3 * H], center = true);
        }
    }
}

// A convex 2D shape raised t, its sides drafted at `taper` so nothing
// hangs; starts `sink` below its base so it overlaps what it sits on.
module raise(t, sink = 0.6)
    hull() {
        translate([0, 0, -sink]) linear_extrude(0.01) children();
        translate([0, 0, t - 0.01]) linear_extrude(0.01) offset(delta = -t * tan(taper)) children();
    }

// --- the bow, drawn in the lid's plane: x across, y up from its center ----
module lobe(s) hull() { translate([s * 8, 0]) circle(5); translate([s * 32, 6]) scale([1.25, 1]) circle(14); }
module lobe_hole(s) hull() { translate([s * 15, 1.5]) circle(1.5); translate([s * 33, 6]) scale([1.3, 1]) circle(7); }
module knot2d() offset(r = 3) offset(delta = -3) square([16, 18], center = true);
module tail(s) {   // two convex halves either side of the notch
    a = 25;  // off vertical
    top = [s * 2, -6]; L = 26; w = 11;
    p0 = top; p1 = top + [s * w, 0];
    d = L * [s * sin(a), -cos(a)];
    q0 = p0 + d; q1 = p1 + d;
    m = (q0 + q1) / 2 + [0, 5];   // the notch's inner point
    polygon([p0, p1, q1, m]);
    polygon([p0, m, q0]);
}

// Place a bow-plane shape on the ribbon's face, raised outward.
module on_front() translate([0, y_front, H - bow_up]) rotate([90, 0, 0]) children();

// Every piece sinks back through the ribbon into the lid's own face: where
// a tail spread wider than the ribbon and sank only into the ribbon, it stood
// clear of the lid, held where it crossed it - Studio's "floating
// cantilever" (2026-11-22).
module bow() on_front() {
    sink = band_t + band_in;
    for (s = [-1, 1]) {
        difference() {
            raise(bow_t, sink) scale(bow_s) lobe(s);
            translate([0, 0, bow_t + 0.01]) mirror([0, 0, 1]) raise(hole_t, 0) scale(bow_s) lobe_hole(s);
        }
        raise(bow_t, sink) scale(bow_s) tail(s);
    }
    raise(knot_t, sink) scale(bow_s) knot2d();
}

module ribbon() union() { band(); bow(); }

module box()
    difference() {
        union() { difference() { outer(); cavity(); } ribs(); }
        ribbon();
        if (mark) translate([W / 2 - 30, -W / 2 + 22, 0]) bx_mark_pocket(mark_w, face = "bottom");
    }

if (part == "present_box") box();
else if (part == "present_ribbon") ribbon();
else if (part == "present_mark_silver") translate([W / 2 - 30, -W / 2 + 22, 0]) bx_mark_inlay(mark_w, "B", face = "bottom");
else if (part == "present_mark_red") translate([W / 2 - 30, -W / 2 + 22, 0]) bx_mark_inlay(mark_w, "x", face = "bottom");
else if (part == "view_present") {
    color("#f7f3f0") box();
    color("#c12e1f") ribbon();
}
