// ESP32 Hand Box: a snap-shut box for a ~70 x 28 mm ESP32 board, with a
// skeletal hand reaching up out of the lid. Started 2026-12-05.
//
// The board it was built for: about 70 x 28, USB-C power on one
// short end, the antenna at the other. Headers NOT soldered: 1.6 board,
// ~3.5 of parts on top, ~1 of solder bumps under it. Indoors, so PLA. Keep
// the antenna end clear of walls, and no metal or metallic filament near it.
// A straight USB-C plug: its molded housing has to get right up to the
// socket, so the USB end has a window it passes through.
//
// SEPARATE PRINTS:
//   base                        open side up. The board drops in: four corner
//                               pads under it, two stops at the antenna end.
//   base_mark_silver, _red      load with `base` as ONE object (the BX mark
//                               on the underside, at the USB end, away from
//                               the antenna), or leave them out for an
//                               engraved mark.
//   lid + lid_hand              ONE object, two parts: lid plate (any color)
//                               and the hand (bone). Same filament for both
//                               gives a one-color lid. Prints flat, hand up.
//   view_assembly               a picture. Never slice it.
//
// THE SNAP. The lid can't print top down (the hand is on it), so the springs
// can't be the usual fingers hanging under a lid. Instead the lid's long
// edges carry four tongues cut IN THE PLANE of the plate: a slot behind each
// leaves a strip that flexes sideways, and a nub on its free end clicks under
// a ridge in the base's wall. Printed flat, the tongues bend ALONG the layer
// lines, PLA's strong way: upright prongs on an earlier design snapped across
// the layers; flat tongues never did. The
// ridge has 45 deg faces both ways, so it clicks in and pulls off. Pull the
// lid off by the forearm, not the fingers.

use <../Makers Mark/mark.scad>

part = "view_assembly";   // base | base_mark_silver | base_mark_red | lid | lid_hand | view_assembly | fitcheck

/* [Board: measure yours and set these] */
board = [70, 28];
board_t = 1.6;
parts_h = 3.5;          // tallest part on top (USB-C socket, module can)
under_h = 1.0;          // solder bumps under the board
usb_c_up = 1.6;         // the socket's center above the board's top face (a 3.2 mm socket)

/* [Clearances] */
gap_side = 0.5;         // board to wall, each long side
gap_usb = 1.2;          // board end to the USB wall: a socket can overhang the edge ~1 mm
gap_ant = 5.0;          // antenna end: keep the antenna clear of the wall
stop_fit = 0.3;         // the antenna-end stops: the board can slide this far
lid_fit = 0.25;         // lid edge to wall, each side: past the proven 0.22 locating fit

/* [Base] */
floor_t = 1.6;
wall = 2.4;
ledge = 1.2;            // the lid rests on this step all round
pad = 4;                // corner pads under the board
stop_t = 1.6;
usb_win = [24, 9];      // a straight plug's housing is ~12.5 x 7; 24 wide covers a socket
                        // anywhere in the middle 2/3 of the end, since its place isn't known
pry_w = 10;             // a notch in the USB-end rim to get a fingernail under the lid

/* [Lid and snap] */
lid_t = 3.0;
tongue_b = 2.0;         // tongue width (the direction it bends)
tongue_l = 16;
slot = 1.2;             // the 1.2 mm gap minimum
nub = 1.0;              // proud of the lid edge
nub_l = 5;
recess = 1.0;           // pocket depth in the wall: deeper than the nub's 0.75 engagement
tongue_at = [9, 30];    // each tongue's root and free end run from here, from each lid end
// strain = 1.5 * b * deflection / L^2. Force, by k = 3EI/L^3 with E 3500 MPa,
// I = t b^3 / 12 = 2.0 mm4: k = 5.1 N/mm, ~3.8 N on the 45 deg ridge per
// tongue, so ~7 N to pull each off with friction, ~28 N for the four. Firm,
// and the hand's forearm is the handle.
pla_E = 3500;

/* [Hand] */
hand_scale = 1.0;
layer_h = 0.2;

/* [Makers mark] */
mark_w = 20;            // the red x is 11 mm3 at 20: over Studio's 9 mm3 rescale line
$fn = 32;

// ---- derived ----
overhang_limit = atan(0.42 / (2 * layer_h));
in_l = gap_usb + board[0] + gap_ant;            // lower cavity, where the board sits
in_w = board[1] + 2 * gap_side;
up_l = in_l + 2 * ledge;                        // upper cavity, where the lid sits
up_w = in_w + 2 * ledge;
out_l = up_l + 2 * wall;
out_w = up_w + 2 * wall;
z_board = floor_t + under_h;                    // the board's underside
z_top_face = z_board + board_t;
usb_z = z_top_face + usb_c_up;
win_z = [max(floor_t, usb_z - usb_win[1] / 2), usb_z + usb_win[1] / 2];
z_lid = max(win_z[1], z_top_face + parts_h + 1.0);   // the lid's underside
ridge_z = z_lid + lid_t + 0.2;                  // pocket top, then the ridge
out_h = ridge_z + recess + 0.2 + recess;        // ridge's lower 45, a flat, the lead-in 45
lid = [up_l - 2 * lid_fit, up_w - 2 * lid_fit];
engage = nub - lid_fit;                         // how far a tongue bends going in
strain = 1.5 * tongue_b * engage / (tongue_l * tongue_l);

assert(strain <= 0.012, str("tongue strain ", strain * 100, "%: over 1.2%"));
assert(recess > engage, "the pocket is shallower than the nub: the tongue never springs back");
assert(wall - recess >= 1.2, "wall behind the snap pocket under 1.2 mm");
assert(win_z[1] <= z_lid, "the USB window runs into the lid");
assert(usb_win[0] <= in_w - 2 * 1.2, "the USB window leaves under 1.2 mm of wall at its sides");
assert(tongue_at[1] - tongue_at[0] >= tongue_l + slot, "tongue doesn't fit between root and end");
assert(lid[0] / 2 - tongue_at[1] >= 8, "the two tongues on a side run into each other");

// ===================== BASE (print frame: USB end at x = 0, open side up) =====================
module base() difference() {
    cube([out_l, out_w, out_h]);
    // lower cavity, where the board sits
    translate([wall + ledge, wall + ledge, floor_t]) cube([in_l, in_w, out_h]);
    // upper cavity, where the lid sits, on the ledge
    translate([wall, wall, z_lid]) cube([up_l, up_w, out_h]);
    // lead-in: a 45 deg bevel round the inside of the rim
    translate([0, 0, out_h - recess]) hull() {
        translate([wall, wall, 0]) cube([up_l, up_w, 0.01]);
        translate([wall - recess, wall - recess, recess]) cube([up_l + 2 * recess, up_w + 2 * recess, 0.01]);
    }
    // the snap pockets, one per nub, with a 45 deg ceiling
    for (n = nub_spots()) translate([n[0], n[1], 0]) pocket(n[2]);
    // USB window
    translate([-1, out_w / 2 - usb_win[0] / 2, win_z[0]]) cube([wall + ledge + 2, usb_win[0], win_z[1] - win_z[0]]);
    // fingernail notch in the USB-end rim, down to the lid's top
    translate([-1, out_w / 2 - pry_w / 2, z_lid + lid_t - 0.6]) cube([wall + 2, pry_w, out_h]);
    // the mark, on the underside at the USB end, away from the antenna
    at_mark() bx_mark_pocket(mark_w, face = "bottom");
}
// board supports, inside the lower cavity
module base_inside() {
    x0 = wall + ledge + gap_usb; y0 = wall + ledge + gap_side;
    for (x = [x0, x0 + board[0] - pad], y = [y0, y0 + board[1] - pad])
        translate([x, y, floor_t - 0.4]) cube([pad, pad, under_h + 0.4]);
    // antenna-end stops, at the corners only: the antenna is mid-end
    for (y = [wall + ledge - 0.4, wall + ledge + in_w - 3])
        translate([x0 + board[0] + stop_fit, y, floor_t - 0.4]) cube([stop_t, 3.4, z_top_face + 1 - floor_t + 0.4]);
}
module base_part() { base(); base_inside(); }

// a pocket in a long wall: side = -1 for the y = 0 wall, +1 for the far one.
// In section: straight up the lid's thickness, then a 45 deg ceiling.
module pocket(side) {
    l = nub_l + 1.0;
    face = side < 0 ? wall : wall + up_w;          // the wall's inner face (y)
    translate([-l / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(l)
        let(s = side, f = face)
        // starts 0.5 inside the cavity: flush with the wall face, the y = 0
        // side's pockets came out as sealed voids behind a zero-thickness skin
        // the 45 deg ceiling runs on into the cavity, so no vertex lands on the face
        polygon([[f - s * 0.5, z_lid - 0.2], [f + s * recess, z_lid - 0.2], [f + s * recess, ridge_z],
                 [f - s * 0.5, ridge_z + recess + 0.5]]);
}
// nub centers in base x, wall side, and the lid-frame x of the tongue's free end
function nub_spots() = [for (e = [0, 1], s = [-1, 1])
    let(lx = e == 0 ? tongue_at[1] - nub_l / 2 : lid[0] - tongue_at[1] + nub_l / 2)
    [wall + lid_fit + lx, 0, s]];

module at_mark() translate([wall + 14, out_w / 2, 0]) children();

// ===================== LID (print frame: underside on the bed) =====================
module lid_plate() difference() {
    union() {
        cube([lid[0], lid[1], lid_t]);
        shards();
        // the nubs: plan-view trapezoids, so nothing catches sideways
        for (e = [0, 1], s = [0, 1]) let(x = nub_x(e), y = s == 0 ? 0 : lid[1], d = s == 0 ? -1 : 1)
            translate([x, y, 0]) linear_extrude(lid_t)
                polygon([[-nub_l / 2, -d * 0.4], [nub_l / 2, -d * 0.4], [nub_l / 2 - nub, d * nub], [-nub_l / 2 + nub, d * nub]]);
    }
    for (e = [0, 1], s = [0, 1]) tongue_cut(e, s);
}
function nub_x(e) = e == 0 ? tongue_at[1] - nub_l / 2 : lid[0] - tongue_at[1] + nub_l / 2;

// the slot behind a tongue and the cut across its free end. e: which end of
// the lid the tongue's root is near; s: which long edge.
module tongue_cut(e, s) {
    y_in = s == 0 ? tongue_b : lid[1] - tongue_b - slot;     // the slot's near edge
    x_root = e == 0 ? tongue_at[1] - tongue_l : lid[0] - tongue_at[1] + tongue_l;
    x_free = e == 0 ? tongue_at[1] : lid[0] - tongue_at[1];
    lo = min(x_root, x_free); hi = max(x_root, x_free);
    translate([0, 0, -1]) linear_extrude(lid_t + 2) {
        // the slot, with a round end at the root against cracking
        translate([lo, y_in]) square([hi - lo, slot]);
        translate([x_root, y_in + slot / 2]) circle(d = slot);
        // across the free end, out through the edge
        translate([x_free - (e == 0 ? 0 : slot), s == 0 ? -1 : y_in]) square([slot, tongue_b + slot + 1]);
    }
}

// ===================== HAND (lid frame, standing on the lid's top) =====================
// Bones are hulls of two spheres. Every bone leans less than the overhang
// limit and every chain only climbs, so nothing starts in mid-air. Finger
// joints are teardrops (a sphere with a 45 deg cone under it), so the knobs
// that make it look bony never hang a flat underside.
//
// The CLAW: the first version stood straight up, an open wave, not creepy
// (preview 2026-12-05). A finger can't curl down past 45 deg here, so the
// forearm and palm lean BACK (+y) instead, and the fingers curl forward
// (-y): relative to the palm the tips bend ~50 deg while no bone leans more
// than ~44 deg from vertical. Each finger curls and spreads a little
// differently, and shards of "broken lid" stand round the wrist.
hs = hand_scale;
hc = [lid[0] / 2, lid[1] / 2 - 1.5 * hs, lid_t];  // the forearm's foot
fore_h = 14 * hs;
back = 4 * hs;                                      // forearm lean back over its length
wrist_h = 4 * hs;
meta_l = 16 * hs;
palm_back = 2.5 * hs;                               // the palm leans back too
finger_x0 = [-4.5, -1.5, 1.5, 4.5] * hs;            // metacarpal roots at the wrist
finger_x1 = [-9, -3, 3, 9] * hs;                    // knuckles
spread = [-18, -6, 5, 15];                          // phalanx lean along x, deg
// phalanx lean toward -y (forward), deg, per finger: proximal, middle, distal
curl = [[8, 30, 42], [0, 28, 42], [12, 34, 42], [18, 36, 41]];
phal = [[10, 7, 6], [11.5, 8, 6.5], [10.5, 7.5, 6], [8.5, 6, 5]] * hs;
r_meta = 1.7 * hs; r_ph = [1.5, 1.35, 1.2] * hs; r_tip = 0.6;
knob = 1.3;                                         // joint radius / bone radius
web_r = 0.75 * r_meta;                              // palm web half-thickness: bones stand ~0.4 proud
// metacarpal gap = root spacing + spread * t - 2 r_meta; web up to where it is
// 1.2 mm plus a margin, so no sub-1.2 slot is ever printed between them
web_gap = 1.2 + 0.4;
web_t = max([for (i = [0:2]) let(d0 = finger_x0[i + 1] - finger_x0[i], d1 = finger_x1[i + 1] - finger_x1[i])
    (2 * r_meta + web_gap - d0) / (d1 - d0)]);

function dir(s, c) = let(v = [tan(s), -tan(c), 1]) v / norm(v);
function lean(v) = acos(v[2] / norm(v));

module bone(a, b, ra, rb) hull() { translate(a) sphere(ra); translate(b) sphere(rb); }
// the cone points back down the bone coming in (straight down by default),
// so its tip is always inside that bone: pointed straight down, the tip of a
// joint on a leaning finger hung in the air (island, 2026-12-05)
module joint(p, r, d = [0, 0, 1]) hull() { translate(p) sphere(r); translate(p - d / norm(d) * r * sqrt(2)) sphere(0.3); }

z_wrist = hc[2] + fore_h;
z_meta = z_wrist + wrist_h;
wy = hc[1] + back;                                  // the wrist's y

// thumb joints, relative to (hc x, wrist y), absolute z
thumb = [[-4.5, 0, z_meta - 2], [-12, -3, z_meta + 7], [-16, -6.5, z_meta + 13], [-18, -10, z_meta + 17.5]];
function thumb_pt(j) = [hc[0] + thumb[j][0] * hs, wy + thumb[j][1] * hs, thumb[j][2]];
function k0(i) = [hc[0] + finger_x0[i], wy, z_meta - 1];
function k1(i) = [hc[0] + finger_x1[i], wy + palm_back, z_meta + meta_l];

module hand() {
    // forearm: radius and ulna, flared into the lid, leaning back
    for (sx = [-3, 3] * hs) {
        translate([hc[0] + sx, hc[1], hc[2] - 0.4]) cylinder(r1 = 3.6 * hs, r2 = 2.2 * hs, h = 1.4 * hs + 0.4);
        bone([hc[0] + sx, hc[1], hc[2]], [hc[0] + sx * 0.9, wy, z_wrist], 2.2 * hs, 2.0 * hs);
        joint([hc[0] + sx * 0.9, wy, z_wrist], 2.6 * hs, [0, back, fore_h]);
    }
    // carpals: the wrist block, widening upward inside 45 deg
    hull() {
        for (sx = [-2.7, 2.7] * hs) translate([hc[0] + sx, wy, z_wrist]) sphere(2.4 * hs);
        for (sx = [-5.5, 5.5] * hs) translate([hc[0] + sx, wy + 0.5, z_meta - 0.5]) sphere(2.0 * hs);
    }
    for (sx = [-4, 0, 4] * hs) joint([hc[0] + sx, wy + 1.2 * hs, z_meta - 1.5 * hs], 1.6 * hs);
    // the palm: a web between neighboring metacarpals, up to where their gap
    // reaches the 1.2 mm minimum. Without it they left the wrist block almost
    // touching (0.01-0.6 mm gaps for ~6 mm), four thin rods with a notch at
    // each root, and a third print's middle finger worked loose there
    // (2026-12-06). Thinner than the bones, so they still stand proud of it.
    for (i = [0:2]) hull() for (k = [i, i + 1], t = [0, web_t]) let(p = k0(k) + (k1(k) - k0(k)) * t)
        translate(p) sphere(web_r);
    // four fingers
    for (i = [0:3]) {
        bone(k0(i), k1(i), r_meta, r_meta);
        joint(k1(i), r_meta * knob, k1(i) - k0(i));
        pts = chain(k1(i), i, 0);
        for (j = [0:2]) {
            // the proximal phalanx starts as thick as the metacarpal: its root
            // carries the whole finger's bending load, and at r_ph[0] it was a
            // 6.8 mm2 neck on a 15 mm2 knuckle. A fourth print's ring finger
            // snapped off right there (2026-12-06).
            bone(pts[j], pts[j + 1], j == 0 ? r_meta : r_ph[j], j == 2 ? r_tip : r_ph[j + 1]);
            if (j < 2) joint(pts[j + 1], r_ph[j + 1] * knob, pts[j + 1] - pts[j]);
        }
    }
    // thumb
    for (j = [0:2]) {
        bone(thumb_pt(j), thumb_pt(j + 1), j == 2 ? r_ph[1] : r_meta, j == 2 ? r_tip : r_ph[0]);
        // plain spheres, not teardrops: the thumb leans ~40 deg, so a teardrop's
        // point hung out below the bone (two islands, 2026-12-05). A sphere's
        // bottom stays inside the bone at that lean.
        if (j > 0) translate(thumb_pt(j)) sphere(r_ph[0] * knob);
    }
}
// a finger's joint positions from its knuckle out
function chain(p, i, j) = j > 2 ? [p] : concat([p], chain(p + dir(spread[i], curl[i][j]) * phal[i][j], i, j + 1));

// "broken lid": shards standing round the forearm's foot, leaning out.
// Each is a wedge: a footprint on the lid and a ridge above it, never
// leaning past the overhang limit. In the lid's color: they're the lid.
shards = [   // [angle round the foot, height, width]
    [10, 5.5, 3.5], [60, 4, 3], [115, 6, 4], [165, 4.5, 3], [215, 5, 3.5], [265, 3.5, 3], [315, 6, 4]];
shard_r = [4.6, 7.2];       // footprint, inner and outer radius from the foot
shard_lean = 1.8;           // the tip stands this far outside the footprint
module shards() for (s = shards) translate([hc[0], hc[1], lid_t - 0.4]) rotate([0, 0, s[0]]) hull() {
    translate([shard_r[0], -s[2] / 2, 0]) cube([shard_r[1] - shard_r[0], s[2], 0.4]);
    translate([shard_r[1] + shard_lean - 0.6, -0.3, s[1] * hs + 0.4]) cube([0.6, 0.6, 0.01]);
}

// every bone must lean less than the overhang limit
for (i = [0:3], j = [0:2]) assert(lean(dir(spread[i], curl[i][j])) <= overhang_limit - 2,
    str("finger ", i, " phalanx ", j, " leans ", lean(dir(spread[i], curl[i][j])), " deg"));
for (i = [0:3]) assert(lean(k1(i) - k0(i)) <= overhang_limit - 2, "a metacarpal leans too far");
for (j = [0:2]) assert(lean(thumb_pt(j + 1) - thumb_pt(j)) <= overhang_limit - 2,
    str("thumb bone ", j, " leans ", lean(thumb_pt(j + 1) - thumb_pt(j)), " deg"));
assert(lean([0, back, fore_h]) <= overhang_limit - 2, "the forearm leans too far back");
for (s = shards) assert(atan(shard_lean / s[1]) <= overhang_limit - 2, "a shard leans too far");
// knuckles far enough apart to stay separate (1.2 mm gap minimum)
for (i = [0:2]) assert(finger_x1[i + 1] - finger_x1[i] - 2 * r_meta * knob >= 1.2, "knuckles merge");
// above the palm web the metacarpals are at least 1.2 mm apart (2026-12-06)
for (i = [0:2]) assert(finger_x0[i + 1] - finger_x0[i] + (finger_x1[i + 1] - finger_x1[i] - finger_x0[i + 1] + finger_x0[i]) * web_t
    - 2 * r_meta >= 1.2, "metacarpals closer than 1.2 mm above the palm web");
assert(web_t < 0.8, str("the palm web covers ", web_t * 100, "% of the metacarpals: spread the knuckles"));
// the shards and the forearm's foot stay clear of the tongues' slots
assert(min(hc[1], lid[1] - hc[1]) - (shard_r[1] + shard_lean) * hs >= tongue_b + slot + 1.2,
       "the shards land on a tongue slot");
// and the hand stays over the lid
for (i = [0:3]) let(t = chain(k1(i), i, 0)[3]) assert(t[1] > 1 && t[1] < lid[1] - 1, str("finger ", i, " reaches past the lid"));

module lid_hand() difference() { hand(); translate([-50, -50, -10]) cube([lid[0] + 100, lid[1] + 100, 10 + lid_t]); shards(); }

// ===================== views =====================
module lid_seated() translate([wall + lid_fit, wall + lid_fit, z_lid]) children();
module view_assembly() {
    color("#222") base_part();
    lid_seated() { color("#333") lid_plate(); color("#e8dcc0") lid_hand(); }
}

if (part == "base") base_part();
else if (part == "base_mark_silver") at_mark() bx_mark_inlay(mark_w, "B", face = "bottom");
else if (part == "base_mark_red") at_mark() bx_mark_inlay(mark_w, "x", face = "bottom");
else if (part == "lid") lid_plate();
else if (part == "lid_hand") lid_hand();
else if (part == "fitcheck") intersection() { base_part(); lid_seated() lid_plate(); }   // must be EMPTY
else if (part == "view_assembly") view_assembly();
else assert(false, str("unknown part ", part));
