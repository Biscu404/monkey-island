BUILD PROMPT: ADD PAPER TO YOUR MAP

GOAL
A survivor can add paper to their own map (M) once. It then has twice the area, with free paper all round what was already drawn, so there is room to write. Fellowship and Challenge: better notes, still made by hand.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request. Read docs/working-rules.md, and only the parts of the code you need: scripts/drawing.gd, scripts/draw_screen.gd, scripts/craft.gd, and "Drawing" and RECIPES in scripts/tune.gd.
- BASE: the newest finished experimental branch, which must contain the chicken build (draft PR 87). The coordinator names it when it starts you; if it isn't pushed, stop and say so. Aim the pull request at that branch. Use your own git worktree. Don't merge.
- The host decides everything; clients only draw and ask. New numbers go in scripts/tune.gd as named dials with a short comment.
- Don't change SAVE_VERSION. Raise PROTOCOL by one.
- Write the tests first, in tests/draw_checks.gd and tests/make_checks.gd. While working, run only the test files you touch. Run python tools/check.py once, at the end, without an outer timeout, and show PASS. Never skip a test.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the existing experimental exe in D:\Monkey Island\experimental\ and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

1. LEAF PAPER (a new thing)
- Item "leaf_paper", label "Leaf paper". Recipe: 1 palm leaf + 1 fibre, on the ground, no action points, in the wheel group Tools.
- For now it is only a part. Its hint: "Adds paper to your map." It can be carried, stored, dropped and given like any thing.
- A later build ("Things that are truly hidden") lets people draw on leaf paper. It must reuse this item, so write that in docs/decisions.md. Don't build drawing on it now.

2. ADDING THE PAPER
- A wheel entry "Bigger map" in Tools: 3 leaf papers + 1 resin (the glue), no action points. It is a blueprint filled part by part with E like everything else, so 2 slots are enough. It follows the normal discovery rule and admin "free" mode.
- When the last part goes in, the map of the survivor who PLACED the blueprint grows, whoever put the part in. No item comes out. Tell the owner "Your map has more paper now." (and the helper "Made: bigger map.").
- Once per map. Whoever has the big map, or already has a "Bigger map" blueprint standing, can't place one: "Your map already has the extra paper." or "You are already making one." Check again when it finishes: if the map is already big, the parts drop on the ground, nothing is lost.
- If the owner has the map open at that moment, the screen shows the grown map at once.

3. THE BIG PAPER
- 1264 x 790 pixels instead of 896 x 560: 1.99 times the area, the same 8:5 shape. The old drawing sits exactly in the middle, untouched: 184 new pixels left and right, 115 above and below.
- The size belongs to each picture, not to one constant. MAP_PIXELS stays the starting size; add MAP_BIG. Today Picture._init, size_of, _span, _move_to, _canvas, _pixel, _draw_map and _on_stroke's clamp all use one fixed size: they must use the size of this picture. The host clamps strokes to the real size of that survivor's map, never to what a client says.
- The byte count tells the size: 501,760 = start, 998,560 = big. So the save and the network message need no new field. An empty picture is the starting size, so a map with nothing drawn on it must still be stored at the big size once paper is added. Keep loading the two older sizes (256 x 160 and 512 x 320) as now.
- Death, a new name (move_map), wiping and saving keep the size. Wiping clears the ink, not the paper. Whatever death does to the drawing today, it does to the paper too.
- Ink, pens, brushes and colours stay as they are.

4. THE SCREEN
- The board keeps its place and size on screen. Fit shows the whole big paper.
- The other zoom steps show the same piece of paper as today: on the big map the steps are Fit, 1x, 2x, 4x, 8x, 14x, where 1x is as much paper as the whole starting map. The starting map keeps its five steps. The rail says "Fit" or the number.
- On a small window the big map at Fit has less than one screen pixel per map pixel. In a trial at 1280 x 720 (0.81) thin lines vanished: house walls were gone and BOARS read as SCARS. Below 1, blend neighbouring pixels so no one-pixel line disappears. At 1 or more keep the crisp look.
- Opening must not get slower. show_picture fills the image pixel by pixel in GDScript: in a trial it went from about 78 ms to 175 ms on the bigger paper, and it runs again after a wipe and when the pen changes. Replace that loop for maps, for example by putting the bytes straight into a one-byte-per-pixel image and colouring it with a small shader on its own child node. Blend colours in that shader, never the colour numbers. Goal: the big map opens at least as fast as the starting map did before. Measure both, before and after, on the same computer.
- Signs, flags, graves and the map colours look exactly as before.
- Before drawing anything, check whether it was already drawn (art-lab galleries) and use that. Art: the leaf paper item, in the game's muted pixel style, listed in docs/art-list.md. The map's paper picture is stretched today; if that looks coarse or its torn edge is cut on the big paper, draw a second one with visible glued seams where the old paper ends. The seams must stay fainter than ink.

5. TESTS
- A drawing with ink in all four corners grows: every pixel sits 184 right and 115 down of where it was, and nothing else has ink.
- Growing an empty map works, and it is still big after saving and loading.
- Old saves of all three older sizes load and look the same.
- Strokes in the new margin arrive at the host. The same strokes sent for a starting map are held at its edge.
- Two survivors, one big and one starting map: each client gets its own size.
- The blueprint filled by a friend grows the owner's map and not the friend's, also with the owner offline. A second one is refused.
- Wiping, dying and coming back under a new name keep the paper.
- Pictures are still not in the snapshots. Report the bytes sent when a full big map opens (trial: 27 KB with the same ink as a 23 KB starting map, 47 KB with twice the ink).

DOCS: docs/decisions.md, docs/materials-and-recipes.md, docs/personal-map.md (a short part "Adding paper").

THINGS FOR BISCU TO TEST (your last message, with where to stand and which keys)
1. Draw an island and a few words on the normal map, then make 3 leaf papers and add them. Is everything still there, in the middle?
2. Write notes in the new margin. Is there enough room now?
3. Look at the big map on Fit. Can you still read your old small letters, or do you have to zoom?
4. Zoom through all steps and draw on each. Does the line land under the mouse?
5. Is 3 papers + 1 resin too cheap, right, or too much work?
6. Let a friend put the last piece in. Did your map grow, not theirs?
7. Close the island and open it again. Is the big map still there?
Also say: once a map has grown, an older exe shows that map empty and may save it that way, so don't open this island in an older version.
