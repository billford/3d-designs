# Falling Knight

![Falling Chess Knight, Cartoon Figure, No Supports](images/knight_1.jpg)

**Also on MakerWorld:** [Falling Chess Knight, Cartoon Figure, No Supports](https://makerworld.com/en/models/3727812-falling-chess-knight-cartoon-figure-no-supports)

A cartoon chess knight caught in the middle of falling over backward: arms
flung up, eyes wide, mouth open. It balances on the back edge of its base,
held by a hidden pin in a small red-and-green checkerboard tile. Made as a
photo prop, and it works just as well on a desk or a shelf.

The knight is 89 mm tall and 34 mm across the base. The tile is 66 × 66 mm.
Prints quickly: about 13 g and 11 g.

## Files

| print | file | color |
|---|---|---|
| 1. knight | `falling_knight.stl` | white (or any color) |
| | `falling_knight_mark_silver.stl`, `falling_knight_mark_red.stl` | silver and red (optional): the designer's mark under the base |
| 2. tile | `falling_tile.stl` | green: the board and the pin |
| | `falling_tile_dark.stl` | red: five of the squares |

## Printing

**PLA, 0.4 mm nozzle, 0.2 mm layers, no supports, no brim.**

1. **The knight** prints upright on its base. Every overhang (the arms, the
   fingers, the jaw) is kept within what a printer bridges unsupported at
   0.2 mm layers. To add the mark, import the three `falling_knight` STLs
   together and load them as **one object with several parts**. They're
   already in position, so don't move them. Or print `falling_knight.stl`
   alone: the mark then prints as a shallow engraving.
2. **The tile** prints flat with the pin up. Import both `falling_tile` STLs
   together as one object with several parts. The red squares are in the top
   three layers.

The two-color tile looks best, but one color works too: print
`falling_tile.stl` alone.

## Putting it together

Push the knight's base onto the pin. The hole is near the back rim, so the
knight sits tipped back at about 28°, on the edge of its base.

## Remixing

`knight.scad`. Keep the `Makers Mark` folder one level up: it uses
`../Makers Mark/mark.scad`. Render each part with OpenSCAD, for example
`openscad --render -D 'part="knight"' -o falling_knight.stl knight.scad`;
the part names are at the top of the file. `weld_stl.py falling_knight.stl`
(Python with numpy) then tidies the knight and tile meshes. The main settings
are:

- `tilt`: how far it has fallen back.
- `arm_up`, `arm_back`, `fingers`: the pose of the arms and hands.
- `tile_n`, `square`: the size of the board.

The BX mark is the designer's signature and is not covered by this license.
Remixes must not reuse it.

## License

CC BY-NC-SA 4.0. See `LICENSE`.
