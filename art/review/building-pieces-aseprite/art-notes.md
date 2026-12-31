# Drawn pieces, group 1 (31 December 2026)

**Biscu approved the look ("Looks good", 1 Jan 00:51 Bucharest).** In the game since PR 135 (scripts/build_art.gd, pictures in art/builds/new).

Branch `claude/project-thread-1x0rb0`, commit b9b33ee, folder `art/review/building-pieces-aseprite/`, no pull request (the forest plants are on that branch too, in their own folder).

- **Names:** `<piece>.png`, `<piece>_outline.png`, `<piece>_part_<material>_<n>.png`, layered `<piece>.aseprite`. Pieces: frame, leaf_wall, log_wall, stone_wall, gate, leaf_roof.
- **Draw parts back to front:** stone_wall = clay_1, stone_1, stone_2, stone_3. leaf_wall = palm_leaf_1, branch_1, branch_2, vine_1, moss_1. leaf_roof = branch_1, branch_2, palm_leaf_1, palm_leaf_2. The rest in number order: branches, then logs or planks, then rope.
- **Wall shapes** (16 x 24; a square is 16 art pixels; picture bottom = square bottom). No suffix = front. `_side` = neighbour below (also when one is above). `_end` = above only. `_corner_back_left` = right and below. `_corner_back_right` = left and below. `_corner_front_left` = above and right. `_corner_front_right` = above and left. `_tee_down` = left, right, below. `_tee_up` = left, right, above. Nothing needs mirroring. Four neighbours: `_tee_down`. Above, below and right: `_tee_right`. Above, below and left: `_tee_left` (both new, see below).
- **Sorting:** walls by their foot; the lower wall covers the bottom 8 pixels of the one above.
- **Gate:** gate (closed and tied), gate_untied, gate_open, gate_side_open. Untied from the side: gate_side_untied (new).
- **Log wall:** the recipe has 2 logs, the picture shows 3. Show log_3 together with log_2.
- **Roof panels** (32 x 32): leaf_roof (middle), _edge_left, _edge_right, _edge_back, _corner_back_left, _corner_back_right, _narrow (one panel wide), _single (alone). Under the front row the 32 x 12 strip leaf_roof_front, _left, _right or _both. The test picture has the roof 17 art pixels above the squares it covers.

# Drawn pieces, groups 2 and 3 (1 January 2027)

Same branch and folder. Not shown in the game yet; Biscu has not approved these yet. Same naming (`_outline`, `_part_<name>`, `.aseprite`); a picture with one part has no `_part_` file. "Over" means: same size and same position as the picture below it, no offset.

**Gaps from group 1**
- `gate_side_untied`, and `_tee_right`, `_tee_left` for frame, leaf_wall, log_wall, stone_wall and gate.

**Over a wall, 16 x 24.** "All shapes" = the same suffixes as the walls, including the two new tees. Order from back to front: wall, clay, damage, stone foot or spikes, shelf or lamp or bell.
- Dried clay: `daub_leaf_wall`, `daub_log_wall`, `daub_gate` in all shapes, the gate also `_open`, `_untied`, `_side_open`, `_side_untied`. Parts: clay_1, then dry_grass_1.
- Damage: `<wall and shape>_damage_1` (a little) and `_damage_2` (a lot), for leaf_wall, log_wall, stone_wall and gate, for example `log_wall_side_damage_2`. No picture for frames.
- `stone_foot` in all shapes, for the log wall. Parts: stone_1, stone_2. On sides it sticks out past the wall.
- `spikes` in all shapes. Parts: resin_1, then flint_1 on top.
- Shelf: `shelf` (front), `shelf_side` (right face), `shelf_side_left` (left face). Parts: plank_1, tie_1. Items stand on the board of the front one: their bottom at row 12 from the top.
- Lamp: `lamp` (empty), `lamp_full`, `lamp_burning_1` to `_3` (flicker). One picture for every shape. Parts: empty_bottle_1, tie_1, resin_1; when burning: flame, tie_1.
- Bells: `bell_shell`, `bell_empty_can`, and `_side`. `bell_moss` and `bell_moss_side` lie over them. Parts: tie_1, then shell_1 and shell_2 or empty_can_1 and empty_can_2.

**Over the roof**
- `daub_leaf_roof` with every panel ending (32 x 32), `daub_leaf_roof_front` with every strip ending (32 x 12). Damage `leaf_roof<ending>_damage_1` and `_2`, panels only.

**Campfire and table**
- `hearth` 36 x 32, under the 24 x 24 campfire, which goes at x 6, y 5 inside it. Parts: clay_1, stone_1, stone_2, stone_3.
- `spit` 36 x 32, same position as the hearth, over the fire. Parts: branch_1, tie_1. Its bar is at rows 4 to 9.
- `whetstone` (clay_1, stone_1) and `saw_edge` (flint_1, rope_1), 24 x 24, over the crafting table. The whetstone covers the stone already in the table's picture, the saw edge covers the rope.

**Home**
- `stockpile` 40 x 20, its middle is the pile's spot. Parts: branch_1 (back rail), branch_2 (front rail).
- `seat` 22 x 13. `mat` 30 x 18: palm_leaf_1 to _3, fibre_1. `bed_dry_grass`, `bed_moss`, `bed_husk` 36 x 22: filling _1 and _2, log_1, branch_1.
- `cosy_house` 28 x 24: parts house, window_1 to window_4; show one lit window for each level.
- `mended_<tool>`, over the tool's own item picture, same size, for flint_axe, stone_axe, flint_pickaxe, stone_pickaxe, digging_stick, flint_spear, flint_knife, fishing_rod, hook_rod, fire_bow, and flint_spear_held for the spear in the hand.
