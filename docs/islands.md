# Islands and objects

Both islands are built from the same pieces.

| File | What is in it |
|---|---|
| `scripts/objects.gd` | every kind of object, defined once: how it looks, what it blocks, what E does there |
| `scripts/islands/zones.gd` | the eleven areas of the big island: ground colour, trees per size, palms, tall grass, low plants, groups, material multipliers, parts. Server and client read the same table |
| `scripts/islands/forest_data.gd` | the forests (patches of four ages) and palm groves |
| `scripts/islands/rules.gd` | what grows where ("forest: one giant tree per 64 units, never closer than 96"); the area table itself is now in `zones.gd` |
| `scripts/islands/big_island.gd` | the big island: the shape from `map_data.gd` plus the list of placed objects |
| `scripts/islands/small_island.gd` | the small test island (about 30 s across), one of every kind near the spawn |
| `scripts/islands/sector1_island.gd` | sector 1: the big island closed along the red line; border, start, bags and places are numbers in `tune.gd` |

## Where survivors start
Sector 1 has seven starts (`SECTOR_SPAWNS` in `tune.gd`), Crash Beach first. Each has a loose branch and stone, and nothing can be built within 700 units of one. A small rain pool at South Beach gives that start water. Grove spring, Ford 1 and the Crash Beach rain pool are moved a little in sector 1 (`SECTOR_WATER`), nearer to Hook Bay, West Bay and South Meadows.

- **First start:** the start where the fewest awake survivors started, a tie by chance. The host can pick "All together" in the menu, which puts every first survivor on Crash Beach.
- **After a death:** a random start at least 12,000 units (`RESPAWN_FROM_BODY`) in a straight line from the body, else the farthest one. This also holds on the other islands.
- J / Shift+J jumps between the starts in admin mode.

## Adding a new kind of object
1. Define it in `objects.gd`.
2. Scenery: add it to an area rule in `rules.gd` (a new `salt` for a new solid rule; a new entry in a `mix` for a small thing). No map editing.
3. Place one on the small island (`small_island.gd`). The self-test fails until every kind is there.

## Food and water spots
A kind with `res` in `objects.gd` holds stock. Give the placed object a `cap` (planned palms, bushes, fish or sips) and, if several spots share one stock, a `group`. The numbers are in `tune.gd` (`FOOD_PLENTY`, `FOOD_REFILL_HOURS`, `WATER_REFILL_HOURS`); every place refills by itself in `_grow` (`world.gd`). Food is plentiful: there is no shared supply.

## Materials and builds
- **Material spots** are grown like scenery, from `MAT_RULES` in `scripts/tune.gd`, so both islands get them with no map editing. Nothing is stored except which spots were picked and when.
- **A new material:** add it to `ITEMS`, `MATERIALS` and `MAT_RULES` (tune.gd), a `<name>_spot` kind (objects.gd) and its picture (`ITEM_ART` in art.gd).
- **A new build:** add it to `BUILDS` (tune.gd), `objects.gd`, `BUILD_ART` (art.gd) and `BUILD_ORDER` (world.gd). Only something that does more than stand or block needs more code.

A new kind that does something new on E, or that looks like nothing existing, also needs that code in `world.gd`.

Adding an entry inside a `mix` takes its share from the empty rolls (or from the entries after it), so put it last to leave everything else where it is.

## Trees that can be cut
Fallen, small, medium and big trees (`scripts/felling.gd`, sizes in `T.TREE_SIZES`). Which kind grows somewhere comes from its position, so nothing is stored; only felled trees are saved and sent.

## Hosting

The menu's **Host** button asks which island; the small one is the default. Saves are separate: `island.save` (big, also used by practice) and `test_island.save` (small). Command line: `-- --host --island small`. Practice uses the big island.

Nothing about the trees is stored or sent: every PC grows the same island from the same data and seed. A joining game learns which island from the host's first snapshot.

## Scenery, tall grass and flat rocks
Ground patches, the carpet of small plants and the groups (`scripts/scenery.gd`, recipes in `scripts/islands/groups.gd`) and the tall grass (`scripts/tall_grass.gd`) are grown from the seed: nothing is stored or sent. An island's data may add `scenery_areas` ([x, y, radius, mix]), `flat_rocks`, `grass_patches` (by hand, [pos, rx, ry]), `wreck_parts`, `scrap_trail`, `scenery_scenes` and `hide_marks`. Only burnt patches are saved (`S.burnt`) and sent, on joining and on change.

## How the big island's ground is coloured (soft borders)

`scripts/ground.gdshader` paints every ground pixel of sector 1 from five small pictures in `art/map/`: which ground and how much light (`ground_ids.png`), how far the nearest border is (`ground_around.png`), the noise that bends borders, and the shapes and marks of tufts and chips. `zones.ground(p)` does the same sum in code for the foot of a tree, and `zones.shown_sand(p)` says whether a place looks like sand (planting uses it). Change one and change the other: `godot --screen 0 -s tests/ground_look.gd` compares them.

**After changing where an area lies**, rebuild the pictures, or `tools/check.py` fails:

    godot --headless -s tools/dump_ground_ids.gd -- raw.png
    python tools/gen_ground_ids.py raw.png art/map/ground_ids.png art/map/ground_around.png

The tuft and chip pictures come from `tools/gen_ground_marks.py`. The sea and wet sand are drawn over the ground.
