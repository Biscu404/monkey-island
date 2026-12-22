# The full-size walkable island (test build)

Built from `maps/map-schematic.svg`, `maps/island-sites.csv` and Biscu's confirmed changes (north region, ~6 northern islets, bigger rounder Central Lake moved north, wide beaches at the SW hook and south of Reef Gulf, 3 southern water spots). Placeholder art only.

## The one number
- `T.MAP_SCALE` (scripts/tune.gd) = **4.10767** world units per plan unit. Everything in the map is stored in plan units (1 grid square = 1,500) and scaled at load, so resizing the island = changing this one number.
- Chosen so that the trail S1 (west beach) to S4 (east beach) over the Falls Bridge is **93,600 units = 12 minutes at 130 u/s**. The route on the plan is 22,786.6 plan units long.
- Final island size (mainland + north region): about **87,250 x 75,650 units**; with the six northern islets about 92,500 x 76,830. Land about 4,191 M units squared, walkable about 3,238 M.

## Walking speed 150 -> 130 u/s: what it touches
- Changes only trip time and chase time (everyone is slower in real time).
- Does NOT change: strike reach, wind-ups, step distance (80 over 0.25 s), knockback, block push, needs (run on world time), reveal circle, body sizes. A step is now relatively quicker compared with walking (320 vs 130 u/s).
- Camera smoothing unchanged.

## What blocks and what crosses
Mountains, volcano, lake, sea and rivers block. Fords (320 wide) and bridges (140 wide, fallen trees and stepping stones, no piers) are crossable. Islets the mainland does not touch are visible only. The generator checks every passage is at least 3H (about 104 units) wide.

## Spawns, features
- 8 beach spawns (S1..S8) from the plan; new survivors and respawns pick a random one.
- 5 coconut groves, the cockpit (wreck, Crash Beach), the Great Forest spring and the Central Lake fishing spot (south shore, no pier) replace the old island's palms, wreck, spring and jetty.
- Planned resource spots, trails, forests, meadow, volcano, plane parts and the pirate camp are placeholder markers only.

## Test build (T.TEST_BUILD, tune.gd)
- Top-centre box: area name, the S1 to S4 stopwatch, nearest spawn.
- **J** jumps to the next spawn, **Shift+J** to the previous one. The timer arms when you stand at S1, starts when you walk away, and stops at S4.
- `--walk-test` (command line, after `--`): the survivor walks the S1 to S4 route by itself and prints `[mi] WALK-TEST: <real s>, <sim s>, ...`.
- `--jump-spawn=N` / `--jump-at=X,Y` (plan units) start a test run at that place (screenshots).

## How it is made
- `tools/gen_island_map.py` reads the plan files and writes `scripts/map_data.gd` and `maps/walkable-map.png` (overview). Run `python tools/gen_island_map.py` (writes) or `--check` (only checks). Do not hand-edit map_data.gd.
- `scripts/island_map.gd` scales the data, does collision (`walkable`, `move`), area names, and draws only what is near the screen (terrain baked per 12,288-unit chunk when first seen).
- Protocol is now 6 and the save version 2: old servers and old saves do not match. Use the "Host a test island on this PC" button; the server is not redeployed in this step.
