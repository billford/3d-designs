// Falling Knight - a cartoon chess knight caught tipping over backward on the
// edge of its base, arms flung up, mouth open. A photography prop, after the
// owner's reference picture (2026-12-01); far less detailed, and a quick print.
//
// TWO prints:
//   knight  - the figure, printed UPRIGHT on its own base (that is its
//             frame here: x toward the snout, z up, base on z = 0). Single
//             color, plus the BX mark under the base.
//   tile    - a 3 x 3 checkerboard tile with a pin. A knight balanced on its
//             rim cannot stand; the pin, square to the base, goes into a hole
//             near the back rim and holds it tipped at `tilt`.
// view_pose shows them together. It is a picture: never slice it.
//
// Every overhang is checked for 0.2mm layers (46.4 deg from vertical): the
// arms rise at least 43.6 deg, the fingers fan within 46.4 deg of vertical,
// the throat is a hull steep enough to carry the jaw.
use <../Makers Mark/mark.scad>

part = "view_pose";   // knight | knight_mark_silver | knight_mark_red | tile | tile_dark | view_pose
layer_h = 0.2;
max_overhang = atan(0.42 / (2 * layer_h));   // 46.4 deg: from vertical
min_feat = 1.2;

tilt = 28;            // how far it has tipped back, deg: the reference's lean
$fn = 40;

// ------------------------------------------------------------------ base
base_r = 17;          // the foot; 34mm wide carries the 18mm mark and the pin hole
// lathe profile [r, z]. Going up, r may shrink freely but grow at most
// tan(max_overhang) per mm: the beads' undersides are 42 deg cones.
base_profile = [[0, 0], [17, 0], [17, 2], [16.2, 3.4], [14.5, 4.6], [13.2, 6],
                [12.6, 7.5], [13.5, 8.5], [13.5, 9.3], [12.2, 10.6], [11, 11.5],
                [10.4, 13], [11.2, 13.9], [11.2, 14.5], [10.6, 15.8], [10.3, 17], [0, 17]];   // top wider than the neck: no ledge

// ------------------------------------------------------------------ body
// the spine: [x, z, r]; leans back, then comes forward under the head
spine = [[0, 15, 9.2], [-5, 26, 8.2], [-8.5, 37, 7.4], [-9.5, 47, 7.2]];
hx = -8;              // the head, arms and mane sit this far back, with the neck: the arch of the reference
skull = [0, 59, 8.5];            // [x, z, r]
nose = [18, 55, 5.8];      // a long cartoon muzzle
jaw = [11, 47.5, 3.8];             // the dropped lower jaw: the hull from the neck to it is the throat
lip = [16, 48.5, 3];
mouth = [19, 51, 7, 3.2, 3];     // center x z, radii x y z: a cavity, its roof anchored all round

// ------------------------------------------------------------------ arms
arm_r = 2;            // 4mm rubber-hose arms
// [x, y, z] points; the first is inside the neck. y > 0 is the near side in the photo.
arm_up   = [[1, 4, 41], [3, 10, 48], [8, 14, 58], [13, 15, 68], [14, 15, 73]];
arm_back = [[-2, -4, 36], [-5, -10, 43], [-12, -13, 51], [-19, -14, 59], [-20, -14, 64]];
finger_r = 1.25;      // 2.5mm fingers, 3mm round tips
// [angle from vertical in the hand's plane, length]: thumb first
fingers = [[-42, 7], [-12, 10], [12, 10], [36, 10]];

// ------------------------------------------------------------------ pin and mark
pin_d = 5;
clear = 0.22;         // the repo's proven sliding clearance
pin_in = 6.5;         // how far the pin goes up into the base
hole_at = -base_r + 9;      // x of the hole: 9mm in from the back rim
mark_w = 18;
mark_depth = 0.6;
mark_at = [5.5, 0];

// ------------------------------------------------------------------ tile
square = 22;
tile_n = 3;
tile_t = 3;
tile_cx = 6;          // the tile's center from the contact point, toward the base
inlay = 0.6;

// ------------------------------------------------------------------ checks
function elev(a, b) = atan2(b[2] - a[2], norm([b[0] - a[0], b[1] - a[1]]));
for (arm = [arm_up, arm_back], i = [0 : len(arm) - 2])
    assert(elev(arm[i], arm[i + 1]) >= 90 - max_overhang,
           str("arm segment ", i, " rises only ", elev(arm[i], arm[i + 1]), " deg: needs ", 90 - max_overhang));
for (f = fingers) assert(abs(f[0]) <= max_overhang, str("a finger leans ", f[0], " deg: past ", max_overhang));
assert(2 * finger_r >= min_feat);
// the throat: the lower tangent from the neck to the jaw
throat = atan2(jaw[1] - spine[2][1], jaw[0] + hx - spine[2][0])
         + asin((spine[2][2] - jaw[2]) / norm([jaw[0] + hx - spine[2][0], jaw[1] - spine[2][1]]));
assert(throat >= 90 - max_overhang, str("the throat is ", throat, " deg: the jaw would hang"));
hole_r = pin_d / 2 + clear;
// the hole stays clear of the mark pocket and the rim, and inside the base's solid
assert(mark_at[0] - mark_w / 2 - (hole_at + hole_r) >= min_feat, "pin hole runs into the mark");
assert(base_r + hole_at - hole_r >= min_feat * 2, "pin hole too near the rim");
assert(abs(hole_at) + hole_r + min_feat <= 12.2 && pin_in + 0.5 + min_feat <= 10.6,
       "pin hole breaks out of the base's waist");
assert(norm([mark_at[0] + mark_w / 2, 354 / 807 * mark_w / 2]) <= base_r - 1.5, "mark runs off the base");

// ------------------------------------------------------------------ figure
module ball(p, r) translate(p) sphere(r);

module base() intersection() {    // the boolean also cleans rotate_extrude's axis fan
    rotate_extrude($fn = 96) polygon(base_profile);
    translate([-50, -50, 0]) cube(100);
}

module body() {
    hull() {    // the throat: neck to jaw
        ball([spine[2][0], 0, spine[2][1]], spine[2][2]);
        ball([spine[3][0], 0, spine[3][1]], spine[3][2]);
        ball([jaw[0] + hx, 0, jaw[1]], jaw[2]);
    }
    for (i = [0 : len(spine) - 2]) hull() {
        ball([spine[i][0], 0, spine[i][1]], spine[i][2]);
        ball([spine[i + 1][0], 0, spine[i + 1][1]], spine[i + 1][2]);
    }
}

module head() {
    hull() {
        ball([skull[0], 0, skull[1]], skull[2]);
        ball([nose[0], 0, nose[1]], nose[2]);
        ball([jaw[0], 0, jaw[1]], jaw[2]);
        ball([lip[0], 0, lip[1]], lip[2]);
    }
    hull() {    // neck into the skull
        ball([spine[3][0] - hx, 0, spine[3][1]], spine[3][2]);
        ball([skull[0], 0, skull[1]], skull[2]);
    }
    for (s = [-1, 1]) hull() {    // ears
        ball([-0.5, 5 * s, 64], 3);
        ball([-1.2, 5.8 * s, 70], 2.5);
        ball([-2, 6.5 * s, 76], 1.2);
    }
    for (s = [-1, 1]) translate([5.2, 3.9 * s, 64.5]) scale([3, 3, 3.6]) sphere(1);   // eyes
    mane();
}

// the knight's carved mane: lobes round an arc behind the head and down the
// neck, each filled back toward the neck. The notches between them are the ridges.
mane_c = [-2, 48];
module mane() {
    for (k = [0 : 11]) {    // close-set, so they read as a carved crest, not petals
        phi = 95 + k * 120 / 11;    // stops at 215: lower, the lobes hang clear of the neck
        p = [mane_c[0] + 12 * cos(phi), 0, mane_c[1] + 20 * sin(phi)];
        hull() {
            translate(p) rotate([0, -phi, 0]) scale([3.4, 3, 2.8]) sphere(1);
            ball([mane_c[0] + 5 * cos(phi), 0, mane_c[1] + 9 * sin(phi)], 3);
            // a root down in the neck, so each lobe grows out of it at >= 47 deg, never from mid-air
            ball([mane_c[0] + 3 * cos(phi), 0, p[2] - 7], 3.5);
        }
    }
}

module face_cuts() {
    translate([mouth[0], 0, mouth[1]]) scale([mouth[2], mouth[3], mouth[4]]) sphere(1);
    for (s = [-1, 1]) {
        // pupils, looking up in alarm
        translate([5.2, 3.9 * s, 64.5]) rotate([0, -40, 0]) translate([0, 0, 2.2]) cylinder(d = 2.4, h = 3);
        // nostrils
        translate([22.9, 1.75 * s, 57.4]) rotate([0, 65, 0]) translate([0, 0, -2.5]) cylinder(d = 2, h = 4);
    }
}

module arm(pts) {
    for (i = [0 : len(pts) - 2]) hull() { ball(pts[i], arm_r); ball(pts[i + 1], arm_r); }
    w = pts[len(pts) - 1];
    translate(w) {
        cylinder(h = 2.5, r1 = arm_r + 0.6, r2 = arm_r + 1.4);              // the glove's cuff: 18 deg flare
        hull() { translate([0, 0, 1.5]) sphere(arm_r + 0.8); translate([0, 0, 5]) scale([4, 1.8, 4]) sphere(1); }   // palm
        for (f = fingers) hull() {
            translate([0, 0, 5]) sphere(finger_r);
            translate([0, 0, 5]) rotate([0, f[0], 0]) translate([0, 0, f[1]]) sphere(finger_r + 0.25);
        }
    }
}

module shoulder(p) translate(p) scale([3, 2, 3]) sphere(1);   // the white ring where an arm joins

module knight() difference() {
    union() {
        base(); body();
        translate([hx, 0, 0]) { head(); arm(arm_up); arm(arm_back); }
        shoulder([hx + 1.5, 6.6, 43]);
        shoulder([hx - 1.5, -6.8, 38]);
    }
    translate([hx, 0, 0]) face_cuts();
    translate([hole_at, 0, -1]) cylinder(r = hole_r, h = pin_in + 1.5);   // flat roof, 5.4mm bridge
    translate(mark_at) bx_mark_pocket(mark_w, mark_depth, face = "bottom");
}

// ------------------------------------------------------------------ pose and tile
// knight frame -> photo frame: tipped back by tilt, the back rim on the tile at x = 0
module pose() translate([base_r * cos(tilt), 0, base_r * sin(tilt)]) rotate([0, -tilt, 0]) children();

module pin() {    // in the knight frame: square to the base, from well below the tile up into the hole
    translate([hole_at, 0, -30]) cylinder(d = pin_d, h = 30 + pin_in - 0.8);
    translate([hole_at, 0, pin_in - 0.8]) cylinder(d1 = pin_d, d2 = pin_d - 1.6, h = 0.8);   // eases it in
}

module tile_slab(z0, z1) translate([tile_cx - square * tile_n / 2, -square * tile_n / 2, z0])
    cube([square * tile_n, square * tile_n, z1 - z0]);

// grown 0.05mm so diagonal neighbours overlap: squares that only touch at a
// corner share an edge with four faces, and the mesh is not manifold
module dark_squares() intersection() {
    tile_slab(-inlay, 0);
    translate([0, 0, -inlay]) linear_extrude(inlay) offset(delta = 0.05)
        for (i = [0 : tile_n - 1], j = [0 : tile_n - 1]) if ((i + j) % 2 == 0)
            translate([tile_cx - square * tile_n / 2 + i * square, -square * tile_n / 2 + j * square])
                square([square, square]);
}

module tile() {
    difference() { tile_slab(-tile_t, 0); dark_squares(); }
    intersection() { pose() pin(); translate([-200, -200, -tile_t]) cube(400); }
}

module tile_dark() difference() { dark_squares(); pose() pin(); }

if (part == "knight") knight();
else if (part == "knight_mark_silver") translate(mark_at) bx_mark_inlay(mark_w, "B", mark_depth, face = "bottom");
else if (part == "knight_mark_red") translate(mark_at) bx_mark_inlay(mark_w, "x", mark_depth, face = "bottom");
else if (part == "tile") translate([0, 0, tile_t]) tile();
else if (part == "tile_dark") translate([0, 0, tile_t]) tile_dark();
else if (part == "view_pose") {
    color("ivory") pose() knight();
    color("ivory") tile();
    color("#222") tile_dark();
}
