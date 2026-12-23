# Art list: materials and first builds

Every file below is a placeholder. To use new art, replace the file and keep its name: nothing else changes.
The camera looks down at an angle. **1 pixel in the file = 2 units in the world** (a survivor is about 34 units, so about 17 pixels, tall). Transparent background, muted island colours, thin dark outline. `python tools/gen_placeholders.py` repaints only files that are missing, so your art is safe.

## Materials
The same picture is used on the ground, in the survivor's hand and in the item slot at the bottom of the screen.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/materials/branch.png` | 16x16 | a fallen branch with two twigs | lying on the ground near trees |
| `art/materials/stone.png` | 16x16 | one grey stone (not the fighting rock) | on sand and at the foot of mountains |
| `art/materials/palm_leaf.png` | 16x16 | one palm frond | beside a palm trunk |
| `art/materials/vine.png` | 16x16 | a few hanging vine strands with small leaves | at the foot of forest trees |
| `art/materials/moss.png` | 16x16 | a soft clump of moss | on rocks and tree roots |
| `art/materials/dry_grass.png` | 16x16 | a tied tuft of yellow grass (must stand out from green tufts) | at the top of beaches, by the volcano |

## Cooked fish
| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/items/cooked_fish.png` | 16x16 | a browned fish with grill marks | in hand and in a slot |
| `art/items/cooked_big_fish.png` | 16x16 | the same, bigger | in hand and in a slot |

## Builds
The bottom middle of the file is where it stands. An unfinished outline is the same picture, faded, with a ring or square round it.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/builds/campfire_lit.png` | 24x24 | ring of stones, crossed branches, flames | burning; the game adds the warm glow itself |
| `art/builds/campfire_out.png` | 24x24 | the same ring with ash and charred wood | after the wood runs out |
| `art/builds/leaf_stash.png` | 24x20 | a small box covered with palm leaves | the owner's name and item count are written above it |
| `art/builds/leaf_wall.png` | 16x24 | one section of woven leaf wall between two branch posts | repeated side by side and one behind another, so its left and right edges must join; it stands on a square 16 px wide |

The wind, firelight flicker and shadows are not part of the files. A file of another size also works (it is drawn at the same 2 units per pixel), but check the wall still joins up.
