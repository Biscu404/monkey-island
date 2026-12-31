# Vines on the trunks (drawn 31 Dec 2026; nothing is in the game)
**IDEAS ONLY.** These pictures were made with a script. Biscu, 31 Dec: all art is drawn in Aseprite. Do not put them in the game. The building steps below still hold for the Aseprite pictures if they keep the same frames.
Three looks: `ivy` (climbs from the foot), `liana` (winds round), `curtain` (hangs from under the crown).
Make them again from the repo root: `python3 art-lab/vines/vines.py OUTDIR` (needs Pillow). `atlas.py` and `page.py` made the try-out page (paths point to /tmp/v).

## The frames
`frames/<look>_<tree>.png`, for the 4 big and 3 medium trees in tree_art.gd. 31 frames side by side; each has exactly the size of
that tree's `trunk` picture, so it is drawn at the same `dst`, over the trunk and under the cuts and the crown. The shade on the bark is in it.
- 0: standing. 1-10, 11-20, 21-30: first, second and last part comes loose and drops, 12 frames a second.
- 10, 20 and 30 are the resting pictures after each part. In 30 the trunk is bare and everything lies in a heap at the foot.
The seven falling pictures (`poses`) need no vines: the last part drops before the tree goes over.

## Building it (Sonnet)
1. Today: vine spots are made in island_decor.gd around line 1200 (rules "at": "tree", salts 66, 74, 76, 77 in tune.gd), as a loose
   picture 30-40 units from the trunk. The spot already remembers its tree in `d.mats[-1][3]`; `mats_in` hides it when that tree is gone.
2. Draw frame 0 on the tree in draw_trunk and draw_young, after _draw_foot and before _draw_cuts, with the same tint (faint when you
   stand behind it). Stop drawing the loose vine.png for these spots. Keep the picking spot reachable in front of the trunk.
   One tree can have several vine spots (more than one rule): one picture per tree, bare only when all of them are picked.
3. Picked: the trunk is bare until the spot grows back (0.25 day, as now).
4. Cutting: the part that drops follows the share of the cutting done (total(chip) / need): a third, two thirds, all of it. Play the ten
   frames once from the moment the share is passed, then rest on 10, 20 or 30. Big trees are cut by two people from both sides: use the sum.
   The last hit starts the fall at once, so play 21-30 at the foot over the stump while the tree goes over.
   A cut left alone heals (CUT_HEAL_SECS): go back to frame 0.
5. Landing: put the vines that still hung there on the ground as `vine` items in `land` (host), one per unpicked spot. Then the heap
   picture goes and the items lie there. Today they are lost with the tree. Do not give a vine that was already picked.
6. Not on small trees (stem 6 px), palms, fallen logs or burnt trees. Loose vines without a tree (salt 505, White Sands and Crab Rocks) stay as they are.
7. Tests: a picked vine leaves the trunk bare; cutting gives exactly the unpicked vines; a neighbour's vines stay; both players see the same.
