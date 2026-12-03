// VISOR bookmark: the visor seen straight on, sitting above the top edge of
// the pages, on a black stem that goes down into the book. Started 2026-11-30.
// The art is drawn by visor.py into visor_geom.scad; this file makes the parts.
//
// ONE PRINT: one object of several parts, a color each. Import all five
// STLs together and say yes to "load as a single object with multiple
// parts". They are already in position. No supports, no brim.
//   visor_black        the plate (shows through as the gaps between slats)
//   visor_silver       the frame and the stem's border, flush in the top 0.6mm
//   visor_gold         the slats and the temple studs, flush in the top 0.6mm
//   visor_mark_silver  BX mark under the stem's foot, on the bed (3 layers)
//   visor_mark_red
// So the color changes happen in the bottom 3 layers and the top 3 only.
// view_visor is a picture. Never slice it.
//
// Build with ./build.sh, which runs visor.py first.

use <../Makers Mark/mark.scad>
include <visor_geom.scad>

part = "view_visor";  // visor_black | visor_silver | visor_gold | visor_mark_silver | visor_mark_red | view_visor
mark = true;

layer_h = 0.2;
total = 2.0;          // stiff enough that the visor doesn't flex off the stem when it's pulled out
inlay = 0.6;          // 3 layers: proven on the Halloween bookmarks and the BX mark
mark_w = 20;          // the red x is 9.0 mm3 at 18, and Studio rescales parts under ~9 (DESIGN-NOTES 2026-11-11)
mark_depth = 0.6;     // passed to the mark library explicitly: `use` hides its bx_mark_depth
mark_at = [geom_stem_x, 22, 0];   // centered across the stem, near its foot, underneath

assert(abs(inlay / layer_h - round(inlay / layer_h)) < 1e-6, "inlay must be whole layers");
assert(total - inlay - (mark ? mark_depth : 0) >= 0.6,
       "the plate between the top inlay and the mark must be at least 3 layers");

module plate() {
    difference() {
        linear_extrude(total) outline2d();
        translate([0, 0, total - inlay]) linear_extrude(inlay + 1) pocket2d();
        if (mark) translate(mark_at) bx_mark_pocket(mark_w, mark_depth, face = "bottom");
    }
}
module art() translate([0, 0, total - inlay]) linear_extrude(inlay) children();

if (part == "visor_black") plate();
else if (part == "visor_silver") art() silver2d();
else if (part == "visor_gold") art() gold2d();
else if (part == "visor_mark_silver") translate(mark_at) bx_mark_inlay(mark_w, "B", mark_depth, face = "bottom");
else if (part == "visor_mark_red") translate(mark_at) bx_mark_inlay(mark_w, "x", mark_depth, face = "bottom");
else if (part == "view_visor") {
    color("#161616") plate();
    color("#9a9ea3") art() silver2d();
    color("#c9a227") art() gold2d();
}
else assert(false, str("unknown part ", part));
