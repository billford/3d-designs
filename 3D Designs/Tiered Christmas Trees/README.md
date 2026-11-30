# Tiered Christmas Trees

![Tiered Christmas Trees: Star Trees in 3 Sizes](images/three_trees.jpg)

**Also on MakerWorld:** [Tiered Christmas Trees: Star Trees in 3 Sizes](https://makerworld.com/en/models/3684039-tiered-christmas-trees-star-trees-in-3-sizes)

Three abstract Christmas trees that stand on a shelf or a table. Each one is a
stack of six-pointed star tiers, each tier turned half a point from the one
below, in green with small red tips like lights. A gold star pushes onto a
peg on top, with no glue.

| size | tiers | width | height with the star |
|---|---|---|---|
| small | 3 | 41 mm | 74 mm |
| medium | 4 | 59 mm | 117 mm |
| large | 5 | 77 mm | 167 mm |

## Files

Each tree is one object of four parts, and the star is a separate print.

| file | color | what it is |
|---|---|---|
| `tree_<size>_green.stl` | green | the tree: tiers, base and the peg on top |
| `tree_<size>_red.stl` | red | the tips of every tier |
| `tree_<size>_mark_silver.stl`, `tree_<size>_mark_red.stl` | silver, red (optional) | the designer's mark, inlaid under the base |
| `star_<size>.stl` | gold | the star for that size of tree |
| `stars_plate.stl` | gold | one star of each size on one plate |

`<size>` is `small`, `medium` or `large`. The star for each size fits that
size's peg. The photos show a glitter green, a red and a gold PLA.

## Printing

**PLA, 0.4 mm nozzle, 0.2 mm layers, no supports, no brim.** About 8 g, 20 g
and 42 g for the small, medium and large tree. A star is a gram or two.

1. **A tree.** Import the four STLs for one size together. When the slicer
   asks, load them as **one object with several parts**. They're already in
   position, so don't move them. Set green, red, silver and red. Leave the two
   mark files out and the mark prints as a shallow engraving under the base.
   The tree prints standing up, on its base.
2. **The stars.** Flat, one color, the back on the bed. Print them as their
   own job, not on the tree's plate: a lone star doesn't need color changes.
   Several stars fit on one plate. Leave about 10 mm between them.

The red tips are on many layers, so a tree has a lot of color changes. On a
single-nozzle printer with an AMS that means a lot of purge, so put several
trees on one plate to share it. On a two-nozzle printer, put green on one
nozzle and red on the other. Expect a few fine wisps at the tips; they pull
off.

## Putting it together

Push the star onto the peg on top of the tree. The hole in the star's collar is
diamond-shaped, the same as the peg, so the star faces forward when it's on.
It holds by friction (0.22 mm clearance a side), with no glue.

## Remixing

`trees.scad`. Keep the `Makers Mark` folder one level up: it uses
`../Makers Mark/mark.scad`. The main settings are:

- `SCALES`: the three sizes. The number of tiers per size is in `tiers_for`.
- `R0`, `q`, `k`: the bottom tier's size, how fast the tiers shrink, and the
  waist between them.
- `points`, `valley`: the star shape of each tier.
- `red_f`: how much of each tip is red.
- `clear`: the star's fit on the peg. `collar_wall`: the walls around the
  star's hole.
- `n_large`, `n_medium`, `n_small`: for `part=stars_batch`, a plate of as
  many stars as you need.

Asserts stop the render if a tier's underside gets too flat to print at
0.2 mm layers, or if the walls around the star's hole get thinner than 1.2 mm.

## License

CC BY-NC-SA 4.0, see `LICENSE`. The BX mark is the designer's signature and
isn't covered by this license. Remixes must not reuse it.
