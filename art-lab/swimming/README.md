# Swimming survivor (approved by Biscu, 27 December 2026)
Page Biscu approved: https://claude.ai/artifact/Y6JPkbvnLA6ts97PuukA9V. Match it. Don't redraw anything.

## Files
- `frames.json`: every frame as rows of letters, the way `art.gd` draws the survivor. **Use this in the game**, so the shirt takes the player's colour.
- `swim_sheet.png`, `swim_shirt.png`: the same frames as pictures (32 x 32 each, one animation per row, in the order below). `review.png`: a quick look at all.
- `make_swim.py`: draws them (reads `scripts/pose.gd` and `scripts/art.gd`, run it again if the survivor changes).
- `page.html` + `build_page.py`: the approved page. Its script is the example for everything that is drawn by code: `figure` (body and waterline), `rings`, `Wake`, `step` and `draw` (which animation when), `sinkAt`.

## Frames
- 32 x 32 art pixels, 1 art pixel = 2 world units, facing right; mirror for left.
- **Foot point (16, 24)**: the survivor's position. Today's 12 x 17 figure sits at (10, 7) in a frame.
- `head` in the json: how far the head moved in each frame, for the headband.
- Letters: `art.gd`'s, plus `W` foam (237, 247, 237), `w` light water (158, 208, 200), `m` open mouth (60, 28, 26), `q` soft rim of an arm (98, 72, 57).

| row | animation | frames | per second | when |
|---|---|---|---|---|
| 0 | walk | 4 | - | today's walk, only to compare. The game keeps its own |
| 1 | push | 4, once | 8 | wade to swim while moving sideways; backwards when the feet find the ground |
| 2 | side | 8 | 7 | swimming left or right, and diagonals |
| 3 | front | 8 | 7 | swimming mostly up or down the screen |
| 4 | tread | 8 | 5 | holding still |
| 5 | tired_1 | 8 | 6 | stamina 30 to 20: every other round, the normal stroke in between |
| 6 | tired_2 | 8 | 7 | 20 to 10: all the time, moving or not |
| 7 | tired_3 | 8 | 8 | under 10 |
| 8 | under | 12, once | 8 | stamina gone. The screen starts to go black after 1.3 s |

The strokes run on time, not on distance, because swimmers get slower further out.

## How it sits in the water
- Waterline: first row under water = `round(24 - sink / 2)`. Sink goes 4 to 17 units while wading (as built) and on to **18** at 600 units from the coast. The frames do the rest.
- Every body pixel under that line is drawn see-through over the real sea, not covered with a coloured box: colour 30% towards (58, 120, 128), strength 0.64 (0.42 for `O` and `q`) minus 0.04 per row down, rows swaying one pixel. **Use this for wading too**, instead of the flat box in `_draw_wading`, or the look jumps at swim depth.
- `W` and `w` are never dimmed, and they move with the waterline.
- A broken light line where the water touches the body, two spreading rings (the far half behind the body, the near half in front; wider and faster when tired), and a wake of marks that drift apart and fade in 1.5 s, in any direction.
- No held item is drawn while swimming. The shadow on the ground is gone in water.
- Checked by day, at night and in the colorblind views: the head, foam and rings read by light and dark alone.

## Deepest water
- `swirls.js`: how the water pushes, first the invisible squares, then the visible swirls. `sim.js` shows how hard it is (`node sim.js`).
- Row 9 of the sheet, `tossed`: 8 frames, 8 per second, while a current is stronger than the swimmer.
- The look of the swirls is in `page.html`'s sea shader: the loop over `sw`, the bent ripples (`w0`) and the lines with `arm`, `deepen` and `rim`. Everything else in it is the game's own `sea.gdshader`.
- The invisible squares are never shown, not even by the wake. Marks of the wake drift only with the swirls.
- Added for Biscu at 20:53: deeper pushes that grow harder further out, waves over the whole middle water (`mid` in the shader; calm inside a swirl), and a small swirl about once in 100 swims (`smallOf`).
- Biscu: the swirls look about right (27 December); the invisible squares were added on Biscu's word right after.
