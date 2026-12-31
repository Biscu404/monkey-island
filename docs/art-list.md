# Art list: materials, first builds, food and water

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
| `art/materials/dry_grass.png` | 16x16 | a rust-brown tuft with pale seed heads on a dark patch (must stand out from sand and from green tufts) | at the top of beaches, by the volcano |

| `art/materials/flint.png` | 16x16 | a near-black, sharp shard with a pale tan crust and a white glint; must not be mistaken for the grey stone | about 1 in 3 of the stones on beaches |
| `art/materials/log.png` | 16x16 | a short log with a pale cut end | where a small tree fell |
| `art/materials/resin.png` | 16x16 | an orange drop of resin | where a small tree fell |
| `art/materials/fibre.png` | 16x16 | a tied hank of green fibre | crafted |
| `art/materials/rope.png` | 16x16 | a coil of rope | crafted |
| `art/materials/plank.png` | 16x16 | two planks | crafted |

## Tools
In the hand, in the item slot and on the ground. The wear bar is drawn by the game.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/items/stone_axe.png` | 16x16 | a handle with a grey stone head, tied with fibre | the strong axe: fells faster than the flint axe |
| `art/items/flint_axe.png` | 16x16 | the same with a dark flint head | the simple first axe: cuts small trees |
| `art/items/flint_pickaxe.png` | 16x16 | a flint splinter tied to a thin crooked stick | the poor pickaxe (tools/rock_art.py) |
| `art/items/stone_pickaxe.png` | 16x16 | a two-pointed stone head bound with rope | the good pickaxe (tools/rock_art.py) |
| `art/rocks.png` | 40x28 cells | three looks and a rubble picture for each rock size, and three stone chips | the minable rocks (tools/rock_art.py) |
| `art/builds/*_pickaxe_*.png` | 16x16 | parts and outline of the two pickaxe blueprints | half-made pickaxes |
| `art/ui/noise_pick.png` | 16x16 | a small pick | the mining sound mark |
| `art/items/fishing_rod.png` | 16x16 | a thin pole with a line and hook | needed to fish |

## Giant trees
Three kinds of one forest: kapok, strangler fig and sea almond. All of their pictures (leaves, trunks, cut depths, stumps, the lean and fall poses, leaf bursts, shadows, chips and the patch of sunlight) are drawn by `tools/big_trees.lua` into `art/trees/trees.png`, with the sources in `art/source/tree_*.aseprite`. To change them, change the script and run `aseprite -b --script tools/big_trees.lua`: it overwrites all of those files.

## Palms
The six coconut palms drawn in art-lab (planned, wind bent, old giant, heavy, storm broken, twin) are used for the middle and big palms. Young palms keep the old small pictures. Made by `tools/palm_src/export.lua` and then `tools/palm_art.py` into `art/palm_cut.png` and `scripts/palm_art.gd`: three cut depths, stump, fall and wind frames.

## Small trees
The bottom middle of the file is the foot of the trunk.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|

## Cooked fish
| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/items/cooked_fish.png` | 16x16 | a browned fish with grill marks | in hand and in a slot |
| `art/items/cooked_big_fish.png` | 16x16 | the same, bigger | in hand and in a slot |

## Food and water places
Berry patches, the planned drinking spots and fished-out water. The middle of the file is the spot. (A fishing spot with fish in it is drawn by the game as rings and bubbles, and coconuts and the two forest springs keep their old look.)

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/items/berries.png` | 16x16 | a handful of dark red berries with a leaf | in hand and in a slot |
| `art/spots/berry_bush.png` | 32x24 | a low bush full of berries | a berry patch with something to pick |
| `art/spots/berry_bush_empty.png` | 32x24 | the same bush with no berries | picked bare |
| `art/spots/water_pool.png` | 32x20 | a small rock pool of clear water | a drinking spot with water |
| `art/spots/water_pool_empty.png` | 32x20 | the same pool as cracked mud | dry, refilling |
| `art/spots/fish_empty.png` | 48x24 | still water, no bubbles | a fished-out spot |

## Coconuts, fire, torches and clay
| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/items/half_coconut.png` | 16x16 | half a coconut, white inside with its water | in hand, in a slot, on the ground |
| `art/items/shell.png` | 16x16 | the empty half shell | the same |
| `art/items/shell_water.png` | 16x16 | the shell full of water | the same |
| `art/materials/husk.png` | 16x16 | a few coarse coconut fibres | left after eating a half |
| `art/materials/tinder.png` | 16x16 | a loose nest of fine dry shreds | in hand, and on a campfire waiting to be lit |
| `art/items/fire_bow.png` | 16x16 | a bent branch with a taut string round a stick | in hand and in a slot |
| `art/materials/steel.png` | 16x16 | a torn piece of bright aircraft metal | from the wreck |
| `art/items/torch.png` | 16x16 | a stick wrapped with dry grass and resin | in hand and in a slot |
| `art/items/torch_lit.png` | 16x16 | the same, burning | also held by survivors, with a glow |
| `art/materials/clay.png` | 16x16 | a red-brown lump of wet clay | at river and lake banks |
| `art/builds/wall_clay.png` | 16x16 | clay smears, see-through between them | over a clayed wall |
| `art/builds/wall_resin.png` | 16x16 | a few resin drips, see-through between them | over a log wall with resin |
| `art/builds/flame.png` | 12x16 | one flame | three of them flicker over anything burning |
| `art/builds/smoke.png` | 12x12 | a soft see-through puff | rising from burning builds |

## Drawing on maps and signs
| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/materials/charcoal.png` | 16x16 | a few black lumps of burnt wood | taken from a burnt-out campfire; in hand, in a slot, on the ground |
| `art/items/pen.png` | 16x16 | a sharpened branch, pale tip | a dry pen: in hand, in a slot |
| `art/items/pen_charcoal.png` | 16x16 | the same with a black tip | a pen dipped in charcoal |
| `art/builds/sign.png` | 24x24 | a two-plank sign on a post | standing on the island (stands on the bottom middle, like other builds) |
| `art/builds/sign_outline.png`, `sign_part_plank_1.png`, `_plank_2.png` | 24x24 | outline; top plank with post, bottom plank | while it is being built |
| `art/ui/map_paper.png` | 256x160 | blank parchment with rough edges | the map you draw on, one file pixel is one drawing pixel |
| `art/ui/sign_board.png` | 128x76 | the bare face of the sign, four planks | the sign up close, one file pixel is one drawing pixel |
| `art/ui/draw_frame.png` | 220x192 | dark planks, tiled | the wooden board round both, and the sign's post |

The two drawing backgrounds must stay light enough for black lines to read, and keep their sizes.

## Alpha set (painted by `tools/draw_art.py`, Aseprite files in `art/source/`)
The painter overwrites the PNGs it lists, so stop running it for a file once it has new art.

| File | Size (px) | What it shows |
|---|---|---|
| `art/items/coconut.png`, `can`, `bottle`, `empty_bottle`, `fish`, `big_fish` | 16x16 | used in hand, in a slot and on the ground |
| `art/icons/heart.png`, `water.png`, `food.png` | 16x16 | the small bar icons |
| `art/spots/spring.png`, `spring_empty.png` | 56x36 | a spring with water, and dry |
| `art/spots/fish.png` | 192x24 | four frames of 48x24: rings and bubbles |

Drawn but not in the game yet: `sign_written`, `items/torch_burnt`, `fire_bow_worn`, `spots/clay_bank`, and `landmarks/whale_skeleton`, `lone_tree`, `old_camp`.

`art/ground/stepping_stone.png` (28x22) is on the river crossings. `art/survivor/down.png` with `down_shirt.png` (17x14, the shirt grey so the player colour applies) is a knocked-out player; `tied` is the same pair tied up.

## Builds
The bottom middle of the file is where it stands.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/builds/campfire_lit.png` | 24x24 | ring of stones, crossed branches, flames | now only the icon; the burning fire is drawn from the fire files below |
| `art/builds/campfire_out.png` | 24x24 | the same ring with ash and charred wood | the ring under every finished campfire |
| `art/builds/leaf_stash.png` | 24x20 | a small box covered with palm leaves | the owner and item count show in the prompt when you stand by it |
| `art/builds/leaf_wall.png` | 16x24 | one section of woven leaf wall between two branch posts | repeated side by side and one behind another, so its left and right edges must join; it stands on a square 16 px wide |

**Wanted: a leafy, hidden leaf stash.** `art/builds/leaf_stash.png` (with its outline and two part pictures) should look like a heap of palm leaves lying over a hollow, not a box, so that it is easy to walk past. Keep the sizes and file names. It still needs to be findable by someone looking for it.

## Campfire (drawn by `tools/fire_art.py`)
The fire files below are in `art/builds/`. Running the script overwrites them.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `fire_low.png` | 3 frames of 12x10 (36x10 strip) | small flames | a fire with little fuel, and every new fire |
| `fire_big.png` | 3 frames of 24x20 (72x20 strip) | tall flames | a fire with 240 s of fuel or more |
| `fire_embers.png` | 20x12 | a bed of orange glowing bits | the fire after its fuel runs out |
| `fire_log.png` | 18x7 | a pale log | a log on a fire |
| `fire_log_black.png` | 18x7 | the same log, black and cracked | a log whose charcoal clock has ended |
| `charcoal_heap_1.png` to `_3.png` | 9x6, 13x8, 17x10 | black heaps of 2, 4 and 6 pieces | the pile that rolls out of a burnt log |
| `charcoal_glow_1.png` to `_3.png` | same sizes as the heaps | the glowing edges of each heap (white, tinted by the game) | on the edges of the pile |

## Unfinished builds
While a build is being filled, the game draws a faint outline and then one picture for each material already put in, stacked in the order below (first is at the back). Each file is the same size as the finished picture and lines up with it.

| Files in `art/builds/` | Size (px) | What each shows |
|---|---|---|
| `campfire_outline.png`, `leaf_stash_outline.png`, `leaf_wall_outline.png` | as the build | a thin pale line where every part will go |
| `campfire_part_stone_1.png`, `campfire_part_stone_2.png` | 24x24 | left half, right half of the stone ring |
| `campfire_part_branch_1.png`, `campfire_part_branch_2.png` | 24x24 | one log, the crossing log |
| `campfire_part_dry_grass_1.png` | 24x24 | a tuft of dry grass in the middle |
| `leaf_stash_part_palm_leaf_1.png`, `leaf_stash_part_palm_leaf_2.png` | 24x20 | left half, right half of the stash |
| `leaf_wall_part_palm_leaf_1.png` | 16x24 | the woven leaves |
| `leaf_wall_part_branch_1.png`, `leaf_wall_part_branch_2.png` | 16x24 | left post, right post |
| `leaf_wall_part_vine_1.png` | 16x24 | the vine that ties it |
| `leaf_wall_part_moss_1.png` | 16x24 | moss stuffed in the gaps |

### Crafting table, log wall, chest
| Files in `art/builds/` | Size (px) | What each shows |
|---|---|---|
| `crafting_table.png` | 24x24 | a rough wooden table |
| `log_wall.png` | 16x24 | one section of upright logs; left and right edges must join |
| `chest.png` | 24x20 | a plank chest |
| `crafting_table_outline.png`, `crafting_table_part_log_1.png`, `_log_2.png`, `_fibre_1.png` | 24x24 | outline; legs, top, lashing |
| `log_wall_outline.png`, `log_wall_part_log_1.png` to `_log_3.png`, `_rope_1.png` | 16x24 | outline; three logs, the rope |
| `chest_outline.png`, `chest_part_plank_1.png` to `_plank_4.png`, `_rope_1.png`, `_resin_1.png` | 24x20 | outline; four boards, the ropes, the resin seal |

### Crafted items
Fibre, rope, planks, both axes and the rod have the same yellow blueprint: `art/builds/<name>_outline.png` and `<name>_part_<material>_<n>.png`, all 16x16. The finished thing is the item picture above.

The wind, firelight flicker and shadows are not part of the files. A file of another size also works (it is drawn at the same 2 units per pixel), but check the wall still joins up.

## The crashed plane
**1 pixel in these files = 4/3 units in the world**, finer than everything above, so a survivor is 26 of them tall. Files are in `art/wreck/A_island_hopper/`: `cockpit`, `body`, `tail`, `wing`, `engine` and `shadow`, plus a `_smoulder` picture of each piece (sooty, shown on the first day; the game adds the smoke). The bottom middle of each file is where it stands (`scripts/plane_layout.gd`).

`B_bush_plane/` and `C_silver_flyer/` are finished and unused, kept for more wrecks in the forest. `tools/plane_art.lua` (Aseprite) draws all three and **overwrites** these files and the layout, so don't run it over art that was replaced by hand. Layered sources: `art/sources/wreck/`.


## Rope traps, bridges and the islet (placeholders)

| File | Size (px) | What it shows | How it is seen |
| --- | --- | --- | --- |
| `art/items/empty_can.png` | 16x16 | an empty tin | left after eating beans |
| `art/items/cutlass.png` | 16x16 | the one-of-a-kind cutlass | on the islet |
| `art/survivor/tied_rope.png` | 18x12 | rope loops | over a tied-up survivor |
| `art/builds/plank_floor.png` | 16x16 | plank tile on land | from above |
| `art/builds/plank_bridge.png` | 16x16 | plank tile over water | from above |
| `art/builds/bridge_support.png` | 16x16 | bridge support | from above |
| `art/builds/alarm_post.png` | 8x12 | peg holding an alarm rope | each end |
| `art/builds/alarm_shell.png` | 8x8 | shell half on the rope | along the rope |
| `art/builds/alarm_can.png` | 8x10 | empty can on the rope | along the rope |
| `art/builds/alarm_moss.png` | 8x8 | moss stuffed in an alarm | along a muffled rope |
| `art/builds/shell_alarm.png`, `can_alarm.png` | 24x16 | the whole alarm | build menu |

Each of the four new builds also has `<name>_outline.png` and `<name>_part_<material>_<n>.png` in `art/builds/`.

## One crafting system

| File | Size | What it shows | Used for |
|---|---|---|---|
| `art/builds/charcoal_pile.png` | 16x16 | a small black heap of charcoal | no longer used; see Campfire below |
| `art/builds/stone_axe_part_rope_1.png` | 16x16 | rope tied round the axe head | the half-made stone axe (replaces `_fibre_1`) |

## The wheel, the table menu and small blueprints

`tools/gen_ui_art.py` paints all of these and **overwrites** them, so don't run it over art that was replaced by hand. 1 painted pixel is 2 on screen.

| File | Size (px) | What it shows | Used for |
|---|---|---|---|
| `art/ui/wheel_disc.png` | 392x392 | carved wooden disc with pegs | behind the wheel (B) |
| `art/ui/wheel_hub.png` | 128x128 | round paper label | the group's name |
| `art/ui/plaque.png`, `plaque_hot.png`, `plaque_dark.png` | 80x80 | round wooden plaque: plain, under the mouse, undiscovered | each thing on the wheel; what the table made |
| `art/ui/tab.png`, `tab_on.png` | 112x36 | wooden and paper tab | the four groups |
| `art/ui/paper.png` | 48x48, edges 8 | paper label, stretched to any size | parts and cost, recipe cards, title |
| `art/ui/wood_frame.png` | 96x96, edges 20 | wooden frame with nails | the table menu |
| `art/ui/tabletop.png` | 64x64, edges 12 | planks | where the blueprint lies |
| `art/ui/table_spot.png`, `table_spot_full.png` | 64x64 | carved hollow, empty and filled | one per part |
| `art/builds/<thing>_outline.png`, `<thing>_part_<material>_1.png` | 16x16 | blueprint pictures | fire bow, coconut halves, the three tinders, both pens |

The `art/builds/rope_*` and `plank_*` part pictures are no longer drawn on the ground (table work shows its parts in the menu).


## Animals and their drops

`tools/animal_art.lua` (Aseprite) draws everything in this section and **overwrites** it, so don't run it over art that was changed by hand: `aseprite -b --script tools/animal_art.lua` from the repo root. Plan: the "Monkey Island animals plan" doc.

**Scale:** 1 pixel in these sheets = 4/3 units in the world, the same as the plane (`Art.PLANE_UNIT`), so a survivor is 26 of them tall. At normal zoom that is 2 screen pixels each.

**Sheets:** one PNG per animal in `art/animals/`, one row per animation, frames left to right. The `.json` beside it gives the frame size, the foot point (where the animal stands: bottom middle), each animation's row, whether it loops and each frame's time in milliseconds. Layered sources with the same tags: `art/source/animals_<name>.aseprite` (layers `animal` and `effects`; the sheet holds both).

Every animal faces **right**; mirror it to face left. No ground shadow is drawn in: the game draws it, as for survivors.

| Sheet | Frame (px) | Animations (frames) |
|---|---|---|
| `chicken` | 20x16 | idle 2, walk 4, peck 5, flap 4 (running away), sleep 2 (in its tree), dead 1, preen 5, shake 6, happy_hop 5, wiggle 4 (eyes shut, head going left and right; being petted) |
| `lizard_<colour>`, `lizard_<colour>_notail` | see json | four colours (grey, sand, blue, slate), with and without the tail; approved drafts from art-lab/animals/lizard-turtle |
| `crab` | 18x14 | idle 2, walk 4 (sideways, works both ways), eat 2, pinch 3, hide 3 (ends as eyes only; play backwards to come out), held 2, wave 6, dance 4, bubbles 4 |
| `boar` | 34x24 | idle 2, walk 4, graze 4, mud_roll 4, warn 5 (exactly 1 second), charge 4, stunned 3, dead 1 |
| `boar_fat` | 38x24 | the same animations, for a boar left alone long enough to fatten |
| `parrot_red`, `parrot_blue` | 22x20 | perch 2, look 4, talk 4 (while repeating gossip), screech 3 (take off), fly 4, tilt 6, dance 4, preen 5, fluff 7 |
| `monkey` | 26x21 | sit 3, walk 4, run 4, grab 4, carry 4, eat 2, hit 2, tongue 8 (turns to you and sticks its tongue out), scratch 5, clap 4 |

The cute ones (after `dead`, `held`, `fly` and `hit`) are for quiet moments: play one now and then instead of the idle. Hearts, notes and bubbles are on the `effects` layer and are part of the sheet.

While the monkey plays `carry`, draw the stolen item (16x16 picture, at world scale) with its middle on frame pixel (21, 12), mirrored with the monkey.

| File | Size (px) | What it shows |
|---|---|---|
| `art/materials/feather_white.png`, `feather_red`, `feather_blue` | 16x16 | chicken and parrot feathers |
| `art/materials/hide.png`, `leather`, `fat`, `bone`, `tusk` | 16x16 | from the boar (leather is cured hide) |
| `art/materials/red_claw.png` | 16x16 | left after eating a cooked crab |
| `art/items/meat.png`, `cooked_meat`, `dried_meat` | 16x16 | boar and chicken meat |
| `art/items/crab.png`, `cooked_crab` | 16x16 | a live crab in hand or slot; cooked, it turns red |
| `art/spots/mud_wallow.png` | 44x26 | the mud patch at a boar's home; the middle of the file is the spot |
| `art/spots/charge_path.png` | 8x8 | tile of the reddish pixels showing where the boar will charge; repeat it over the path |

Like the other item pictures, the drops are drawn at 2 units per pixel.

## Chicken pen, eggs and the petted chicken (tools/chicken_art.py)

`tools/chicken_art.py` draws these and **overwrites** them, and it also rewrites the `wiggle` row in `art/animals/chicken.png` and `.json`. Run it from the project folder: `python tools/chicken_art.py`. The pen and bowls are 1 pixel = 2 units.

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| `art/builds/chicken_pen.png` | 50x42 | the pen: fence, straw floor, roof, nest under the roof | the finished pen |
| `art/builds/chicken_pen_front.png` | 50x42 | the two front branches and the lower rope | drawn in front of what is inside |
| `art/builds/chicken_pen_outline.png` | 50x42 | a thin pale line where every part goes | while it is being built |
| `art/builds/chicken_pen_part_branch_1.png` to `_branch_6.png`, `_rope_1.png`, `_palm_leaf_1.png`, `_palm_leaf_2.png` | 50x42 | one part each | while it is being built |
| `art/builds/pen_bowl_food_0.png` to `_2.png` | 10x7 | the food bowl: empty, half, full of berries | in the pen |
| `art/builds/pen_bowl_water_0.png` to `_2.png` | 10x7 | the water bowl: empty, half, full | in the pen |
| `art/builds/pen_nest_1.png` to `_3.png` | 12x7 | the nest with 1, 2 or 3 eggs | in the pen |
| `art/builds/pen_need_food.png`, `pen_need_water.png`, `pen_need_sun.png` | 14x14 | a berry, a drop of water, a sun | floats over a pen that lacked it |
| `art/items/egg.png` | 16x16 | a cream egg with specks | in hand and in a slot |
| `art/items/cooked_egg.png` | 16x16 | a yolk in a half shell | in hand and in a slot |
| `art/ui/noise_beak.png` | 16x16 | two white beak shapes | the beak sound mark |
| `art/animals/chicken.png`, `chicken.json` (`wiggle` row, 4 frames) | 20x16 | the chicken with its eyes shut, head going left and right | while a survivor pets it |

## Item slots (tools/gen_ui_art.py)

| File | Size | What it is | Where |
|---|---|---|---|
| `art/ui/slot.png` | 68x68 | a hollow carved in wood | each item slot |
| `art/ui/slot_on.png` | 68x68 | the same with a gold rim | the selected slot |
| `art/ui/slot_tray.png` | 64x64, nine-piece | the board the slots sit in | behind the slots |

## Animal tools, pens, the snare and the alarm ropes

`tools/finish_art.lua` (Aseprite) draws these and **overwrites** them, so don't run it over art that was changed by hand: `aseprite -b --script tools/finish_art.lua` from the repo root. 1 pixel = 2 units. Sources in `art/source/`.

- `art/items/`: snips, hook_rod, pen_quill, pen_red, empty_can
- `art/builds/`: snare, snare_sprung, alarm_post, alarm_shell, alarm_can, alarm_moss, and the outline and part pictures for snare, quill_pen, snips, hook_rod, pen_red

## Better tools, materials and builds (second round)

`tools/tool_art.lua` (Aseprite) redraws the fishing rod, hook rod, both axes, the three torches, cooked meat, log, leather, fat, vine, charcoal pile, leaf stash, crafting table, chest, sign, clay and resin on walls, and the fished-out spot, with their blueprint pictures. It **overwrites** them, and `tools/draw_art.py` and `tools/finish_art.lua` list some of the same files, so don't run those over the newer art. The pictures from before are in `art/previous/` under the same folders: copy one back to return to it.

## Scenery pieces (sector 1)

One PNG per piece in `art/plants`, `art/wood`, `art/rocks`, `art/debris`, `art/shore`, `art/ground` and `art/movers`; `tools/gen_scenery_art.py` wrote them (running it overwrites them). One art pixel is 2 world units. They are packed into one atlas when the game loads, so a replacement only needs the same file name. There are no `.aseprite` sources yet.

## Sound symbols

`art/ui/noise_<shape>.png`, 16x16, drawn twice as big: help, fall, plank, can, shell, axe, fight, talk, step. `tools/noise_symbols.lua` (Aseprite) draws them and **overwrites** them, so don't run it over art that was changed by hand. They must be told apart by shape, not only colour.

## Every object (third round)
`tools/every_art.lua` draws the things that code used to draw as plain shapes (`art/things/`: luggage shut and open, the crate from the plane, the coconut in a palm, the grave, the bridge post and its moss, and the planned places of the big island), redraws nine materials and foods, the mud wallow, the boar's tracks, and the rocks and grass tufts inside `art/decor.png`. The pictures from before are in `art/previous/`; copy one back over the new file to undo it. Before and after: `docs/art/every-object-old-vs-new.png`.

## Crouched survivor (drawn in code)
Not a file. The crouched survivor has four sneaking leg frames and a low pose, `SNEAK_LEGS` in `scripts/pose.gd`, drawn in code in a muted pixel style. Open for better art.

## Head band (stand-ins)

`tools/gen_band_art.py` wrote these and overwrites them: `art/items/head_band.png` and `art/builds/band_{white,red,blue}*.png`. The band on a survivor's head is drawn in code (`world.gd`, `_draw_combat`).
## Weapons (stand-ins)
`art/items/flint_knife.png` and `art/items/flint_spear.png`, 16x16: a chipped flint blade with fibre wound round the end, and a crooked branch with a lashed flint point. Meant to look rough and makeshift. `python tools/weapon_art.py` draws them and their blueprint pieces (`art/builds/flint_knife_*`, `flint_spear_*`) and overwrites them. In hand, on the ground, in flight and in a slot it is the same picture.

## Sprint dust (stand-in)
`tools/gen_dust_art.py` wrote `art/fx/dust.png` and overwrites it: three 6x6 puffs, used behind a sprinter on sand and grass, after a sprint dash and for the panting puff. The sprint and dash poses are cells in `scripts/pose.gd` (`RUN_LEGS`).
## Digging stick (stand-ins)

`art/items/digging_stick.png` (16x16) with its blueprint pieces (`art/builds/digging_stick_*`), an open hole `art/things/hole.png` and fresh earth `art/things/fresh_earth.png`. `python tools/dig_art.py` draws them and overwrites them.

## Graves

`art/builds/grave_marker*.png` (the board, its outline and blueprint pieces) and `art/things/grave_mound.png`, `grave_heap.png`, `grave_moss.png` and `grave_puffs.png`. `python tools/grave_art.py` draws them and overwrites them.
## Washing ashore (stand-ins)

| File | Size (px) | What it shows | How it is seen |
|---|---|---|---|
| art/things/gull_up.png | 16x8 | A white gull, wings up | Circling above a washed-ashore piece and at the screen edge |
| art/things/gull_down.png | 16x8 | The same gull, wings down | The second wing position |
| art/things/gull_shadow.png | 14x4 | Its shadow | Slides over the ground near the piece |
| art/materials/cloth.png | 16x16 | A folded length of cloth | In a slot and on the ground |

## Title menu (`art/title/`)
| file | size | what | where |
|---|---|---|---|
| `beach_4_frames.png` | 640x360, four frames under each other | the beach by day, moving surf; painted by `tools/title_art/beach.py` | title menu |
| `night.png` | 640x360 | the campfire clearing | title menu at night |
| `sunset_b_4_frames.png`, `sunset_c_4_frames.png` (not drawn yet) | 640x360, four frames under each other | the view out to sea (usual) and the campfire after sunset (rare), drawn in Aseprite | title menu at sunset |
| `palms_b.png`, `palms_c.png` (not drawn yet, optional) | as `art/palm_cut.png` | the palms in evening light | over the sunset pictures |
| `logo.png`, `logo_night.png` | 241x74 | the game name | title menu |
| `layout.json` | - | positions in art pixels (1 art pixel = 2 screen units) | reference |
