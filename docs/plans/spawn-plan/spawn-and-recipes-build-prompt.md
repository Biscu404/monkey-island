HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

# Build prompt: seven start points and hidden recipes

Model: Sonnet 5.6, medium effort. Status: final. Biscu approved it on 24 December at 15:11, after having starts 3, 6 and 7 moved. Changed at 20:14 at Biscu's request: three water spots moved closer (Part 1, step 2b), on top of draft PR 63.

---

Build two small features in Monkey Island (repo Biscu404/monkey-island, Godot 4.8). Read `docs/working-rules.md` first. Work on a new branch from draft PR 60's branch (`claude/project-thread-ml5gy4`), in your own separate copy of the repo, never in a folder another thread is using. Other builds are changing `world.gd` and `tune.gd` at the same time: keep your changes in those files small and local, don't reformat or move code, and before you finish, check whether PR 60's branch has moved and bring in what is new. Open a draft PR; do not merge.

**Goals.** (1) Survivors in sector 1 start in different places, so starts differ and one beach isn't stripped by everyone. (2) A new survivor's wheel is empty, and picking things up fills it, so finding things is the reward.

## Part 1: seven start points (sector 1 only)

Map: project file `spawn-plan/sector1-start-points-v5.png`. Positions in plan units (times `MAP_SCALE`); times are measured walks:

| Start | Position | Nearest water | Nearest food |
|---|---|---|---|
| 1 Crash Beach (as now) | 12270.4, 14828.1 | rain pool 46 s | wreck 40 s, coconuts 97 s |
| 2 South Beach | 8400, 14850 | new rain pool, under 15 s | coconuts 27 s, crabs 36 s |
| 3 Hook Bay | 4350, 14100 | Grove spring 72 s | coconuts 32 s, crabs 57 s, fish 74 s |
| 4 West Bay | 4430, 10860 | drinking spot "Ford 1" 61 s | fish 51 s, coconuts 121 s |
| 5 Lakeside | 10300, 10000 | lake shore 4 s | fish 57 s, berries 66 s |
| 6 Berry Meadow | 7600, 9600 | lake 51 s, Ford 1 70 s | berries 67 s, fish 75 s |
| 7 South Meadows | 9850, 12750 | Crash Beach rain pool 54 s, lake 89 s | chickens 29 s, berries 58 s, coconuts 64 s |

The two closest starts (2 and 7) are 82 s apart, the average pair about 2.5 minutes, the farthest (1 and 4) almost 5.

1. Replace `SECTOR_SPAWN` in `tune.gd` with a list of these seven. Crash Beach must stay `spawns[0]`: the tests and the bots use it.
2. Add one drinking spot, "South Beach rain pool", at 8250, 14650, 4 sips, the same kind and look as the Crash Beach rain pool. Add it in `sector1_island.gd`, not in the generated `map_data.gd`.
2b. Move three existing drinking spots, in sector 1 only. Sips, look, names and stock keys stay as they are, so saves and the no-build list keep working and the island gets no extra water:

| Spot | From | To (plan units) | Sips |
|---|---|---|---|
| Grove spring | 6990, 12390 | 6250, 13000 | 4 |
| Ford 1 | 5805, 8895 | 5400, 9250 (in the water; the game puts the player on the bank at about 5449, 9307) | 6 |
| Crash Beach rain pool | 11730, 14085 | 11150, 13850 | 6 |

3. Every start gets a loose branch and a loose stone in sight (today only Crash Beach has them). This matters most inland, where the nearest stone is about 65 s away. Guaranteed flint stays a beach thing: `_beach_near` finds no sand within reach of the inland starts, and that is fine.
4. No-build rule: today only `spawns[0]` is covered. Cover all seven starts with `NO_BUILD_BEACH` (it isn't only beaches now, so rename it), and keep `NO_BUILD_SPOT` round these, so each start has water and food nobody can wall off: both rain pools, Grove spring, Ford 1, both coconut groves, West river mouth fishing, Central Lake fishing and the Big Berry Meadow berries. The same name can belong to several things, so match the right kinds only. The lake shore by start 5 is inside its circle. Existing builds inside these circles stay standing and usable; only new ones are refused.
5. **First start** of a player's first survivor: the start where the fewest awake survivors started; a tie is random. Remember it on the survivor (`start`). Survivors from old saves without it are ignored in the count.
6. **After death:** wait as now (`RESPAWN_COOLDOWN`, unchanged), then a random start that is at least 12,000 units (new dial `RESPAWN_FROM_BODY`) in a straight line from where you died. Measured over all of sector 1, that always leaves at least 2 starts, each at least 1.5 minutes' walk from the body. If an island has none that far, use the farthest one. Keep the place of death in the save until the new survivor starts. Use the same function for the big island and for bots.
7. **Host choice** in the menu, next to the points settings and stored with the island the same way: "First start: spread out" (default) or "all together", which puts every first survivor on Crash Beach. It never changes where you return after death.
8. Survivors no longer all start at the wreck or on a beach, so the join message becomes "X survived the crash." for a first survivor and "X turned up on the island." after a death. Never say where.
9. J / Shift+J now also jumps between the seven starts for an admin. Check it works in sector 1.

## Part 2: no recipes until you pick something up (all islands)

Most of this exists in `craft.gd` (`discovered`, `notice`). Keep the rule: a recipe appears once you have held one of its parts, and it then shows its full list of parts. That list is what tells a new player what to look for next.

1. Empty `STARTERS`. A new survivor sees nothing on the wheel or at the crafting table.
2. Undiscovered things stay as "?".
3. While the survivor has discovered nothing, the wheel's paper label says: "You know nothing yet. Pick something up: a branch, a stone, a leaf." After that, the texts stay as they are.
4. Recipes are lost on death: leave `KEEP_NOTEBOOK` false.
5. Existing saves: a living survivor keeps everything they have held or made. No conversion needed; they lose a former starter only if they never held any of its parts.
6. Admin "free" mode still shows everything.

## Leave alone
The first 10 minutes as a whole (parked by Biscu), the food supply, points, the respawn wait, the big and small islands' spawns, other water spots, the wheel's look.

## Things to watch
- The island grows from data on every PC, so the map change needs a higher `PROTOCOL`.
- If Biscu's server is running this version by then, a higher `PROTOCOL` locks out everyone until the server and the exe are updated together. Say so when you ask him about the exe.
- New spawns clear trees within 230 units and move tall grass near them. Check an old sector 1 save still loads.
- `tests/sector_checks.gd` expects one start, eight people on Crash Beach and a fixed list of stocks. Update these to the new rules; don't weaken them. Other tests may build something they never held: give them the part first.
- The no-build circles follow the three moved water spots by themselves; the old places become buildable. In an old save something may already stand on a new place: check a copy, and make sure the water can still be reached.
- **Biscu is building a base in his sector 1 save.** Work on a copy of the save, never the real one. Tell him if any of his builds lie inside a new no-build circle, and which.

## Tests to add
- Seven starts, each on walkable ground, with water within 80 s and food within 100 s along a walkable route.
- Eight first starts use all seven places, never more than two at one; with "all together", all eight on Crash Beach.
- For deaths at several places: 200 respawns never land within 12,000 units of the body, and reach every start that is allowed.
- A new survivor discovers nothing. One branch reveals the recipes that use a branch, and nothing else. After death the new survivor knows nothing again.
- An old sector 1 save loads; its survivor keeps known recipes, and the new rain pool starts full.

## Rules
- `python tools/check.py` must show PASS before you say it is done. Don't wrap it in an outer timeout.
- Only ever update `D:\Monkey Island\build\MonkeyIsland.exe`. Never a new name or a second exe. **Ask Biscu before replacing it**: he may be playing.
- Open test windows with `--screen 0` or without a window; his main monitor is screen 1.
- No bot runs (stopped until Biscu says so), no server update unless Biscu asks for it, no change to the public download.
- Update `docs/decisions.md`, `docs/islands.md` and `docs/materials-and-recipes.md` ("What the wheel shows").
- Finish with this list for Biscu, corrected to what was really built:
  1. New sector 1 island: press B before touching anything. The wheel is all "?" and tells you to pick something up.
  2. Pick up a branch, then a stone, then a leaf. New things appear each time, with all their parts.
  3. Press J seven times as admin and look at each start. Is there something to do at once? Can you find water without help? Do the three in the middle feel as fair as the beaches?
  4. Let a survivor die, wait 2 minutes, start again: somewhere else, at least 1.5 minutes from your body, with an empty wheel.
  5. Host "all together" with a friend: both on Crash Beach. Then "spread out": different places. How long until you meet, and is that fun or annoying?
  6. Try to build at a start point (refused) and a bit further away (works).
  7. Load your old island: base, items and recipes are still there.
