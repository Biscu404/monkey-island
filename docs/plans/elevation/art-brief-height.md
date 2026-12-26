# Art brief: hills, cliffs, slopes and the shore

For one fresh Sonnet drawing chat. Written 26 December 2026.
You draw examples for Biscu to judge. Nothing goes into the game, no game file, no branch, no pull request.
Biscu's words: "the game is definitely lacking elevation of terrain in any shape or form. There is no distinction
between mountains and sea right now." He asked for "a couple of example assets and drafts". So: few pieces, finished well.
He is a harsh critic. He has not picked a direction for the plan yet; these pictures help him pick.

**Changed later on 26 December:** the big hill, Table Rock, moved from Boulder Fields to Gold Plains and is a red-brown, layered
mesa (Biscu likes the idea of a mesa). Boulder Fields keeps a low hill, so scene A and the grey mossy stone below still hold. The
mesa needs its own stone colour later: same shapes and softness, the rust and clay tones of the palette.

## The one idea
**Rock stops you. Grass and sand slopes let you walk.** A player must see which is which in one second, without text.

Height is shown by five things together, never by one alone:
1. A visible wall on the side that faces the player (the bottom side of a hill on the screen).
2. Light from the upper left: left sides light, right sides dark, top edges lightest.
3. One short soft shadow on the ground at the foot, to the right and below. 10 pixels long, the same for low and tall walls.
4. Higher ground is a little lighter and drier than the ground below (about 8% per step). Lower ground is darker and wetter.
5. Things at the edge: fallen stones and longer grass at the foot, grass hanging over the top edge, fewer plants on top.

## Camera, and how a hill lies on the map
- The game looks down at an angle. A hill is NOT shifted up on the screen. The wall simply takes up ground: grass on top,
  then the wall below it, then the grass at the foot. So nobody is ever hidden behind a hill.
- All of it is drawn as ground, under people, trees and buildings. Someone at the foot stands in front of the wall
  (their head covers a bit of it). Someone on top stands on the grass above it.
- Every rock edge is about 40 pixels wide all the way round. That is on purpose: it is wider than the longest weapon
  reaches, so nobody can hit across it. Front = wall. Left and right = a sloping rocky shoulder. Back = a rim of rock
  and stones, because you can't see the back wall from here.

## Size
- This set uses the pixel size of the ground, the trees and today's mossy rocks: 1 pixel = 2 world units, shown as
  3 x 3 screen pixels. In this pixel size a standing survivor is 17 pixels tall. (The "26 art pixels" in other notes is
  the same survivor in the finer pixel size of the plane and the tools. Don't mix the two in this set.)
- One full screen is 427 x 240 of these pixels (1280 x 720 at three times). A survivor walks it from side to side in 5 seconds.
- Never scale a sprite by any other number, never turn one by script, never blur, no half-transparent pixels in a sprite.

| Thing | Size in pixels | Compared with a survivor |
| --- | --- | --- |
| Grass or sand bank at the water | 8 tall | half a survivor |
| Bank of a river or lake (far side) | 12 tall | a bit under one survivor |
| Low cliff wall, with its grass lip | 40 tall | a bit over two survivors |
| Tall cliff wall with one ledge (only if there is time) | 84 tall | five survivors |
| Rock slope up through the edge | 56 wide, 40 long, plus 12 that fades out at each end | wide enough for five side by side |

## Look
- **No strong dark outlines** on rocks, cliffs or grass (Biscu's rule). Edges come from the rock's own darkest tone, broken,
  and none at all where light hits. The older pieces listed below have black outlines: take their shapes, not their outline.
- **Everything looks like one set** and belongs beside the mossy rock groups that are in the game: rounded, soft, grey-brown,
  a little moss. A cliff should read as the same stone, only big, with flatter, broken faces and a few deep cracks.
- Four or five tones per material. Shadows go toward blue-purple, lights toward yellow. Small checker dither only between two
  neighbouring tones.
- Moss on some stones, not all. Two or three story marks per piece (a root, a crack, a fern), not ten.
- Irregular. No straight top edges, no even steps, no brick or tile pattern, no repeat you can spot.
- Colours: `reference/beyond-the-reef.gpl`. Stone #292824 #46453e #68665c #7c796c #8a8676 #a4a090. Use #292824 only in deep
  cracks. Take ground greens and sand straight from the two game screenshots.

## Reuse first (all in `/mnt/project-files/elevation/reference/`)
- `rock_group_1.png`, `rock_group_2.png`, `rock_pile.png`, `flat_rock.png`, `pebbles.png`: in the game today. Use them AS THEY
  ARE as the loose stones at the foot and on the rim. Their stone colour is the colour of the cliff.
- `boulder_5.png` (moss and vines), `cliffs_2.png` and `cliffs_6.png` (drawn on 25 December, the finer pixel size): best source for how the stone
  breaks, for ledges and hanging plants. Redraw in this set's pixel size, softer, without the black line. As they stand
  they look like a flat wall seen from the front, with no top, so they can't be used directly.
- `_sheet_cliffs.png`, `_sheet_volcano.png`: all earlier cliffs and volcanoes. Biscu has not picked one. Don't redraw them.
- `old-mountain-pass.png`: an early try. Shows what to avoid: black fringe, cobblestones, sharp zigzag edges.
- `wanted-beach-right-half.png`: the right half is the beach and sea Biscu loves ("the best pixelated water I've ever seen").
  Use that water and foam as it is. The moving version is `/mnt/project-files/sea-plan/beach-before-after.gif`.
- `game-meadow-top-half.png` (use only y 0 to 719) and `game-beach.png`: real screenshots at 1280 x 720 for ground, plants
  and trees. `survivor-17px.png`: the survivor for scale. `grain.png`: the grain that lies over the ground.
- `lib.lua`, `peaks.lua`: the Aseprite helpers behind the earlier cliffs, if you draw with Aseprite.

## Draw these four assets

**1. Cliff edge set (the important one).** Not square tiles. The island's edges run at every angle, so a cliff is a row of
overlapping stone pieces laid along a line, the way a wall of boulders would stand.
- 6 front pieces, 28 to 44 wide and 40 to 46 tall, each with its grass lip. No two alike.
- 2 left shoulders (light), 2 right shoulders (dark), about 40 wide and 32 tall.
- 2 back rim pieces, about 40 wide and 40 tall: low broken rock with grass growing between.
- 1 piece for an outer corner and 1 for an inner corner, front side.
- Proof picture: the same pieces along a level line, a line slanted about 20 degrees and one slanted about 45 degrees, each about
  200 pixels long. No gaps, no visible repeat. If it only works on the level line, the set is not done.

**2. One slope.** The way up through a cliff: trodden earth and flat stones between two rock shoulders, with grass creeping in.
Its sides are rock, its middle is clearly open. Lighter at the top than at the foot. It must say "walk here" from across the
screen. Not a staircase with even steps: nobody built it.

**3. One small hill.** About 300 x 170, made ONLY from pieces of assets 1 and 2 plus the loose stones: wall in front,
shoulders, back rim, a grassy top with room for a small camp, and two slopes (one in front, one on a side or at the back).

**4. One shore drop.** About 200 wide, from top to bottom: meadow, an 8 pixel bank with roots and hanging grass, dry
sand, wet sand, foam, shallow water, deeper water. Each step a little lower and darker or wetter than the last. The bank must look soft enough
to walk down. Add a second small strip (about 120 wide) of a river's far bank: 12 pixels of damp dark earth, then water.

## Two test scenes (427 x 240, shown at three times)
- **Scene A, a hill in the Boulder Fields.** The lower left part of a bigger hill, with one slope. Three survivors:
  one in front of the wall, one on top close to the edge, one walking on the slope. Two loose mossy rock groups, a tree at the
  foot whose crown covers part of the wall. Ground paler than the meadow (#868f78).
- **Scene B, land down to the sea.** Meadow on higher ground, a stretch of cliff on one side that turns into the soft bank on
  the other, then beach and sea. One survivor on the meadow, one on the wet sand.
- For each scene also make the "today" version: the same place flat, as the game draws it now, so Biscu sees the difference.

## Work order
1. Look at the references. 2. Asset 1, only two front pieces and one shoulder, placed beside `rock_group_1.png` and the
survivor on real game ground. Judge that before drawing the rest. 3. The rest of asset 1 and its proof picture. 4. Assets 2, 3, 4.
5. Scenes. 6. One round of fixes.

Judge every piece yourself at normal size and at three times size, as a harsh critic. Redraw if any answer is no:
- Squint, or make it grey: is it still clear which ground is higher?
- Can you point at where you can walk up, in one second?
- Does the stone look like the mossy rocks beside it?
- Is there no black line around anything, and no spot where the repeat shows?
- Turned upside down, does the hill look like a pit? It should. If it looks like a pit the right way up, the light is wrong.

## Deliver
- PNG files in `/mnt/project-files/elevation/drafts/`: `cliff_front_1.png` ... , `cliff_left_1.png`, `cliff_right_1.png`, `cliff_back_1.png`,
  `cliff_corner_out.png`, `cliff_corner_in.png`, `slope_1.png`, `hill_small.png`, `shore_drop.png`, `river_bank.png`,
  `proof_angles.png`, `scene_a_today.png`, `scene_a_new.png`, `scene_b_today.png`, `scene_b_new.png`, and the script or source files.
- Show Biscu the two scenes first, today beside new, in one message with very few words, and ask one question: does this look
  like height to you? The pieces come after, as one sheet. Say honestly what is still weak.
- Not in this job: the volcano, waterfalls, caves, new water, animation, anything in the game.
