# Boulder Fields, drawn from zero: the plan

**How the field reads.** Inland, cool, dry and quiet. A sage-grey meadow with a pale, dry stone river winding through it. Round boulders lie in nests along that river, with grass between the nests. In the north they crowd together: that is where the hill can come later. The eye goes from nest to nest along the pale gravel.

| Height | Plant | Where | Lightness on the ground |
|---|---|---|---|
| tall | the game's own trees, few, squeezed between boulders | back and one or two nests | dark |
| tall but thin, once per field | wild card: silver sword | alone on open gravel | silver leaves, dark stalk |
| middle, on top | extra: creeping juniper | over the top of a boulder, or out of a gap | darkest green |
| middle, 9 to 12 px | cactus | open gravel in the sun | blue-green, pale dots |
| low, 7 to 10 px | rock daisy | foot of a boulder on the sunny side, or its cracks | fresh green, few flowers |
| low, 5 to 9 px | cushion moss | between the stones, against the shady side | palest green |
| flat | red moss | along the gravel, in connected mats; the mark of this area | darkest flat thing |
| flat | lichen | lit top sides of the boulders | pale on grey |
| from the game as it is | ferns, low grass, tall grass, pebbles, flint | shade gaps, meadow, gravel | |

**Not to be mixed up with Crab Rocks**
There: gold sand, dark flat wet shelves, pools, yellow crust, silver bushes, crabs. Here: grey-green grass, pale dry gravel, round boulders, pale mint lichen, red mats, blue-green cactus, a grey lizard. No water, no sand, no flat shelf.

Light from the upper left. 1 art pixel = 2 world units, survivor 17 px tall. Plants in the open stay under about 10 px so nobody can hide in them.

## Where this stopped (2026-12-26, usage limit)
Done: src/draw.py draws all 29 plant pictures (names in names.txt). Red moss, cushion moss, star moss, prickly pear, loose daisy and silver sword were redrawn once and looked at enlarged. Contact sheets in check/.
Not checked yet: game size, grey. Not redrawn: juniper, daisy_a, daisy_c, cactus_b, cactus_c.
Left:
1. Red moss C (blanket painted on a boulder top) and pale lichen A/B, painted like lichen() in walk.py on the game's rocks.
2. src/walk.py, src/page_art.py, page/index.html, page/walk.js are still the Crab Rocks copies: rewrite for this area. Game art is flat in src/ref/ (rocks_sheet.png has 3 boulders in 4 sizes plus rubble, crop off the painted shadow). Grey lizards (src/ref/lizard_grey) replace the crabs.
3. .aseprite files, _1/_2/_3 names, scene.png and scene_grey.png, walking test, private page, question to Biscu, memory note.
