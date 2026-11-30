// Christmas Picture Frame: a standing 5x7 frame, peppermint-striped red and
// white, with a holly sprig in one corner and a white banner along the bottom
// reading "Christmas 2026" in green. Started 2026-11-24.
//
// THREE SEPARATE PRINTS:
//   1. the frame: 1 object of 3 parts, loaded together, printed FACE DOWN
//        frame_white, frame_red, frame_green
//      Every color sits in the first 0.6mm (3 layers) on the bed; above that
//      it is all white, so the swaps happen in three layers only.
//   2. the back: 1 object of 3 parts, printed with its outside face down
//        back, back_mark_silver, back_mark_red
//      It slides down into a dovetail behind the photo: no screws, no clips.
//   3. the stand: 1 part, green: stand
//      The frame stands in its slot, leaning back.
// view_frame and view_front are pictures. Never slice them.

use <../Makers Mark/mark.scad>
use <fonts/Lobster-Regular.ttf>

part = "view_frame";  // frame_white | frame_red | frame_green | back | back_mark_silver | back_mark_red | stand | view_frame | view_front

/* [The photo] */
photo_w = 127;        // 5 x 7 in, portrait
photo_h = 178;
photo_clear = 0.5;    // each side: prints come out a hair big, photos a hair small
overlap = 3;          // the face covers this much of the photo's edge

/* [Frame] */
border   = 18;        // sides and top
banner_h = 38;        // the bottom border, which carries the banner
corner_r = 6;
face_t   = 2.4;       // in front of the photo: 12 layers
pocket_t = 1.6;       // photo, plus a thin clear sheet if you have one
back_t   = 2.4;
inlay_t  = 0.6;       // 3 layers at 0.2, proven on the mark and the bookmarks
ledge    = 5;         // the back plate overlaps the photo pocket by this much
dove     = 40;        // dovetail wall from vertical: under 46.4 at 0.2mm layers
slide_c  = 0.3;       // sliding clearance on each dovetail face (a long slide, so above the 0.22 locating fit)
thumb_d  = 16;        // finger notch in the back plate's top edge, to push it up and out

/* [Art] */
year      = 2026;
words     = "Christmas";
font      = "Lobster";
stripe    = 6;        // width of each red and each white stripe
stripe_a  = 45;
line_w    = 1.6;      // green lines round the outside and the window
halo      = 1.2;      // white gap between the holly and the stripes
leaf_l    = 42;
leaf_w    = 12;       // must fit in the border with its halo
berry_r   = 4.2;

/* [Stand] */
lean     = 12;        // degrees back from vertical
slot_d   = 8;         // how deep the frame sits in the stand
slot_c   = 0.3;       // each side
stand_h  = 16;
stand_front = 16;     // base in front of the slot
stand_back  = 46;     // and behind it: the frame's weight leans back
stand_side  = 10;

/* [Mark] */
mark_w = 18;

layer = 0.2;
$fn = 64;

// --- derived ---------------------------------------------------------------
win_w = photo_w - 2 * overlap;
win_h = photo_h - 2 * overlap;
W = win_w + 2 * border;
H = win_h + border + banner_h;
T = face_t + pocket_t + back_t;
pk_w = photo_w + 2 * photo_clear;
pk_h = photo_h + 2 * photo_clear;
win_y = banner_h;                       // window bottom
pk_y = win_y + win_h / 2 - pk_h / 2;    // pocket bottom
dv = back_t * tan(dove);                // how far the dovetail undercuts
rc_w = pk_w + 2 * ledge;                // recess width at the back face
rc_y = pk_y - ledge;                    // recess bottom at the back face
z1 = face_t + pocket_t;                 // recess floor

assert(dove <= atan(0.42 / (2 * layer)) - 4, "dovetail wall too flat to print at this layer height");
assert(H <= 230 && W <= 230, str("frame ", W, " x ", H, " is past the P1S's practical 230mm"));
assert((W - rc_w) / 2 - dv >= 5, "side wall beside the back plate under 5mm");
assert(rc_y - dv >= slot_d + 4, "the back recess runs down into the part the stand hides");
assert(H - thumb_d / 2 >= pk_y + pk_h + 2, "the finger notch reaches the photo pocket");
assert(leaf_w + 2 * halo <= border - line_w - 1, "holly leaf too wide for the border");

module rrect(w, h, r) translate([r, r]) offset(r = r) square([w - 2 * r, h - 2 * r]);

// --- the art, as seen from the front, frame coordinates (x centered, y up) --
module outline2d() translate([-W / 2, 0]) rrect(W, H, corner_r);
module window2d() translate([-win_w / 2, win_y]) square([win_w, win_h]);

module lines2d() {
    difference() { outline2d(); offset(delta = -line_w) outline2d(); }
    difference() { offset(delta = line_w) window2d(); window2d(); }
}

// The banner sits above the part the stand hides.
bn_y0 = slot_d + 2.5; bn_y1 = banner_h - line_w - 3;
bn_x  = W / 2 - line_w - 4;
module banner_box() translate([-bn_x, bn_y0]) rrect(2 * bn_x, bn_y1 - bn_y0, 4);
module banner_line() difference() { banner_box(); offset(delta = -line_w) banner_box(); }
module banner_text()
    translate([0, (bn_y0 + bn_y1) / 2])
        resize([2 * bn_x - 2 * line_w - 12, 0], auto = true)
            text(str(words, " ", year), font = font, halign = "center", valign = "center");

// A holly leaf along +x from the origin: spikes at the tips of shallow
// scallops, the midrib left white.
function leaf_half(x) = leaf_w / 2 * pow(sin(180 * x / leaf_l), 0.45);
function leaf_side(s) =   // s = +1 / -1
    let(n = 3, tips = [for (i = [0 : n]) let(x = leaf_l * (i + 0.15) / (n + 0.3)) [x, s * leaf_half(x) * (i == 0 ? 0.3 : 1)]])
    [for (i = [0 : n - 1]) for (t = [0 : 0.125 : 0.875])
        let(a = tips[i], b = tips[i + 1], p = a + (b - a) * t,
            dip = 0.55 * leaf_w / 2 * sin(180 * t))
        [p.x, p.y - s * dip]];
module leaf() {
    pts = concat([[0, 0]], leaf_side(1), [[leaf_l, 0]], [for (p = reverse(leaf_side(-1))) p]);
    difference() {
        polygon(pts);
        translate([leaf_l * 0.08, -0.3]) square([leaf_l * 0.8, 0.6]);   // midrib, 0.6 wide (flush inlay lines hold to 0.55)
    }
}
function reverse(v) = [for (i = [len(v) - 1 : -1 : 0]) v[i]];

// The sprig: one leaf along the top border, one down the right, berries on
// the corner between them.
hx = W / 2 - border / 2;  hy = H - border / 2;
berries = [[hx, hy], [hx - 6.5, hy + 1.5], [hx - 1.5, hy - 6.5]];
module leaves() {
    translate([hx - 7, hy]) rotate(180) leaf();
    translate([hx, hy - 7]) rotate(-90) leaf();
}
module berries2d() for (b = berries) translate(b) circle(berry_r);
module berry_shine() for (b = berries) translate(b + [-1.4, 1.4]) circle(1.1);
module holly2d() { leaves(); berries2d(); }

module stripes2d()
    difference() {
        intersection() {
            difference() { offset(delta = -line_w) outline2d(); offset(delta = line_w) window2d(); }
            rotate(stripe_a) for (i = [-30 : 30]) translate([i * 2 * stripe, -400]) square([stripe, 800]);
        }
        offset(delta = halo) banner_box();
        offset(r = halo) holly2d();
    }

module red2d()   { stripes2d(); difference() { berries2d(); berry_shine(); } }
module green2d() { lines2d(); banner_line(); banner_text(); difference() { leaves(); berries2d(); } }

// --- 3D, frame coordinates: the face at z = 0, the back at z = T ------------
module recess() {
    // the back plate's slot: open at the top, undercut 'dv' on three sides
    hull() {
        translate([-rc_w / 2 - dv, rc_y - dv, z1]) cube([rc_w + 2 * dv, H, 0.01]);
        translate([-rc_w / 2, rc_y, T - 0.01]) cube([rc_w, H, 0.01]);
    }
    translate([-rc_w / 2, rc_y, T - 0.02]) cube([rc_w, H, 1]);
}

module body() difference() {
    linear_extrude(T) outline2d();
    translate([0, 0, -1]) linear_extrude(T + 2) window2d();
    translate([-pk_w / 2, pk_y, face_t]) cube([pk_w, pk_h, T]);
    recess();
}

module art(c) intersection() {
    body();
    translate([0, 0, -1]) linear_extrude(1 + inlay_t) if (c == "red") red2d(); else green2d();
}

module frame_white() difference() {
    body();
    translate([0, 0, -1]) linear_extrude(1 + inlay_t) offset(delta = 0.02) { red2d(); green2d(); }
}

// Face down: mirrored in x, so it reads right from the front.
module frame_print(c) mirror([1, 0, 0])
    if (c == "white") frame_white(); else art(c);

// The back plate, in frame coordinates: the recess, shrunk by the clearance
// measured square to each sloping face.
cs = slide_c / cos(dove);
module back_frame() difference() {
    hull() {
        translate([-rc_w / 2 - dv + cs, rc_y - dv + cs, z1]) cube([rc_w + 2 * dv - 2 * cs, H - (rc_y - dv + cs), 0.01]);
        translate([-rc_w / 2 + cs, rc_y + cs, T - 0.01]) cube([rc_w - 2 * cs, H - (rc_y + cs), 0.01]);
    }
    // a finger notch in the top edge: a hole lower down showed through the window
    translate([0, H, 0]) cylinder(d = thumb_d, h = 3 * T);
}

// Printed outside face down: turned over about y, and dropped to the bed.
// The mark sits low on that face, where the frame's back is plain.
mark_at = [0, rc_y + 18];
module back_print_raw() translate([0, 0, T]) rotate([0, 180, 0]) back_frame();
module back_print() difference() { back_print_raw(); translate(mark_at) bx_mark_pocket(mark_w, face = "bottom"); }

// --- the stand ---------------------------------------------------------------
sl_w = T + 2 * slot_c;
sl_l = W + 2 * slot_c;
SD = stand_front + sl_w + stand_back;
module stand() difference() {
    // chamfered top edges, 40 deg, so nothing overhangs
    hull() {
        translate([-sl_l / 2 - stand_side, 0, 0]) cube([sl_l + 2 * stand_side, SD, 0.01]);
        translate([-sl_l / 2 - stand_side + 3, 3, stand_h - 0.01]) cube([sl_l + 2 * stand_side - 6, SD - 6, 0.01]);
        translate([-sl_l / 2 - stand_side, 0, 0]) cube([sl_l + 2 * stand_side, SD, stand_h - 3]);
    }
    // the slot, tilted back by 'lean', its floor square to the frame
    translate([0, stand_front, stand_h]) rotate([-lean, 0, 0])
        translate([-sl_l / 2, 0, -slot_d]) cube([sl_l, sl_w, slot_d + 20]);
}
assert(stand_h - slot_d * cos(lean) - sl_w * sin(lean) >= 4, "stand floor under the slot is thinner than 4mm");

// --- pictures -------------------------------------------------------------
module view_front() {
    color("white") frame_white();
    color("#c8102e") art("red");
    color("#1f8a3a") art("green");
}

if (part == "frame_white") frame_print("white");
else if (part == "frame_red") frame_print("red");
else if (part == "frame_green") frame_print("green");
else if (part == "back") back_print();
else if (part == "back_mark_silver") translate(mark_at) bx_mark_inlay(mark_w, "B", face = "bottom");
else if (part == "back_mark_red") translate(mark_at) bx_mark_inlay(mark_w, "x", face = "bottom");
else if (part == "stand") stand();
else if (part == "view_front") rotate([90, 0, 0]) mirror([0, 0, 1]) view_front();
// one color each, upright and facing -y, so a renderer can color them
else if (part == "view_front_white") rotate([90, 0, 0]) mirror([0, 0, 1]) frame_white();
else if (part == "view_front_red") rotate([90, 0, 0]) mirror([0, 0, 1]) art("red");
else if (part == "view_front_green") rotate([90, 0, 0]) mirror([0, 0, 1]) art("green");
else if (part == "view_stand_green") color("#1f8a3a") stand();
else if (part == "view_stand_white" || part == "view_stand_red" || part == "view_stand_wgreen") {
    translate([0, stand_front + slot_c, stand_h]) rotate([-lean, 0, 0]) translate([0, 0, -slot_d])
        rotate([90, 0, 0]) mirror([0, 0, 1]) {
            if (part == "view_stand_white") { frame_white(); back_frame(); }
            if (part == "view_stand_red") art("red");
            if (part == "view_stand_wgreen") art("green");
        }
}
else if (part == "view_frame") {
    // standing in the stand, seen from the front (-y)
    color("#1f8a3a") stand();
    translate([0, stand_front + slot_c, stand_h]) rotate([-lean, 0, 0]) translate([0, 0, -slot_d])
        rotate([90, 0, 0]) mirror([0, 0, 1]) translate([0, 0, 0]) {
            view_front();
            color("white") back_frame();
        }
}

echo(frame = [W, H, T], window = [win_w, win_h], stand = [sl_l + 2 * stand_side, SD, stand_h]);
