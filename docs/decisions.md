# Decisions log

> **Food is plentiful (Biscu, 24 December 2026).** He removed food scarcity completely. Every older line below about scarce food, a food supply or seasons is struck out or marked.

Newest sections last; the state of all work is at the end. "Decided" means Biscu said so. Earlier decisions with reasons are also in roadmap.md (Decision log) and game-doc.md section 10.

## Concept and basics (early December)
- Multiplayer plane-crash survivors on an island; fights, trades, alliances. (The first idea had scarce food; replaced 24 December.) Players love spending limited resources.
- Persistent world: needs tick over hours (also while offline), movement and actions are live. 2D top-down, Godot 4 (GDScript), server-authoritative, PC first (WASD), touch-friendly later.
- Inventory: 2 plain hand slots, no stacking (more can be earned, at most five). The rest lives in world stashes (always stealable, even of sleepers). Sleeping bodies are protected.
- Visible, interruptible timed actions. Proximity text chat bubbles. ("No voice" was replaced on 24 December: proximity voice is decided, not built.) Food spoils; spots deplete.
- ~~Scarcity = players x daily need x season multiplier, with plenty, normal and harsh seasons.~~ Replaced 24 December: food is plentiful and there is no formula. A global time dial exists for tests.
- Teaching is a timed action. Alliances strong but not dominant.
- Stayed with Godot rather than Unity.

## Infrastructure
- Real multiplayer with one always-on server (press Play, same world). Oracle Always Free hosting. See hosting.md.
- Pass/fail check approved ("from now on we will do this"); no CLAUDE.md.
- Godot 4.8 on main since PR 8 (Compatibility renderer).

## Death and respawn (2026-12-16, firm)
- Permadeath (PR 6): fainting = death, make a new character. Respawn after a cooldown at random preset spawn points. New survivor keeps 25% to 55% of skill XP, by the Survival level of who died (25% up to level 5, 35% at 10, 42% at 20, 50% at 30, 55% at 40) (changed 2026-12-26). Death must have real consequences.
- PvP knockouts are OK; knocked-out players can be revived; revived players are immune to that attacker. (Replaced 2026-12-23: a revive gives no immunity.)
- No death or theft notices by default (maybe a skill perk).
- Sleepers get hungry slower. Better need warnings ("getting tired").
- ~~All food sources share one supply formula.~~ Replaced 24 December.

## Skills, art, combat
- Skills: see skills-design.md. Sneaking for everyone at level 0.
- Art: see art-direction.md.
- Combat: strike/guard/step, see combat.md.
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
- Normal walk speed is 130 u/s (was 150; 173 since 24 December, so the route now takes about 9 minutes). The map scale is one number, `T.MAP_SCALE` = 3.984802, so S1 to S4 along the trail is 93,600 units = 12 minutes. Biscu judges the size by walking it in the test build.
- 2026-12-22, Biscu: the authoritative layout is the Reef Gulf level design, `maps/map-reef-gulf.png` (16x13 grid). The 16x11 schematic is an older draft.

## 2026-12-22: pace, carrying, materials, anti-snowball
- Materials are neither plentiful nor scarce. (~~Scarcity lives in food~~: replaced 24 December, food is plentiful.)
- The island size is approved by walking it (12 minutes across). Drawn paths are only for testing; the real game has none, players use landmarks. The zoom-out map is for the host and admins only (since 25 December everyone has three near views).
- A small test island, and maps made from reusable pieces.
- Action points as a setting next to real time: 70 to start (40 until 23 December), +5 per refill, refill every 6, 12 or 24 hours (testing with 6), no cap on saving. A full day away should bank about 30 minutes of play. Skills, levels and some items add more. No diminishing returns.
- Free: walking, talking, eating, picking up, defending, and everything between players, including attacking (read to include robbing, finishing off and raiding). Cost points: fishing, building, crafting, tree cutting, each set separately.
- Everyone starts with 2 slots; more come from gear and skills, up to 4 or 5 in total.
- Anti-snowball, one at a time: raidable point camps, rest bonus, newcomers start higher in older worlds, upkeep (materials and a bit of time), bully penalty (numbers to be decided, using fight bots and friends). Out: a jury of dead players, money methods, diminishing returns. Later: bounties; themed updates such as alliances.
- Camps have no protection while the owner sleeps or is away; walls come in material tiers; learn from Unturned and Rust. Sleeping bodies still cannot be hurt.
- Materials: the trimmed list was approved. Fibre is made from vines and palm leaves. Wood has grades, with hidden ironwood at the top. Each area has a premium material (obsidian at the top of the volcano). Sulphur between volcano and mountains, bamboo in its own area, dry grass at beaches, volcano and a later desert. Coral parked; no bark or seat foam.
- Giant trees can be felled (tall trees need two players). Finished builds can be broken slowly and loudly, half drops; unfinished: anyone adds, nobody takes.
- Biscu likes animals, and wants walkable mountains and bases on different heights. The designs for both are still proposals.
- ChatGPT does the art; Claude does the programming. (Refined 2026-12-23, see below.)
- Build order: the 8 steps in game-doc.md section 14.

## Choppable trees (2026-12-24)
- Decided: a falling giant tree hurts (40 of 100), as a test. One switch turns it off. The warning is the tree leaning, drifting leaves and its shadow: no red zone or text.
- Decided: the three giant kinds replace the old giant trees everywhere, in the same places, and look like one forest.
- Decided: two survivors cut a giant. A very good axe, much later, will let one do it alone.
- Decided: a felled tree gives 2 to 4 leaves; the item is now called "Leaf".

## Wheel, blueprints and the table menu (2026-12-24)
- Decided: no more dragging items onto each other. Everything is a yellow blueprint on the ground, filled with E, picked on a radial wheel (B) that replaces the notebook. Four groups: Tools, Fire, Camp, Building.
- Decided: the crafting table gets a proper menu (planks and rope), and the wheel and menu should look finished. Biscu will judge the table's look after seeing it.
- Kept from ChatGPT's work: only the new map (M). Its crafting was not used.
- ~~Decided: a new survivor sees fibre, flint axe, campfire and leaf stash; the rest appears once one of its parts has been held.~~
- After playing: a new survivor sees only fibre, flint axe and fishing rod (replaced 24 December: nothing at all until a part is held). The stone axe is a higher tier, made at the crafting table with 2 stones.
- After playing: flint axe and old fire axe slightly weaker. A heavy is released the moment it is charged and takes a little longer to charge.
- After playing: a pen lasts 5,000 pixels, and the map's paper is 1.75 times as wide and as high.
- After playing: a blueprint takes each material only as often as it asks. A campfire is 2 branches and 2 stones; tinder lights it.
- After playing: one clear prompt card instead of small passing lines, and messages stay long enough to read.
- After playing: dragging an item onto a blueprint is back as a second way to add it. Items onto items stays out.
- After playing: item slots sit in a wooden tray, the same on the island and at the table, whose title card is gone.
- After playing: the admin menu is smaller, with no hunger and no thirst as their own switches and sliders for slots and speed.

## Sector 1 atmosphere (2026-12-24)

- Players can break only what is made breakable: driftwood, root tangles and rock piles, which are new looks for some branch and stone spots and give the same.
- Tall grass hides people, items and leaf stashes beyond 100 units, and can be burnt.
- Fixed hiding places (suitcases, hollow logs, rock gaps) are on hold: Biscu does not want hiding places in a fixed spot, and stashes are being rethought.
- No sound and no night here; they are planned separately.

## Decisions of 2026-12-23 and 24 on revives, art and starting points
- A revive gives no immunity (23 December; replaces the 16 December rule).
- ChatGPT makes the final art later. Claude draws the art for the alpha when Biscu asks (asked on 23 and 24 December; the latter for all tools, items and animations). Claude does the programming.
- A new player starts with 70 action points (23 December; replaces 40).

## Campfire (2026-12-25)
- Built on its own branch (`claude/project-thread-1jnww0`), build 1 of 4. Not yet playtested.
- Biscu's rules: fires burn in real seconds (branch 60 s, log 300 s, at most 2,700 s of fuel). Resin is no longer fuel.
- A fire shows its fuel by its size: low from the start, big from 240 s, with no bar or timer. When the fuel runs out it gives embers for 120 s, then it is cold.
- Charcoal comes only from logs (2 pieces each, at most 6 held). Water puts a fire out.
- Standing in flames hurts (see [combat.md](combat.md)).
- All numbers are first-guess dials in `scripts/tune.gd`.

## Planting, part 1 (2026-12-24)
- Decided: seven plants that are planted near camp, need no daily chores and never die of neglect. It must not replace foraging, and it never makes wild food less.
- Decided: players learn what a plant likes by looking at it. No table, score or timer on screen. Strange seeds don't say what they are until they are young.
- Claude's calls, to check in play: cooked roots and pumpkin keep 2 days from the moment they are cooked; a plant blocks building within 30 units (so a leaf shade can go right beside it); bots pick ripe planted food but never plant; harvests give no skill XP yet.

## Friendly play, part 1 (2026-12-24)
- Decided: hunger and thirst no longer kill at once. At 0 health an awake survivor collapses, with 180 s to be saved, then 90 and 45 s if it happens again within a game day.
- Decided: C while holding food or water saves them. They stand with 15 health and at least 15 in both bars. Eating their own does the same.
- Decided: C while down calls for help (the "help" noise, 2,000, every 5 s at most), with no name and a raised hand.
- Claude's call, to check in play: a collapsed survivor can't be tied up, since a rope would stand them up without food.

## Sprint and dash (2026-12-25)
- Built from Biscu's prompt: hold Shift to sprint, Space while sprinting is a sprint dash. Every number is a first guess in `scripts/tune.gd` (`SPRINT_*`, `NOTICE_SPRINT`, `NOISE_SPRINT_STEP`).
- Stamina is shared with fighting. `stam_max(p)` is the size of the bar (the survival skill will raise it to 150 later) and `sprint_cost(p)` is the cost.
- Sprinting is louder (hidden steps carry 500, not 250) and animals notice it from 330. A chicken is 1.15 x faster than a sprint.
- Claude's call, to check in play: the crafting wheel and table release Shift like other menus do; the F1 debug menu does not, so admins can test sprinting.

## Your own flag (2026-12-25, flags and graves plan, build 1)
- A flag is a Camp build (1 log, 2 leaves, 1 fibre, 1 AP), breakable like a sign, at most 3 standing per survivor (blueprints count).
- The cloth is 64x44. Pens draw on it, snips cut its shape (what comes loose from the pole side falls), resin seals it for good.
- Anyone may change an unsealed flag. Admins see who last changed it and can clear a drawing from F1.
- Pictures are never in the 20 Hz updates. A flag carries a cloth id and a revision; a client asks once per revision. PROTOCOL 37 (35 and 36 are used on other branches). SAVE_VERSION unchanged.

## Digging stick and graves (2026-12-25, flags and graves plan, build 2)
- The digging stick was taken from the hidden-things plan and nothing else from it.
- E takes hold of a body and lets go. Dragging is half speed. Holding E for 3 s with a digging stick buries it on grass or sand, one dig of the stick, no AP. A hit stops it. Test dummies leave no graves; bots do.
- The grave marker (Camp) only goes on a mound without one. Its board is 32x30, drawn like a flag; the screen shows the name and days under it.
- A bare mound sinks after 5 game days. A marked grave stands 25 days after it was last opened, the last 5 leaning and mossy, then falls once when an awake survivor sees it (or quietly after 5 more days). At most 80 marked graves.
- The dead-body grave stone is gone.
- Graves are sent when they change, never in the 20 Hz update. PROTOCOL 38, SAVE_VERSION unchanged.
- The Camp wheel has nine things, so a group over eight uses a slightly wider ring.

## Start points and hidden recipes (2026-12-24)
- Decided: sector 1 has seven start points, four by the sea and three inland. First starts are spread out by default; the host can choose all together.
- Decided: after a death you start somewhere else, at least 12,000 units from your body.
- Decided: a new survivor knows no recipes. Picking up a part reveals what uses it, with the full list of parts.

## Four sizes of trees (2026-12-24)
- Decided (Biscu): fallen dry trees, small, medium and big. The width of the stem alone says the size: half widths 3, 6 to 8 and 16 to 17 art pixels, nothing in between.
- Decided (Biscu): a lone survivor starts on fallen and small trees (fallen ones cost no points), saves points for medium ones and needs a second person for big ones. Numbers are in `T.TREE_SIZES`, all test dials.
- Decided (Biscu): the three small looks (twin stem, young round, tall narrow) are mixed evenly. Sea almond is now a one-person medium tree, joined by the island pine and the trumpet tree (the trumpet tree later left the game, see Tree families). Kapok and strangler fig are the big ones. Palms can be felled with an axe (built 25 December, awaiting playtest).
- Claude's call, to check in play: medium trees hurt nobody; "alone" at a big tree means nobody else has cut it and nobody awake is within 300.
- An island saved before this has all its trees stand again once; a tree stays away while a build, stash, plank, dropped item or sleeper is where it would stand (`S.treeless`, `T.TREE_LAYOUT`).
- Trees take their action points when they fall, not at the first hit (25 December). Whoever swung at it at least twice, and whoever swung last, pays the full price; one accidental swing costs nothing. You need the points for every hit. Rocks work the same way.

## Washing ashore (2026-12-25, to be playtested)
- Now and then a broken-off piece of the plane lands on a random stretch of sector 1's sea beach. There is no list of beaches, so places can't be learned by heart: every metre of usable beach has the same chance. Rules and numbers: `scripts/washup.gd`, `scripts/tune.gd` (WASH_*).
- Nobody is told. Gulls (a mark at the screen edge from 10,000 units on the beach and 8,000 inland, then circling above) and junk along the waterline lead people there.
- 6 to 8 things inside, 2 or 3 of them cloth (no use until flags). The heavy part costs 3 action points alone, or nothing when a second survivor presses E within 5 seconds.
- One at a time, stays a game day (longer while somebody awake is near), the next 0.5 to 2 days later, only while somebody is awake.
- The piece is not solid. The admins' "Near me" button also ignores the spacing from the last three places.

## Crouching, small sound marks and three views (2026-12-25, to be playtested)
- Ctrl crouches: a tap (under 0.25 s) switches, a hold is down until release. Half walking speed (`T.CROUCH_MULT`). Strike, throw, guard, step, being hit, knocked down, tied or snared stand you up. Each change shows for at least 0.08 s on other screens; four dips in 2 s are a "wiggle" event nothing uses yet.
- A crouched step under the leaves carries 130 (walking 250, sprint 500) and shows one tiny ring. Animals notice the crouched from 70; walking with the guard up is now ordinary walking.
- Crouching does not hide you from sight yet (no invisibility, no shorter seeing distance, no XP): that waits for the Sneaking skill. The old "no sneaking with a lit torch" rule now only matters for that later hiding.
- Sound marks are small: ring 30 beside you to 12 at the edge of the normal view, help and fall keep full size; F1 has a "Sound mark size" slider.
- Everyone has three views: 1.11, 1.5 (start), 2.0. Admins go on out to the whole island and click to teleport as before. Zoom shows more ground only: hearing range is unchanged.

## Rocks and paying at the end (2026-12-25, to be playtested)
- Trees and rocks take no points at the hit. They are taken when the tree falls or the rock breaks, from whoever swung at it twice or more and from whoever swung last. You still need the points for every hit; a helper who has fewer by then pays what they have. Tool wear goes to the same people, at the same moment.
- Two pickaxes (flint by hand, stone at the table) and three rock sizes, each with three looks. A big rock takes two people, like a giant tree. Numbers are in materials-and-recipes.md and are guesses to playtest.
- A harder grade of rock is not made yet; the pickaxe "grade" is there for it.

## Decisions up to 24 December, with their plans
- Crafting: B wheel, ground blueprints and a crafting table menu. Items are never dragged onto each other; dragging an item onto a blueprint is allowed. The wheel starts empty (24 December). The stone axe is made at the table
- Big trees need two people. The trunk breaks above the roots
- Animals come in steps: chickens, crabs and parrots are in; boar and monkeys come later. [Plan](https://claude.ai/artifact/9r7Tarqu2dNLjzaZdJ5TjL)
- Sector 1 plants and tall grass (PR 44). Fixed hiding places are on hold. [Plan](https://claude.ai/artifact/PySA1fq2guD1rPRjWT6g4i)
- Bots, for testing and for filling the island; 4 on the online server at first. [Plan](https://claude.ai/artifact/QsXjHGd6iKGUkmTratye11)
- Seeing sounds on screen (PR 45). [Plan](https://claude.ai/artifact/GviLXioh4sjiNZRmZwZvHo)
- Friendly play, in parts. [Plan](https://claude.ai/artifact/GviLXioh4sjiNZRmZwZvHo)
- Night: sunrise 10, day 60, sunset 10, night 20 real minutes. [Plan](https://claude.ai/artifact/39x6af55nYknj2cG9HoNPM) (in the game: experimental)
- Seven skills (first planned as eight) in five prompts, started one at a time by Biscu. At most five slots: 2 at the start, two from levels, one from a worn leather bag. [Plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX)
- Weapons, shields and armour. [Proposal](https://claude.ai/artifact/QD5voMW3FmHYtkhHqLd78b). Part 1: flint knife, flint spear, throwing with Z. Armour, shields, bow and bolas later, one at a time
- More items. [Proposal](https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt), Biscu is still reviewing it
- Sound recordings were parked on 24 December; a sound chat has worked on the axe since
- Planting, part 1: seven plants, strange seeds, leaf shade. Part 2 (mixing seeds, more plants) is not designed into the screens

## Decisions of 24 and 25 December from Biscu's playtest and after
- **Food scarcity is gone, completely.** Much more food, many more animals. Most palms carry coconuts: few on young ones, more on medium, most on the biggest.
- Walking is 33% faster, with a sprint that costs stamina.
- Thin trees take one person, thick ones two. The little trees were redrawn instead of removed.
- Vines are to grow on tree trunks, and forests to have bigger patches with places where monkeys spawn. Not built.
- Fishing in any water, with five hidden stages of running empty. The sea in at least three depths: walk, swim, boat. Waves and wet sand. Not built.
- Many strange landmarks, and a way to know where you are. Not built.
- Biscu is always admin and can make others admin.
- He keeps the goofy panicking charge attack forever.
- No story and no ending. Proximity voice: yes. Pets, machines, cosy bases, planting, flags, graves, washing ashore and a small vague treasure trail: yes. An ending: dropped. A secret wish and a playable guitar: later.
- One Survival level up to 40, raised by all seven skills; it gives faster walking, never a faster sprint.
- A house shows only your own floor, with the front wall cut away; nobody sees through walls, windows give a view.
- Settings change only when you press Apply.
- No character classes: the survivor's looks are the same normal person drawn in other ways.
- The name is Beyond the Reef.
- The first five Easter eggs go into an alpha after the sound system; later only big versions get a set.
- One build at a time, and Biscu approves each one before it starts.

## Where things stand (2026-12-25)
**In his exe** means [PR 72](https://github.com/Biscu404/monkey-island/pull/72) and everything under it. **Experimental** means it is only in the experimental exe (PRs 80 to 84) and waits for Biscu to play it.

| Work | State |
|---|---|
| Wheel, ground blueprints, crafting table, chickens and crabs, tall grass, bots (off), sounds shown on screen, friendly play part 1 | on `main` (0.9) |
| Parrots and many more animals, wooden screen, lag fix, more food, faster walking, flint knife and spear, throwing | in his exe |
| Campfire, sprint and dash, crouch, sound marks, three views | experimental |
| Night, part 1 | experimental |
| Seven skills and the Survival level | experimental. Abilities, callings and teaching are approved, not started |
| Four sizes of trees; rocks and pickaxes; points paid at the end | experimental |
| Planting part 1; flag; graves and digging stick; washing ashore; seven starts and hidden recipes | experimental |
| Esc menu, settings, changeable keys | experimental |
| Crab eyes that show where it looks | draft PR 85, to be toned down |
| Carrying chickens, pen, eggs | experimental (PR 87) |
| Palms you can cut, most with coconuts | built, awaiting playtest |
| Berry bushes everywhere | built, waiting for playtest |
| Crabs that stay alive; bigger map paper | planned, waiting for Biscu |
| Forest patches and vines, biome edges, lake; landmarks; sea; cosy bases; houses with floors; machines and ranks; more items | planned, waiting for Biscu |
| Armour, shields, bow, bolas | approved, one at a time |
| Friendly play part 2 | waits for a test with a friend |
| Monkeys, boar, pets, proximity voice, treasure trail | wanted; a monkey plan is being written, and pets, voice and treasure have no plan yet |
| Camps that give points, rest bonus, newcomer head start, upkeep, bully penalty | ideas approved, not planned |
| Sound | first axe sounds picked, nothing in the game |

## Chicken pen, eggs and sleeping chickens (2026-12-25, to be playtested)
- Wild flocks sleep on the ground at night now (they used to roost out of reach). A sleeping chicken can be picked up with E (0.6 s, no action point) and is held in both hands. Walking, sprinting or dashing upsets it; crouching calms it, and rocking with A and D while crouched calms it faster. At full upset it jumps out.
- Chicken pen: on the wheel's Animals group, 6 branches, 1 rope, 2 palm leaves, 2 action points, one per survivor. It breaks like a leaf wall and is 3x2 wall squares. It needs open, dry ground in the sun. It holds 3 chickens, 3 eggs, 6 berries and 6 drinks of water.
- Each morning a chicken in the pen eats 1 berry, drinks 1 drink and needs sun. With all three it is healthy and lays an egg. If one is missing it is sad, then sick, then dead on the third bad morning. The count runs only while the owner is awake in game for 10 minutes or more.
- Petting by day gives hearts and a peep. A petted hen that lays may leave a white feather.
- Strangers walking near the pen at night wake it (a cluck).
- Eggs: egg (10 food, 0 water, keeps 6 game days) and cooked egg (20 food, keeps 2 days). Cooked on a campfire like fish. One slot each.
- Three new sound marks: cluck, squawk, peep.
- F1 World tab: buttons to give a sleeping chicken, put a stocked pen, run the next morning, and make pen chickens sad, sick or healthy.
- Network protocol is now 42.
- All numbers are first guesses. Dials are in `scripts/tune.gd`. Rules: `scripts/chickens.gd`; drawing: `scripts/chicken_view.gd`.

## New main menu and settings window (Biscu, 2026-12-25, to be playtested)
- The title menu is a picture: the beach by day, the campfire at night, with hanging driftwood planks on both. It shows the light of your last island (your own island stands still while closed; an online one goes on). Never played: the beach. `--menu day|night` forces one.
- "Play with a friend on this PC" is its own paper page with the old choices.
- Settings: the same settings and rules (nothing changes until Apply), in a new window with planks, switches and < > boxes.
- "Your plane went down. Food and water are scarce." is gone.
- Looks only: no game rules, saves or network changes. Code: `scripts/title_menu.gd`, `scripts/settings_window.gd`, shared pieces in `scripts/menu_widgets.gd`.

## Less XP for spamming one skill (26 December 2026)
- Decided: the first 5 levels of a skill don't count; then 3 levels a day per XP bar at full XP, then a slow drop to 65% at 6 levels. This replaces "250 XP a day in full, then 80%". The +30% bonus stays. The host keeps a small hidden record to check the numbers later.

## Tree families (26 December 2026)

- Decided (Biscu): three families, each in small, medium and big. Pale (tall narrow, pale tree, great pale tree), pine (young pine, island pine, great pine), leafy (young round and twin stem, sea almond, kapok and strangler fig). The trumpet tree left the game; every one became a medium pale tree.
- The area decides the family: The Pines grows pines, Pale Wood pale trees, everywhere else (and between areas) leafy. 85% of trees take their area's family and 15% one of the other two, fixed by where the tree stands (T.TREE_OWN_FAMILY). Areas come from scripts/islands/areas.gd.
- Trees stand where they stood and keep their size. Roots are soft folds. The small test island has one of each new tree. PROTOCOL 47, SAVE_VERSION unchanged (now 48, see Eleven areas on the ground below).

## Eleven areas on the ground (27 December 2026)

- The big island (Sector 1) has eleven areas that look different: Broken Wood, The Pines, Gold Plains, Berry Meadow, Old Forest, Pale Wood, Lakeside, Boulder Fields, Palm Coast, White Sands, Crab Rocks. The area table (ground colour, trees per size, palms, tall grass, low plants, groups, material multipliers, parts) is in `scripts/islands/zones.gd`; forests and palm groves in `scripts/islands/forest_data.gd`. Server and client read the same table.
- Forests have patches of four ages (clearing, young, old, grown). 90% of a forest's trees are of its own family. No forest stands within 800 units of a start point.
- Broken Wood has a burnt patch: no plants inside, charred trees and wreck pieces drawn from drafts in `art/burnt`. No animals there.
- Every basic material (wood, stone, flint, vines, fibre, resin) grows in every area. Logs 3x in Broken Wood and The Pines; stone and flint 3x in Boulder Fields and 1.5x in Crab Rocks; vines 3x in Old Forest; tall dry grass 3x in Gold Plains. Food and water stocks are unchanged, so some areas have no water of their own.
- Single crabs live along the coast: about one per six screens, about five times as many in Crab Rocks, none in Broken Wood. Chickens: ten flocks in Gold Plains and Berry Meadow.
- Small and medium trees have a flat leafy shade at the foot. No loose crown shade hangs without a tree. Lying trunks have a shadow.
- Network protocol is now 48. Save format unchanged. Old bases on an existing save may end up inside a forest, because trees and ground moved.
- Not built yet: sand colour tones per beach, leaf roofs, light and seeing in forests, hills. (hills were built after this, see below)

## Three hills and a small bank (27 December 2026)
- Four height pieces in sector 1: Table Rock (Gold Plains), a rocky hill (Boulder Fields), a soft hill (Berry Meadow) and a small bank near the South Meadows start.
- No height levels. Rock is blocked ground. The two ways up Table Rock and the rocky hill are slopes.
- Slopes and the bank are walked at 0.6 of normal pace (walk, sprint, sprint dash), starting at the very bottom. Step, dodge and knockback are unchanged. The soft hill does not slow you.
- Nothing is built, planted, dug or laid on or just beside a slope or the bank ("Too steep to build here."). Plants, loose things and tall grass keep off rock, slopes and the bank.
- Old saves: once, on load, builds and stashes standing in rock or on steep ground are taken down with their materials beside them, and people, items and animals move to free ground.
- The shadow under slopes was left out.
- PROTOCOL 49, SAVE_VERSION unchanged (2).
- Art is in art/hills/, places in scripts/hills_data.gd, code in scripts/hills.gd, test in tests/hill_checks.gd.

## The sea (27 December 2026)
- Three depths from the coast: wade up to 350 units, swim up to 1750, deep water beyond. The sea is swum (lakes and rivers are not).
- Sheltered Hook Bay and West Bay have wider shallows.
- Waves run up the sand about every 5 seconds and leave foam and wet sand. They never reach grass. Footprints on the sand vanish with the next wave. A "Waves: moving / still" setting turns the motion off.
- Wading slows you smoothly, from 100% at the edge to about 60% at 350 units. You sink to the hips. Lakes and rivers can be waded 80 units from the bank.
- Planks over water are either boarded or left only at a support.
- Nothing can be built where the waves reach.
- Knocked down or asleep in water: the body drifts to dry sand in 2 to 4 seconds. Your screen fades to black meanwhile, and nobody can touch you. A death in water leaves the body on dry sand at once.
- Water steps are heard at twice the range.
- Empty hands and E at the sea drink seawater: -10 health and double thirst for one game hour.
- The server decides everything. Shore distances are computed in advance by `tools/gen_shore.gd` into `art/sea/shore_*.res`; run it again if the coast, grass or bays change.
- Numbers are in `scripts/tune.gd`.

## Swimming (27 December 2026)
- Past 350 units you swim: you sink to head and shoulders by 600, speed keeps falling with the wading formula, no sprint.
- A swimmer can talk, drop things and use the map. Everything else is refused. A torch goes out. Swimmers can be hit from the shallows and bridges.
- Stamina drains 2 a second, moving or still, and never comes back in the water. Tired strokes from 30.
- Out of stamina you go under, drift ashore and cough up there: -25 health, -20 water, 20 stamina. With 25 health or less you collapse instead; you never die of it. One thing you carried washes up nearby a minute later.
- Things dropped at sea, and what the dead carried, wash up on the nearest beach after a minute. They are saved.
- Currents (from `art-lab/swimming/swirls.js`): unseen squares from 1000 units push mostly outward, swirls from 1750, none past 3050, a rare small one in the middle water (admins can call one: F1, World). The server decides the push; positions follow from the server's clock, so screens draw the same swirls.
- The new water (mid waves, swirls) is drawn only in sector 1 and about one screen past its line.
- Bots swim straight out. Animals don't swim.
- PROTOCOL 52.

## Lizards (27 December 2026)
- Built from the approved lizard plan, sector 1 homes only (all 16 planned homes are inside its border).
- PROTOCOL 53. The save version is unchanged; old saves get their lizard homes on loading.

## Building system, step 1 (31 December 2026)
- Biscu asked for an experimental building system that can be switched on and off.
- Design: the frame is the base; the material put on it decides the wall (leaf, log or stone).
- Switch S.building is "old" or "new", off by default. Save version unchanged; PROTOCOL 56.
- A save holding frames or stone walls must not be opened in an older version.

## Building system, step 2: the stockpile (31 December 2026)
- Built as in the design: 12 of one kind, anybody can take, outlines within 200 units (measured from the outline) draw from the builder's or the owner's pile.
- Claude's choices: three stockpiles each counts outlines too; a built stockpile still works and is drawn from with the switch off, like other things already built.
- To playtest: with E you can take only one piece out at a time, because a second press puts it back.

## Building system, step 3: the gate (31 December 2026)
- Built as in the design: tied, untied and open; known people pass at once; a stranger unties it in 6 s; the owner shows it by holding E.
- Taken from `docs/plans/items-prompt-1-own-place.md` although the design summary leaves it out: a flint knife cuts the rope in 2 s.
- Claude's choices: a cut rope is gone (it is not paid back on breaking); only someone the gate knows puts a new one in; letting go of E stops the untying.
- To playtest: is 6 seconds too long or too short, and can the knot be heard from inside the house?

## Building system, step 4: the roof (31 December 2026)
- Built as in the design. A bed that heals under it comes with step 8, food on shelves with step 6, and the hearth and daub that let a fire burn under it with steps 7 and 6.
- Claude's choices: in the code it is `hut_roof`, because `leaf_roof` is already the crowns of the trees; it is drawn a little raised, so the walls under it show; bots still see people under a roof.
- To playtest: does the roof hide too much of the walls, and is 48 units right?

## Building system, step 5: damage, repair, tools, taking down (31 December 2026)
- Built as in the design (scripts/damage.gd).
- Claude's choices: "40% faster" is 1.4 times as fast; the tool loses a use at half and at the end; two people breaking the same thing add up; putting the tool away stops the work; burnt wood does not come back from your own campfire, or a fire would give free branches.
- To playtest: are 6 s with an axe (leaf wall) and 23 s (log wall) right, and is one piece per half too cheap a repair?

## Building system, step 6: improvements on walls and gates (31 December 2026)
- Built as in the design (scripts/improvements.gd): stone foot, spikes, shelf, lamp, bell, daub.
- With the switch off, what is already on stays and works (shelf, lamp, bell, daub); the stone foot and spikes only change the new breaking, so they do nothing then.
- Claude's choices: moss silences the bell's next ring only and is used up; an upgrade to stone drops the daub and keeps the rest; anybody may put an improvement on an empty place, only the owner replaces one; taking a started daub off takes its clay with it; unburnt lamp resin comes back when the lamp or wall goes; a lit torch and live lizards don't go on a shelf.
- To playtest: is a night per resin right, and do the spikes hurt enough to matter?

## Building system, step 7: fire and table (31 December 2026)
- Built as in the design (scripts/workshop.gd for the table and mending; hearth and spit work in fire.gd).
- Claude's choices: the hearth slows how fast fuel burns, so it never stacks with the Survival bonus; mending is refused while it would give back less than the tool has; a spit leaves a live lizard alone unless it is the one selected; mending gives no XP; with the switch off, mending is off but hearth, spit and saw edge keep working.
- The table now remembers which card its parts were put there for. Before, a stone pickaxe could not be made at all: it takes the same parts as the stone axe, which always won.
- To playtest: are three mendings and a fifth each right?

## Building system, step 8: a home (31 December 2026)
- Built as in the design and the cosy-bases plan (scripts/home.gd): seat, mat, bed, twelve kinds, four levels.
- Claude's choices: the home's healing and the Survival level's don't add up, the larger counts; the cosy levels and the bed are fully off with the switch off; leaving restarts the 10 seconds; the icon and the three builds use existing pictures until they are drawn.
- To playtest: is a level 3 home too easy, and do you want a nicer home or does it feel like a shopping list?
