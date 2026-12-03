# Sci-Fi Visor Bookmark

![Sci-Fi Visor Bookmark, Multicolor, No Supports](images/visor_in_book.jpg)

**Also on MakerWorld:** [Sci-Fi Visor Bookmark, Multicolor, No Supports](https://makerworld.com/en/models/3727810-sci-fi-visor-bookmark-multicolor-no-supports)

A flat, multicolor T-shaped bookmark of a sci-fi visor, seen straight on. The
visor sits above the top edge of the pages, and a black stem goes down into
the book. It has 50 gold slats in a silver frame, a nose bridge and the
temple studs.

**Fan art, for personal use only.** This is not affiliated with, endorsed by
or sponsored by Paramount, CBS Studios or the Star Trek franchise. Star Trek
and related marks are the property of their owners.

The visor is 120 × 28 mm, the stem 34 × 150 mm, and the whole thing is 2 mm
thick, about 17 g.

## Files

| file | color |
|---|---|
| `visor_black.stl` | black: the plate, which shows through as the gaps between the slats |
| `visor_silver.stl` | silver: the frame and the stem's border |
| `visor_gold.stl` | gold: the slats and the temple studs (yellow works too) |
| `visor_mark_silver.stl`, `visor_mark_red.stl` | silver and red: the designer's mark under the stem (optional) |

## Printing

**You need a multicolor printer** (AMS or similar). PLA, 0.4 mm nozzle,
0.2 mm layers, no supports, no brim.

Import all the STLs at once. When the slicer asks, load them as **one object
with several parts**. They're already in position, so don't move them. Give
each part its color. The silver and gold are flush inlays in the top 0.6 mm,
and the mark is in the bottom 0.6 mm, so the color changes happen in only six
layers. Leave out the two mark files if you like; the pocket then prints as
an engraved mark.

## Remixing

`visor.py` draws the art (it needs Python with shapely and matplotlib) and
writes `visor_geom.scad`. `visor.scad` turns that into the parts, using
`../Makers Mark/mark.scad`, so keep the `Makers Mark` folder one level up.
To rebuild, run `python visor.py`, then render each part named at the top of
`visor.scad` with OpenSCAD, for example
`openscad --render -D 'part="visor_gold"' -o visor_gold.stl visor.scad`.
The sizes, the number of slats and how far they wrap are at the top of
`visor.py`.

## License

CC BY-NC-SA 4.0: see `LICENSE`. The BX mark is the designer's signature and
is not covered by this license. Remixes must not reuse it.
