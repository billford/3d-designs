# Gift Box Planter Shell

![Gift Box Planter Shell: Christmas Pot Cover](images/with_tree_front.jpg)

**Also on MakerWorld:** [Gift Box Planter Shell: Christmas Pot Cover](https://makerworld.com/en/models/3673133-gift-box-planter-shell-christmas-pot-cover)

A wrapped present that a potted plant hides inside. It's a white box with a red
ribbon running up the middle of each side and under the floor, a lid line near
the top, and a big bow in relief on the front of the lid. Drop a plain
store-bought pot into it and the pot disappears: the box stands 6 mm taller
than the pot's rim, so you see the plant, not the plastic.

It's a shell, not a planter. The plant stays in its own pot, which stands on
ribs above the floor. Water that drains out of the pot runs down between the
ribs into the floor, below the pot's base.

Sized for a **9" (229 mm) round pot, 229 mm tall, with straight sides**: the
cheap grocery-store kind that small Christmas trees come in. The outside is
about **250 × 254 × 252 mm**. Other pot sizes are a parameter change (see
Remixing).

## Files

| file | color | what it is |
|---|---|---|
| `present_box.stl` | white (a speckled "marble" PLA is shown) | the box, lid and floor |
| `present_ribbon.stl` | red | the ribbon on all four sides and under the floor, and the bow |
| `present_mark_silver.stl`, `present_mark_red.stl` | silver, red (optional) | the designer's mark, inlaid under the floor |

## Printing

**PLA, 0.4 mm nozzle, 0.2 mm layers, no supports, no brim.** About 840 g and
roughly 13 hours (the slicer's estimate).

1. Import all four STLs together. When the slicer asks, load them as **one
   object with several parts**. They're already in position, so don't move
   them.
2. Assign the box white, the ribbon red, and the two mark files silver and red.
   Leave the mark files out and the mark prints as a shallow engraving.
3. Turn the object so the **bow faces the front** of the printer, and set the
   **seam position to Back** (Bambu Studio: Global → Quality → Seam). The seam
   then runs up the plain back of the box, not through the bow.

**It needs a big printer.** The box fills a 256 mm bed, which leaves no room
for a prime tower. It was printed on a **Bambu Lab H2D** with the prime tower
**off**, each color on its own nozzle, so the color changes are nozzle
switches rather than filament swaps. A 256 mm printer fits it only just, if at
all: check your printer's no-go areas on the bed (the P1S has one in a front
corner). With no room for a tower, expect some color bleed at the ribbon's
edges. For a smaller printer, make a smaller box (see Remixing).

The ribbon runs under the floor as well as up the sides. That joins the four
ribbon bands into one piece, so nothing in red ever starts in mid-air.

## Using it

Put the pot in. It stands on the ribs, with 4 mm of space on every side. Water
that drains through the pot's holes collects in the floor, under the pot's
base, so the roots never sit in it. **It catches drips; it isn't a reservoir.**
Water gently, and tip out anything that collects, because a PLA print isn't
guaranteed watertight over weeks.

## Remixing

The release zip has the full source under `source/`. Keep its folders side
by side: `present.scad` uses `../Makers Mark/mark.scad`. The settings at the
top of the file are:

- `pot_d`, `pot_h`: **your pot**, measured across the rim and from the base to
  the rim. The box, ribbon and bow all follow from them.
- `clear` and `hide`: the space round the pot, and how far the box stands above
  its rim.
- `lid_h`, `band_w`, `bow_s`: the lid's height, the ribbon's width, and the bow's
  size.

Asserts stop the render if the box gets too tall or deep for a 325 × 320 ×
325 mm printer, if the bow would reach round a corner or off the lid, or if a
wall drops below 1.2 mm. Every slope on the lid's skirt and on the bow's relief
is 40° from vertical or less, so it prints without supports.

## License

CC BY-NC-SA 4.0, see `LICENSE`. The BX mark is the designer's signature and
isn't covered by this license. Remixes must not reuse it.
