# Build prompt: colorblind friends see everything (small build)

STATUS: FINAL, APPROVED by Biscu 26 Dec 2026, 18:14 UTC ("Build it like this"). ORDER: after "more XP kept at death", the eleven areas part A and the three hills; one build at a time.

Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, lower effort, one fresh chat, one branch on the branch of the build right before this one (the three hills; the newest line in now.md names the pull request), one draft pull request, your own git worktree. Read docs/working-rules.md and only the code named here. Don't merge.

BISCU'S RULE (26 Dec 19:54 local): NO arrows, NO X, no signs over the world. They feel like cheating and kill the mood. The world itself must show it.

GOAL: nothing in the game is told by red against green alone, and it still looks like an island. Always on, for everybody. Checked on real game pictures with a colour vision simulation: project files colorblind/3-in-the-world-what-you-see.png and 4-in-the-world-what-your-friends-see.png.

## Build
ALL ART IS FINISHED. Don't draw or repaint anything (Biscu: all drawing is done on Opus). Copy the pictures from project files colorblind/art/ over the ones with the same path under the repo's art/: spots/berry_bush, spots/berry_bush_empty, plants/berry_ripe, plants/berry_ripe_sad, items/cooked_fish, items/cooked_big_fish, items/cooked_crab, and three new ones: plants/sprout_good, plants/sprout_poor, plants/sprout_flat. Same sizes as today (bushes 32x24, sprouts 28x28, items 16x16). Make the matching .aseprite files in art/source by converting the PNGs, no redrawing, and don't run the old gen scripts over them. The pictures were made against PR 94: if `git diff` between PR 94's head (commit 03bcb49) and your base shows that an earlier build changed one of the seven old files, don't overwrite it; stop on that one file and tell the coordinator. Pictures 3 and 4 show the look in the game, picture 5 the seedling and the final crab (it wins over the crab in 3 and 4).
1. **Berries** (worst case: with red-green colorblindness a full and an empty bush look the same). art/spots/berry_bush.png, art/plants/berry_ripe.png, berry_ripe_sad.png: rounder berries in small bunches, lit from the upper left. Light and dark do the work, not the red.
2. **A picked bush looks picked**: art/spots/berry_bush_empty.png gets gaps in the leaves with bare brown twigs. Only this picture; a planted bush that isn't ripe yet (berry_full) stays leafy, since nobody has picked it.
3. **Where a build can stand** (`_draw_ghost` in scripts/world.gd, green / red tint today). Can stand: upright and bright, about Color(0.95, 1.3, 0.9, 0.85). Can't: dark, about Color(0.45, 0.12, 0.12, 0.7), and tipping over by 14 degrees round its foot, with a quick soft lean (about 0.1 s; at once with Calm effects on). Flat things (deck, floor) only go dark, they don't tip. The same for the chicken pen, both its layers together. The alarm line: bright and tight when it's allowed, dark and sagging when not.
4. **Planting** (`_draw_plant_ghost`, red / green / white / yellow ring today). The preview seedling shows it by its pose, the ring stays as it is: good ground (green ring, mood 2) = sprout_good; poor ground (yellow ring, mood 0) = sprout_poor; not allowed (red ring) = sprout_flat; white ring = the sprout of today. Draw the three new pictures in their own colours, only slightly see-through (alpha about 0.85), not tinted red or green. The pose follows the ring exactly, so it never gives away what the player hasn't learned. Only the preview changes: a plant already in the ground keeps its pictures.
5. **Raw or cooked**: grill marks on cooked_fish and cooked_big_fish; the cooked crab has no more white eyes. The rest of the cooked food already differs by shape or steam.
   **The setting that already exists**, "Stronger colours" (access.colours): nobody can guess who it is for. New words in lang/game.csv: "Colorblind colours", line under it "Blue and orange instead of green and red". Keep the key, so saved settings stay. It covers bars, fight words and tool wear, as today; add the ghost, the alarm line and the planting ring.
6. Copy project file colorblind/see_colorblind.py to tools/ (needs Pillow and numpy; if numpy is missing on this PC, ask before you install it).
7. docs/art-direction.md: add the four rules below.

## The four rules (for docs, and for every later art or build)
1. The world shows it, never a sign: shape, light and dark, how it stands or droops, movement, sound. No arrows, X marks or icons over things.
2. Light and dark do the work, red only decorates. Red on green vanishes, at night completely.
3. Two states of one thing need two outlines or poses (picked bush = bare twigs), not only another colour.
4. Look before it's done: run tools/see_colorblind.py on a real game picture, by day and by night. If the two can't be told apart in all four views, change the shape or the brightness.

## Leave alone (checked, already fine)
Heavy strike (teeth on its rim) and light strike; perfect guard (hooks); food, water and health bars (own icon, own place, an arrow when low); down and sleeping survivors (cross, words); sound marks (own symbols); tool wear (the length tells it); shirts (the name tells it); fire (its size tells it).
No full-screen colour filter: the IGDA accessibility group advises against it, https://igda-gasig.org/how/platform-level-accessibility-recommendations/do-not-implement-colorblind-filters/

## Rules that always apply
Food is plentiful: change no amounts, no spawns, no balance. No new action times. No protocol change, no save change. Update the existing experimental exe only, never a new name, never the main exe, server or zip. Test windows open on --screen 0 or without a window (his main monitor is --screen 1). Soft outlines, one asset set.

## Tests
While working run only the affected tests: ui_checks, settings_checks, plant_checks, make_checks. Add: the dark tipping look shows exactly when placing is refused; the seedling shows good or poor ground only for a kind the player has learned; an old settings file with access.colours still loads. The new pictures load and have the sizes above. Take one before/after game picture of berries, of the build ghost and of the seedling, and run see_colorblind.py on both. One full `python tools/check.py` at the very end, never inside a timeout. Then export the experimental exe (ask him to close the game first).

## For Biscu to test
1. Find a berry bush, pick it empty: can you tell full from empty at the far zoom, by day and at night?
2. Try to place a wall on a fire, on water and too far away: does it feel like it wouldn't stand?
3. Hold a seed you know over different ground: does the seedling stand tall or droop?
4. Cook a big fish and hold it next to a raw one.
5. Settings, Accessibility: turn on Colorblind colours, press Apply, build something: blue and orange.
6. Best test: let a colorblind friend do 1 to 4 without telling them what changed.

## For the other plans (not in this build; each uses the four rules)
- Poison ivy: red leaves vanish in green (the simulation gives almost no difference). Tell it by shape: three glossy drooping leaves, climbing a trunk.
- Heat: a red screen edge says little; use shimmering air and sweat. The planned ice on the screen for cold is fine.
- Areas: neighbours differ in how light the ground is and in their plants, not only in hue.
- Food going off: a small olive dot on the slot today; later let the food itself look bruised.
- Map pens: green and red, and blue and purple, look close for some players. The pen names already help; don't change the colours, or saved drawings change.
- Wasps and bees: size, flight and buzzing already tell them apart.
