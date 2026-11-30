# Christmas Picture Frame

![Christmas Picture Frame 5x7 with Stand, Multicolor](images/front.jpg)

**Also on MakerWorld:** [Christmas Picture Frame 5x7 with Stand, Multicolor](https://makerworld.com/en/models/3717476-christmas-picture-frame-5x7-with-stand-multicolor)

A standing frame for a **5 × 7 in (127 × 178 mm)** photo, in portrait. It has
red-and-white peppermint stripes all the way round, a holly sprig in the top
corner, and a white banner along the bottom that reads **Christmas 2026** in
green. It stands leaning back in a green base.

The frame is 157 × 228 mm and 6.4 mm thick. The base is 178 × 69 mm.

## Files

| print | file | color |
|---|---|---|
| 1. frame | `frame_white.stl` | white |
| | `frame_red.stl` | red: the stripes and the holly berries |
| | `frame_green.stl` | green: the outlines, the banner, the lettering and the holly leaves |
| 2. back | `back.stl` | white |
| | `back_mark_silver.stl`, `back_mark_red.stl` | silver and red (optional): the designer's mark |
| 3. stand | `stand.stl` | green |

## Printing

**PLA, 0.4 mm nozzle, 0.2 mm layers, no supports, no brim.**

1. **The frame.** Import the three `frame_` STLs together. When the slicer
   asks, load them as **one object with several parts**. They're already in
   position, so don't move them. Set each part's color. The frame prints
   **face down**, so the art is on the smooth side that sits on the bed, and
   all three colors are in the first three layers. Everything above that is
   white, so the color changes stop after the third layer. Fits a 256 mm bed
   with room for a prime tower beside it.
2. **The back.** Import the three `back` STLs as one object (or just
   `back.stl`; the mark then prints as an engraving). It prints outside face
   down.
3. **The stand.** One color, flat.

## Putting it together

Lay the frame face down. Drop the photo into the pocket, and add a thin clear
sheet in front of it if you have one (up to about 1 mm). Slide the back plate
down into the dovetail from the top edge until it stops. To open it again, push
up at the finger notch. Then stand the frame in the base's slot. It leans back
12°.

## Remixing

`frame.scad`. Keep the `fonts/` folder beside it, and keep the `Makers Mark`
folder one level up: it uses `../Makers Mark/mark.scad`. `build.sh` rebuilds
every part. The main settings are:

- `year` and `words`: the banner text.
- `photo_w`, `photo_h`: the photo size. Swap them for landscape.
- `border`, `banner_h`, `stripe`, `stripe_a`: the frame's proportions and the
  stripes.
- `slide_c`, `slot_c`: the clearances on the back plate and the stand.
- `lean`: how far the frame leans back in the stand.

Asserts stop the render if the frame grows past 230 mm, if a holly leaf no
longer fits the border, or if the dovetail gets too flat to print at the layer
height.

**What's in the download:** the STLs and the OpenSCAD sources. The model sites
won't take a font file in the zip, so install **Lobster** (free from Google
Fonts) before rendering `frame.scad`. The tooling that builds the release
isn't included.

## License

CC BY-NC-SA 4.0, see `LICENSE`. The font, Lobster by Pablo Impallari, is
under the SIL Open Font License 1.1 (`fonts/OFL.txt`). The BX mark is
the designer's signature and isn't covered by this license. Remixes must not
reuse it.
