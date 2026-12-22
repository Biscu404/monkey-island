# Decisions log

Newest sections last. "Decided" means Biscu said so. Earlier decisions with reasons are also in roadmap.md (Decision log) and game-doc.md section 10.

## Concept and basics (early December)
- Multiplayer plane-crash survivors on an island; scarce food and water; fights, trades, alliances. Players love spending limited resources.
- Persistent world: needs tick over hours (also while offline), movement and actions are live. 2D top-down, Godot 4 (GDScript), server-authoritative, PC first (WASD), touch-friendly later.
- Inventory: exactly 2 plain hand slots, no stacking, nothing more for now. The rest lives in world stashes (always stealable, even of sleepers). Sleeping bodies are protected.
- Visible, interruptible timed actions. Proximity text chat bubbles, no voice. Food spoils; spots deplete.
- Scarcity = players x daily need x season multiplier. Bounty ~120% (start), Normal ~80%, Harsh ~60% in announced bursts. All numbers are test dials; a global time dial exists for tests.
- Teaching is a timed action. Alliances strong but not dominant.
- Stayed with Godot rather than Unity.

## Infrastructure
- Real multiplayer with one always-on server (press Play, same world). Oracle Always Free hosting. See hosting.md.
- Pass/fail check approved ("from now on we will do this"); no CLAUDE.md.
- Godot 4.8 on main since PR 8 (Compatibility renderer).

## Death and respawn (2026-12-16, firm)
- Permadeath (PR 6): fainting = death, make a new character. Respawn after a cooldown at random preset spawn points. New survivor keeps about 25% of skill XP. Death must have real consequences.
- PvP knockouts are OK; knocked-out players can be revived; revived players are immune to that attacker.
- No death or theft notices by default (maybe a skill perk).
- Sleepers get hungry slower. Better need warnings ("getting tired").
- All food sources share one supply formula.

## Skills, art, combat
- Skills: see skills-design.md. Sneak mode for everyone at level 0.
- Art: see art-direction.md.
- Combat: strike/guard/step, see combat.md (PR 10, awaiting playtest).
- Admin-only time speed (T / Shift+T, x1 to x600) for names listed in `server/admins.txt`.

## Map and resources (2026-12-17/18; details in island-plan.md and maps/)
- Layout: Biscu's level-design schematic (`maps/map-schematic.svg`, site coordinates in `maps/island-sites.csv`, 16x11 grid, 1,500 units per square) is the base map. Odd, irregular island shape.
- Every resource comes in several patches of different size and richness (near and small vs far and rich), e.g. 3-4 berry patches, at least 2 forests.
- Mountains along the top and down half of the east side; river from the mountains; fish-rich lake in the middle; volcano inland; reef inside a gulf; pirate ship wrecked on cliffs in the north-west; plane sections spread along a crash trail with the cockpit at Crash Beach; NO cargo crates.
- 2026-12-18 changes (confirmed): a new north region beyond the Northern Ridge (columns H-N, via the North Pass, meeting the East Ridge); the two north islets become a north archipelago of about 6 islands; the central lake is bigger, rounder and moved north (about rows 3-6, columns H-I); a bigger open middle; wide beaches in the south-west hook and south of the Reef Gulf, thin strips elsewhere; water spots in the south (proposed: Small Grove spring E9, Crash Beach rock pool H10, Reef Gulf south-shore spring K9).
- All bridges are natural (fallen trees, stepping stones), not pirate-built. Crossings are spread enough. Fishing spots are patches of bubbling water by the shore, no piers or pontoons. Moving fish: later.
- Size: at least 40x today's island; the schematic measures about 215x (about 265x with the new north region). Size is one scale number applied to all coordinates; the recommended start is about 64x (NOT yet decided).
- Water: springs keep flowing on their own; the waterfall pool empties if many drink and refills with rain; bottles can run out; seawater is undrinkable. Containers by use: coconut shell 2 sips, tin can 4, turtle shell (bowl, also for soup); containers placed outside catch rain; a well comes later.
- Crafting: a dedicated crafting table. Building: open the crafting wheel, pick a blueprint, place the outline on the ground, bring materials into it. The materials list "looks good for now"; to be discussed separately.

## Full-size island test build (2026-12-22; details in full-island.md)
- Normal walk speed is 130 u/s (was 150). The map scale is one number, `T.MAP_SCALE` = 3.984802, so S1 to S4 along the trail is 93,600 units = 12 minutes. Biscu judges the size by walking it in the test build.
- 2026-12-22, Biscu: the authoritative layout is the Reef Gulf level design, `maps/map-reef-gulf.png` (16x13 grid). The 16x11 schematic is an older draft.
