# Flushed? Bathroom Switch Plate

![Flushed? Bathroom Switch Plate, 2-Gang Decora](images/flushed_1.jpg)

**Also on MakerWorld:** [Flushed? Bathroom Switch Plate, 2-Gang Decora](https://makerworld.com/en/models/3734526-flushed-bathroom-switch-plate-2-gang-decora)

A bathroom light switch cover that asks the one question that matters:
**FLUSHED?** in chunky letters, under a row of bubbles that make the plate's
top edge. It covers two US rocker (Decora) switches side by side.

About 116 × 167 mm and 6 mm deep. Below the lettering it is exactly a
standard 2-gang Decora plate (4.56" wide, 4.5" tall), so it fits anywhere one
does. The lettering panel adds 38 mm of plate **above** the switches, plus the
bubbles. Check there is clear, flat wall that high.

## Files

| file | color | what it is |
|---|---|---|
| `flushed_body.stl` | silver (shown), or white | the plate, and the bubbles' rims and shine dots |
| `flushed_text.stl` | red (shown) | FLUSHED? |
| `flushed_bubbles.stl` | black (shown) | the bubbles |
| `flushed_mark_silver.stl` | any color that isn't the body's | the designer's mark's B, between the bottom screws |
| `flushed_mark_red.stl` | red | the mark's x |
| `flushed_gauge.stl` | anything | a quick one-color fit test, printed on its own |

The photographed plate takes three filaments: silver, red, black. The B is in
the body's silver there, so it all but disappears; give it any other color if
you want it to show.

## Print the gauge first

`flushed_gauge.stl` is just the plate around the two switches: both openings,
all four screw holes and the hollow back, without the lettering panel. It is
a short print in one color. Screw it on and check:

- each rocker sits in its opening without rubbing, and rocks freely
- all four screws go in and tighten, and their heads sit in the countersinks
- the plate's edge sits on the wall all round

**If one side stands off the wall,** your two switches don't sit at the same
depth: it's common when one has been replaced (a smart switch beside an old
rocker, say). See "Uneven switches" below.

## Printing

**A multi-color printer (an H2D, or a P1S/X1/A1 with an AMS), PLA, 0.2 mm
layers, no supports, no brim.** About 1.5 to 2.5 hours, depending on the printer and how fast it changes colors.

1. Import the five plate STLs (not the gauge) together and load them as
   **one object with several parts**. They're already positioned.
2. Give each part its filament from the table.
3. It prints **face down**: the artwork is on the bed, so it comes out smooth
   (a textured plate gives the face its texture, as in the photos), and every
   color change happens in the first 0.6 mm. The back, with the hollow for
   the switches, faces up.
4. Drag the prime tower fully onto the bed, clear of the plate.

Studio may warn about separate bodies in the lettering and bubble parts: each
holds several separate pieces of artwork. That's expected.

## Mounting

Four #6-32 oval-head screws, the same ones a standard plate uses, into the
switches' mounting straps, 3-13/16" (96.8 mm) apart top to bottom.

## Uneven switches

The plate is built around one number, `step`, at the top of
`switchplate.scad`: how much further from the wall the left switch sits than
the right one (negative if it's the right one). The plate grows `step`
deeper, and the screw bosses on the high side get shorter, so it sits flat on
the wall with both switches screwed tight. It must be a whole number of 0.2 mm
layers.

To find it: screw the gauge to the switch that sits **lower** (closer to the
wall) only, and measure the gap at the plate's opposite edge. The step is a
little under that gap: about 1.2 mm for a 1.9 mm gap. Set it, rebuild, and
reprint the gauge to check. A stepped plate is deeper, so it may need
1/2" screws.

## Remixing

- **The artwork** is drawn in `art.py` (Python, with shapely and matplotlib)
  and written to `art.scad`: the plate's outline, the bubbles and the
  lettering. The script asserts that every bubble joins the plate, that the
  lettering clears the screws and the bubbles, and that it fits the plate's
  width. The lettering is set in Luckiest Guy (Apache License 2.0, included
  in `fonts/`), capitals only.
- **The 3D plate** is `switchplate.scad`: the step, gang spacing, openings,
  screws, depth, hollow and inlay depth are parameters at the top. The model
  asserts what it can't show: that the countersinks stay inside the overhang
  limit, that the screw bosses clear the openings and their countersinks,
  that the plate's walls are printable, and that the step and inlay are
  whole layers.

`./build.sh` regenerates everything. It needs Python 3 and OpenSCAD, and the
first run makes a `.venv/` with shapely and matplotlib. The sources keep their
folder layout, because they find each other by relative path:
`Flushed Switch Plate/` holds the plate and `Makers Mark/` is the mark
library. Keep the two folders side by side.

**What's in the download:** the STLs and the OpenSCAD sources. The model sites
don't accept scripts or fonts, so the Python, the shell script and the font
named above aren't included; the `.scad` files, including the generated
`art.scad`, open and render in OpenSCAD on their own.

## License

CC BY-NC-SA 4.0, see `LICENSE`. The BX mark is the designer's signature and
is not covered by this license. Remixes must not reuse it.
