# Build prompt: soft borders between the areas

For one fresh **Sonnet 5.6** chat on Biscu's PC. Status: Biscu picked the look on 27 December 2026 (seven stages, with a few loose patches). Start it after the colorblind help, the admin zoom and the sea, on the newest branch (ask the coordinator which one that is).

## Goal
In sector 1 the ground of two areas now meets in scattered single pixels ("looks like an infection", Biscu) and in a ladder of grass tufts along the sand. Replace both with one soft border that works between every pair of grounds, in every direction. It is only a look: walking, blocking and saves do not change.

Look to match: https://claude.ai/artifact/PwkEHQomB2ock4ZLHenQCE (press 7). Real pictures from a copy of the game: `build/built_three.png`, `build/built_stone_sand.png`, `build/built_burnt.png`.

## What is ready (project folder `borders-plan/`)
The drawing is finished. Do not redraw or retune it.
- `build/ground.gdshader`: the finished Godot shader. It replaces `scripts/ground.gdshader`. It was run in Godot 4.8 with the Compatibility renderer.
- `build/ground_ids.png`, `ground_around.png`, `ground_noise.png`, `ground_shapes.png`, `ground_marks.png`: the five pictures it reads. They go to `art/map/`.
- `build/dump_ground_ids.gd` and `build/gen_ground_ids.py`: make the first two from the areas in the code. `build/gen_ground_marks.py` makes the marks. They go to `tools/`. `source/assets.py` shows how noise and shapes were made.
- `clean-art/`: seven ground patches and a cloud shadow without dotted rims, same sizes as today's pictures. They replace the ones in `art/ground/`. `cloud_shadow.png` goes to `art/fx/`.
- `build/try-in-a-copy.diff`: the rough change that proved it, made on PR 102's branch. Read it, do not apply it blindly.

## Steps
1. **Before anything else, measure today's game** on Biscu's PC: `tests/bench_perf.gd` with scenes forest, beach, grass and pines, and the time to prepare a new map square (`tests/bench_cells.gd`). Write the numbers down.
2. Copy the files above into place and let Godot import them. The five map pictures must be imported lossless, without mipmaps, and with `process/fix_alpha_border=false`. That last one matters: `ground_around.png` uses its alpha as data.
3. `scripts/island_map.gd`:
   - `_terrain`: give the shader `ids`, `around`, `noise`, `shapes`, `marks`, `origin` (Areas.ORIGIN * scale) and `texel` (Zones.TEX_PIXEL * scale).
   - Mark the sand like the grass (`_marked(C_SAND, 254)`). The colour now comes from the pictures, so in sector 1 `_mesh` can leave out the grass, meadow and forest shapes. First check that all of them lie inside the sand shape; keep any that do not.
   - Water, bridges, rock and the thin edge at the sea stay as they are. If the sea build changed the beach, its wet sand and waves draw over this ground and win.
   - The other islands have no areas (`zones` null or not a sector). They must look exactly as before.
4. **Tree feet and grass colours** ask `ground_colour(p)` for the ground's colour. Today it reads `zones.ground(p)`; now it must follow the shader, or every tree near a border stands on a wrong-coloured spot. Write the same sums in GDScript in `scripts/islands/zones.gd` (one function that returns the colour, without the grain), reading the same pictures as Images loaded once. Keep the quick way out for the inside of an area; about 80% of the picture is that. Leave out the small tufts and chips (`marks` R and G), a foot covers them. The headless server must not need any of it.
5. **Planting:** `plants.gd soil_at` asks `decor.ground_at`, which knows only the old straight line. The new border wanders up to about 200 units (6 body heights) from it. Add `zones.shown_sand(p)`: sand has the biggest share in the shader's sums at p. Use it in `soil_at` in sector 1, so the soil is what the player sees. Existing plants keep growing and SAVE_VERSION stays 2. Leave the other uses of `ground_at` alone.
6. `scripts/scenery.gd`: remove `_plan_edges`, `T.SCENERY_EDGE_EVERY` and the `grass_edge_1..4` art with its generator lines, if no other island uses them. If the small islands do, skip it only in sector 1. In `draw_clouds` draw `art/fx/cloud_shadow.png` instead of the stretched `dark_grass_1`, at the same size on the ground and the same darkness.
7. Remove `zones.picture()` if nothing uses it any more. Search `art/ground/` and the code for other dotted rims in the ground and list them for the coordinator; do not draw new ones.

## Speed
- Ground sums per pixel are heavier than today. Without a graphics card (cloud test, 1280x720, right on a border), the ground took about 31 to 34 ms a frame instead of 10 to 11, and about 24 instead of 12 on mostly burnt ground. A real graphics card is far faster, but this was **not measured** there.
- Measure again with step 1's scenes, and once standing at (27474, 46644), where three grounds meet, at all three zooms and 1920x1080, V-Sync off.
- Limit: at most 1 ms more per frame on his PC, and a new map square no slower than before.
- If it is over the limit: every art pixel is 2 units, so the sums repeat for 5 to 16 screen pixels. Draw the ground once at art pixel size into a SubViewport a bit bigger than the screen, and redraw it only when the camera leaves that margin. Do this only if the limit is missed, and compare pictures before and after.
- Use the `godot-optimization` skill if it is there.

## Tests
- New: `ground_ids.png` still fits the areas in the code (build it in memory, compare all pixels). If the areas change later, this test must say which tool to run.
- New: `ground_colour(p)` equals the drawn picture at 200 places, half of them at borders, within 6 of 255 per colour, leaving out hills and things on the ground.
- New: `shown_sand` is true deep in sand and false deep in grass and stone, and the server gives the same answer as a player's game.
- Existing: area, draw, hill, planting and night checks. While fixing run only the affected test; run `python tools/check.py` once at the end, not inside a timeout.
- Look yourself at day and night, at all three zooms and in the far admin zoom: sand and stone (19565, 48655), three grounds (27474, 46644), burnt ground (44070, 57430). No black spots, no straight lines, no flicker while walking.
- Run `colorblind/see_colorblind.py` on one day and one night picture. Neighbouring grounds must differ in light and dark in all views. Report a pair that does not; do not recolour it.

## Rules for this build
- Food is plentiful; never limit it. No new signs, arrows or outlines. No dotted or scattered pixels in ground art any more.
- Test windows only on `--screen 0`, NEVER `--screen 1`.
- No new exe name. Export only the experimental one, for Windows AND Linux: `python tools/export.py "D:/Monkey Island/experimental" BeyondTheReef-experimental-2`. No server update, no merge, main exe untouched.
- Few steps, small chat, read only what you need, long output to a file. Haiku helpers only search code and write docs.
- Update docs/ in the same pull request (how the ground is coloured, which tool to run after changing areas). Open it as a draft on the newest branch. Copy this plan and the page's sources to `docs/plans/` and `art-lab/borders/` if they are not there yet.
- Finish with: what changed, the speed before and after, and the list below.

## Things for Biscu to test
1. Walk from sand onto stone, from stone into the forest and from grass onto the burnt ground. Is the border soft, without loose pixels?
2. Walk along the beach. The ladder of grass tufts is gone.
3. Look at the feet of trees that stand right on a border. Does the grass there fit the ground?
4. Zoom in and out on a border, by day and at night.
5. Plant something right beside the sand. Does the soil fit what you see?
6. Run a long way. Does it stutter more than before?
