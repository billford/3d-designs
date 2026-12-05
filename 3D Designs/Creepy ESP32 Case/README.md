# Creepy ESP32 Case: Skeleton Hand Lid, Snap-Fit

![Creepy ESP32 Case, Skeleton Hand Lid, Snap-Fit](images/hand_box_3.jpg)

**Also on MakerWorld:** [Creepy ESP32 Case, Skeleton Hand Lid, Snap-Fit](https://makerworld.com/en/models/3754720-creepy-esp32-case-skeleton-hand-lid-snap-fit)

A snap-shut case for a small ESP32 board (about 70 × 28 mm, USB-C on one
end), with a skeletal hand clawing its way up out of the lid through a ring
of broken shards. No screws, no glue, no supports.

About 83 × 36 × 16 mm, plus the hand: 71 mm tall overall.

## Files

| file | color | what it is |
|---|---|---|
| `base.stl` | any (not metallic) | the tray the board sits in |
| `base_mark_silver.stl`, `base_mark_red.stl` | silver, red | the designer's mark on the underside. Optional: leave them out and it prints as an engraved mark |
| `lid.stl` | any (not metallic) | the lid plate and the broken shards |
| `lid_hand.stl` | bone (off-white or tan) | the hand |

It looks best with a bone hand on a dark lid, but the photos are one color
(gold), and that works too.

Yes, I know about the stringing on the fingers in the photos. It made the
hand creepier, so I left it on purpose.

## Printing

PLA, 0.2 mm layers, no supports, no brim. Everything fits on one plate.

- **Base:** prints open side up, as exported. Load the two mark files with it
  as one object if you want the mark inlaid.
- **Lid:** import `lid.stl` and `lid_hand.stl` together as **one object with
  two parts**. They're already positioned. Give the hand a bone color. It
  prints flat, hand up. For a one-color lid, give both parts the same
  filament.
- With two or more colors, drag the prime tower clear of both parts.

The fingertips are thin, so expect a little stringing up there. Leave it:
the fine hairs make the hand creepier.

Keep metal and metallic or "silk metal" filament away from the antenna end
(the end without the USB window). Plain PLA doesn't block Wi-Fi or
Bluetooth.

## Your board

It was built for a board about 70 × 28 × 1.6 mm with no headers soldered on,
parts up to 3.5 mm tall on top, a USB-C socket in the middle of one short
end and the antenna at the other. The window is 24 mm wide, so the socket
can be anywhere in the middle two thirds of that end, and a straight USB-C
plug's housing passes right through it.

Two stops hold the board against the USB end, so the length matters: a
shorter board would slide away from the window. For any other board,
measure it and change `board` (and `parts_h` if anything on top is taller)
in `hand_box.scad`. Everything else follows.

## Assembly

1. Drop the board in, components up, USB-C socket at the window end. It sits
   on four corner pads, so solder bumps underneath clear the floor, and two
   stops at the far end leave 5 mm of space round the antenna.
2. Plug in the cable through the window.
3. Press the lid in until it clicks. Four flexible tongues in the lid's long
   edges snap under a ridge in the walls.

**Opening it:** pull up on the forearm, not the fingers, or lever the lid up
at the notch above the USB window.

## How it works

- **The snap.** A lid with a hand on top can't print upside down, so it can't
  have the usual flexible fingers hanging under it. Instead, each tongue is
  cut in the plane of the lid by a slot behind it, so it bends sideways,
  along the layer lines, which is PLA's strong direction. Strain is under
  1%, and it takes roughly 25-30 N to pull off.
- **The hand.** Every bone is a hull of two spheres, and every one leans less
  than 45° from vertical, so the hand prints without supports. A finger can't
  curl down past that, so the forearm and palm lean back and the fingers curl
  forward. Relative to the palm the tips bend about 50°. The model asserts
  each bone's angle.

## Remixing

Everything is in `hand_box.scad`, with the board size and clearances as
parameters at the top. Keep the `Makers Mark` folder one level up: it uses
`../Makers Mark/mark.scad`. Render each part with OpenSCAD, for example
`openscad --render -D 'part="lid_hand"' -o lid_hand.stl hand_box.scad`. The
parts are `base`, `base_mark_silver`, `base_mark_red`, `lid` and `lid_hand`;
`view_assembly` is a picture, not a print.

Then run `python weld_stl.py lid_hand.stl` and `python weld_stl.py lid.stl`
(Python with numpy). The bones cross at shallow angles and leave
near-duplicate vertices that mesh checkers count as open edges; the script
joins them and proves the mesh watertight.

The model checks its own constraints when it renders (tongue strain, wall
thickness, every bone's angle, the gaps between the fingers) and stops with
a message if a change breaks one.

The BX mark is the designer's signature and is not covered by this license.
Remixes must not reuse it.

## License

CC BY-NC-SA 4.0. See `LICENSE`.
