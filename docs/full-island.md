# The full-size walkable island (test build)

> History of 22 December. Since then walking speed went from 130 to 173 units a second, so the route takes about 9 minutes; **M** opens your own map and the admin's zoom-out is on the mouse wheel; trees come in four sizes; food is plentiful and there is no food supply setting. See [game-doc.md](game-doc.md) and [islands.md](islands.md).

Built from Biscu's Reef Gulf level design, `maps/map-reef-gulf.png` (16 x 13 grid, rows -1 to 11), which is the authoritative layout. `maps/map-schematic.svg` and the files in the map pack's "Earlier layout" folder are older drafts and are not used for the shape. Site coordinates are in `maps/island-sites.csv` (the 18 December updated list, which matches the picture). Ground colours are muted to match the game's art; ridges, volcano, rocks and bridges are still placeholders.

## The one number
- `T.MAP_SCALE` (scripts/tune.gd) = **3.984802** world units per plan unit. Everything in the map is stored in plan units (1 grid square = 1,500) and scaled at load, so resizing the island = changing this one number.
- Chosen so that the trail S1 (west beach) to S4 (east beach) over the Falls Bridge is **93,600 units = 12 minutes at 130 u/s**. The route on the plan is 23,489 plan units (the picture itself says 23,601) long.
- Final island size (mainland, including North Reach): about **89,220 x 72,500 units**; with the islets about 90,220 x 72,500. Land about 3,656 M units squared, walkable about 2,996 M.

## Walking speed 150 -> 130 u/s: what it touches
- Changes only trip time and chase time (everyone is slower in real time).
- Does NOT change: strike reach, wind-ups, step distance (80 over 0.25 s), knockback, block push, needs (run on world time), reveal circle, body sizes. A step is now relatively quicker compared with walking (320 vs 130 u/s).
- Camera smoothing unchanged.

## What blocks and what crosses
Mountains, volcano, lake, sea and rivers block. Fords (320 wide) and bridges (140 wide, fallen trees and stepping stones, no piers) are crossable. Islets the mainland does not touch are visible only. The generator checks every passage is at least 3H (about 104 units) wide.

## Trees and undergrowth
- `scripts/island_decor.gd` works it out from the area rules (see [islands.md](islands.md)) and one fixed seed (`SEED`), one 1,024-unit square at a time, ahead of the screen on background threads. Nothing is stored, so a new `MAP_SCALE` or map needs no extra step.
- Forests: patches of four ages (clearing, young, old, grown), 90% of a forest's trees of its own family; none within 800 units of a start point. The leaf roof over a forest is not built yet. Beaches: palms in groups. Open land: thick, open and clear patches. Beside the S1 to S4 route: something to look at about every 8 seconds.
- Only trunks block (giant trees 22 units, palms 12). Trees keep 96 units apart, and none stand near a trail, ford, bridge, spawn or marked spot. The self-test checks this.
- Art: `tools/gen_decor_art.py` packs `art/decor.png` from the old island's canopy and trunks and the PR 11 palms. Rocks and grass tufts are placeholders.
- `--fps-test=S` (test build) prints the frame rate over S seconds.

## Spawns, features
- 8 beach spawns (S1..S8) from the plan; new survivors and respawns pick a random one.
- Coconuts grow on the wild palms (no coconut groves), the cockpit (wreck, Crash Beach), the Great Forest spring and the Central Lake fishing spot (south shore, no pier) replace the old island's palms, wreck, spring and jetty.
- Every planned berry patch, fishing spot and drinking spot works (see the settings under "Food supply" in `scripts/tune.gd`). A planned spot out on the water is used from the nearest shore: the Reef Gulf, West river mouth and Hook Bay fishing spots and the North spring are 13 to 34 s of walking from their planned points.
- Crab rocks, volcano, plane parts and the pirate camp are placeholder markers only.

## Test build (T.TEST_BUILD, tune.gd)
- Admins and whoever hosts, in admin mode, can zoom out over the land itself with the mouse wheel or **- =**, down to `ADMIN_ZOOM_FAR` (the camera stays on you). **M** opens the plain map of the whole island and goes back to the view you had. **Left click** on that map teleports you there (checked by the server; water or rock lands on the nearest ground), and the S1 to S4 timer starts over. `--map-view` starts a test run on the map, `--land-zoom=Z` with the land at zoom Z.
- Top-centre box: area name, the S1 to S4 stopwatch, nearest spawn.
- **J** jumps to the next spawn, **Shift+J** to the previous one. The timer arms when you stand at S1, starts when you walk away, and stops at S4.
- `--walk-test` (command line, after `--`): the survivor walks the S1 to S4 route by itself and prints `[mi] WALK-TEST: <real s>, <sim s>, ...`.
- `--jump-spawn=N` / `--jump-at=X,Y` (plan units) start a test run at that place (screenshots).

## How it is made
- `tools/trace_map.py` reads coast, ridges and beaches from the picture by colour; lake, rivers, forests, volcano, reef and trails are hand traced in `gen_island_map.py` (image pixels). `tools/gen_island_map.py` combines them with the site list and writes `scripts/map_data.gd` and `maps/walkable-map.png` (overview). Run `python tools/gen_island_map.py` (writes) or `--check` (only checks). Do not hand-edit map_data.gd.
- `scripts/island_map.gd` scales the data, does collision (`walkable`, `move`), area names, and draws only what is near the screen (terrain baked per 12,288-unit chunk when first seen).
- The save version is 2: saves from before the full-size island do not load. The protocol number is in `scripts/tune.gd`.
