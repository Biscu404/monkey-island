# Lizard, four colours (26 December 2026)

Biscu approved all four colours: grey (light grey, blue tail), sand (dark bands), blue (sea blue, pale stripe), slate (dark, lime throat).

## Files for the game

| File | Size |
| --- | --- |
| lizard_grey.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| lizard_grey_notail.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| item_lizard_grey.png | 16 x 16 |
| item_lizard_tail_grey.png | 16 x 16 |
| lizard_sand.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| lizard_sand_notail.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| item_lizard_sand.png | 16 x 16 |
| item_lizard_tail_sand.png | 16 x 16 |
| lizard_blue.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| lizard_blue_notail.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| item_lizard_blue.png | 16 x 16 |
| item_lizard_tail_blue.png | 16 x 16 |
| lizard_slate.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| lizard_slate_notail.png + .json | 168 x 192, frame 28 x 16, 6 columns, 12 rows |
| item_lizard_slate.png | 16 x 16 |
| item_lizard_tail_slate.png | 16 x 16 |

- Feet at [14, 15] in each frame. Faces right. No ground shadow. Row, loop and milliseconds of each animation are in the .json.
- The frame is bigger than the first drafts (24 x 14).
- Rows with tail: idle, walk, run, eat, hide, sleep, held, shed, dead, pushups, tail_curl, yawn.
- Rows without tail: idle, walk, run, eat, hide, sleep, held, shed, dead, pushups, tail_curl, yawn. In the no-tail sheet the "tail_curl" row is looking for the lost tail.
- "hide" shows no stone, because the game draws it. In "shed" the dropped tail is on the tail layer of the Aseprite file.

## Working files

- `grey-blue`, `sand`, `sea-blue`, `slate-lime`: the same sheets under their working names (grey, sand, blue, slate).
- `source`: Aseprite files, layers animal, tail, effects.
- `before`: the first lizard. Not for the game.
- Rebuild here: `python -I draw.py`, `python -I final.py`, `python -I page.py`, `aseprite -b --script ase.lua`.
