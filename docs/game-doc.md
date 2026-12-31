# Beyond the Reef: the complete game document

Updated 25 December 2026 from the code of the experimental version (draft [PR 84](https://github.com/Biscu404/monkey-island/pull/84), protocol 41).

## How to read this

| Label | Meaning |
|---|---|
| **BUILT** | In Biscu's exe, and in the experimental one |
| **EXPERIMENTAL** | Built, but only in the experimental exe, waiting for Biscu to play it |
| **BEING BUILT** | A chat is building it now |
| **APPROVED** | Biscu said yes; not built |
| **PROPOSED** | Has a plan; Biscu has not said yes |
| **OPEN** | No answer yet |

All numbers are test dials from `scripts/tune.gd`. Items, recipes, fire, trees, rocks, plants, animals, food values and weapons are in [materials-and-recipes.md](materials-and-recipes.md).

## 1. The game in one paragraph

A plane has crashed and survivors wash up on one island. It keeps running while players are away. You move live in 2D seen from above, gather and build, talk to people near you, and help, trade with, steal from or fight the others. There is no story and no ending. It is hard, and that pushes people together: two hands, limited action points, recipes with many parts and jobs for two. **Food is plentiful** (Biscu, 24 December 2026); older texts about scarce food are wrong.

## 2. Pillars (a draft Biscu never approved)

1. **People are the content.** Alliances, trades, theft and betrayal make the stories.
2. **You are exposed while you work.** Actions are quick, but visible, and can be interrupted.
3. **The island lives without you.** You come back to news.
4. **Knowledge spreads hand to hand.** Skills and recipes are discovered, and later taught.

The old first pillar, "Too little to share", no longer fits now that food is plentiful. **OPEN:** what replaces it. A suggestion: "Two hands are never enough".

## 3. The island

- **BUILT, big island:** Biscu's Reef Gulf design (`maps/map-reef-gulf.png`), about 89,000 by 72,500 units. Walking speed is 173, so the test route across takes about 9 minutes (it was approved at 12 minutes, with the older speed of 130).
- **BUILT, Sector 1:** the closed southwest of the big island, where friends play. **BUILT, small test island:** one of every kind of object, about 30 seconds across.
- **EXPERIMENTAL:** seven start points in Sector 1, four by the sea and three inland. After a death you start at least 12,000 units from your body.
- **EXPERIMENTAL, washing ashore:** now and then a piece of the plane lands on a random beach. Gulls and junk lead people there; nobody is told.
- **Sea and beaches:** the sea has three depths from the coast: wade to 350 units, swim to 1750, deep beyond. You can swim the sea while your stamina lasts; currents and swirls keep it from being crossed. Sheltered Hook Bay and West Bay have wider shallows.
- **Waves:** about every 5 seconds waves run up the sand, leaving foam and wet sand, never onto grass. Footprints vanish with the next wave. A "Waves: moving / still" setting exists.
- **Wading:** slows you smoothly from 100% at the edge to about 60% at 350 units; you sink to the hips. Lakes and rivers can be waded 80 units from the bank. Planks over water are boarded or left only at a support. Nothing can be built where the waves reach.
- **In water:** if you are knocked down or asleep, your body drifts to dry sand in 2 to 4 seconds while your screen fades to black; nobody can touch you. A death in water leaves the body on dry sand at once. Water steps are heard at twice the range.
- **Fresh water (sector 1):** E at the Central Lake shore or any river bank. All river banks share one stock of 20 sips that refills like the lake's.
- **Seawater:** with empty hands, E at the sea drinks seawater: -10 health and double thirst for one game hour.
- There are no drawn paths. Players find their way by what they see.
- **PROPOSED:** [landmarks and a sun board that tells where you are](https://claude.ai/artifact/PeM8MacHoHP2qtLsKr6uMb); [forest patches, vines on trunks, biome edges and lake plants](https://claude.ai/artifact/UURVrcu9PX3tf4TTJF4ggB); [the sea: waves, wading, swimming, fishing anywhere, ink](https://claude.ai/artifact/1GSmykUPgaSxAJybd1egNN); [walkable mountains](https://claude.ai/artifact/4QszNvhyPnZF2ntGWQ6xSX).

## 4. Survival and time

- **BUILT:** hunger empties in one game day, thirst in half a day. Each empty bar takes 200 health a day; health heals 100 a day while both bars are above 30.
- **BUILT:** every food place holds three times its planned amount and fills again in 6 game hours. Drinking places also refill in 6 game hours. Nothing counts how much the island eats.
- **APPROVED:** most palms carry coconuts (few on young ones, most on the biggest), and every palm can be cut. **APPROVED:** berry bushes nearly everywhere on grass and in forests.
- **BUILT:** at 0 health from hunger or thirst an awake survivor collapses. Others have 180 s to save them with food or water (C); then 90 and 45 s if it happens again within a game day.
- **BUILT:** death is permanent. You drop what you carry, wait 2 real minutes and start a new survivor with 25% to 55% of skill XP, by the Survival level of who died (25% up to level 5, 35% at 10, 42% at 20, 50% at 30, 55% at 40). Action points survive, with at least 10. The body stays 2 game days.
- **BUILT:** when you quit, your survivor sleeps where you left them and can't be hit. Hunger and thirst drop at a third of the speed and stop at 10.
- **BUILT:** a new island runs at x10. Admins change it with T.
- **EXPERIMENTAL, night:** the sky has its own clock in real time: sunrise 10, day 60, sunset 10, night 20 minutes. Nights are dark towards the screen's edges, and fire gives light.

## 5. Action points

- **BUILT:** whoever hosts picks **Action points** or **Real time**, and a refill every 6, 12 or 24 hours. A new player starts with **70** points and gets 5 at each refill, also while asleep. No cap.
- **EXPERIMENTAL:** the Survival level raises the refill, from 6 at level 1 to 25 at level 40.
- **Costs:** a finished fishing cast 1, a small tree 1, medium 2, big 3 for each cutter, a fallen dry tree nothing, a medium or big rock 1 each, lighting a fire 1, planting 1; builds and tools as listed in the recipes. Trees and rocks take the points when they come down, not at the first hit (**EXPERIMENTAL**).
- **Free:** walking, talking, eating, picking up, and everything between players, fighting and raiding included.
- **Known gap:** points belong to the player name, so a new name gets a fresh 70.

## 6. Keeping the leaders from running away (APPROVED as ideas, none built)

Five systems, one at a time: raidable camps that give points; a rest bonus; newcomers in older worlds start with more; upkeep; a bully penalty (a much stronger player gets almost nothing for beating a newcomer). Later: bounties. Out: a jury of dead players, money methods, diminishing returns.

## 7. Carrying, stashes and making things

- **BUILT:** 2 slots, one item each. Press the number to select; again to eat or drink, or to go back to fists.
- **APPROVED:** more slots, at most five: the third and fourth from Survival levels 6 and 18, the last from a worn leather bag.
- **BUILT:** one leaf stash (3 things) and one chest (12) per survivor. Anyone can take from them.
- **BUILT:** crafting with the B wheel, yellow blueprints on the ground and the table menu.
- **EXPERIMENTAL:** a new survivor's wheel shows nothing; a recipe appears once you have held one of its parts. Small holes to hide things in, dug with a digging stick.
- **PROPOSED:** [cosy bases](https://claude.ai/artifact/QzkEmqPg6TGmavhBPAqKah), [houses with floors](https://claude.ai/artifact/8xRKs3fT9RrZTpL47V5eo5), [ranks and machines](https://claude.ai/artifact/RxjWHGhnQs6yKDPic4ELts), [more items](https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt).

## 8. Fighting, stealing, talking

- **BUILT:** strike, guard and step, flint knife and spear, throwing (Z); see [combat.md](combat.md). At 0 health in a fight you are down, not dead: others can rob (E), revive (C), finish you (X) or tie you up (E with rope). A revive gives no immunity.
- **EXPERIMENTAL:** sprint (Shift), a dash out of a sprint, crouching (Ctrl). Crouching is quiet but does not hide you from sight yet.
- **BUILT:** G gives your selected item to the nearest survivor. Text bubbles that only nearby people see. Sounds are shown as marks on the screen. C while down calls for help.
- **BUILT:** your own map (M) and signs, drawn by hand with a dipped pen. **EXPERIMENTAL:** your own flag, and graves you can draw on.
- **BUILT:** rattle alarms, snares and bridges.
- **APPROVED:** armour, shields, bow, bolas, one at a time ([plan](https://claude.ai/artifact/QD5voMW3FmHYtkhHqLd78b)); friendly play part 2, after a test with a friend ([plan](https://claude.ai/artifact/GviLXioh4sjiNZRmZwZvHo)); proximity voice (no plan yet).

## 9. Skills

- **EXPERIMENTAL:** seven skills with 20 levels (Foraging, Fishing, Building, Crafting, Fighting, Defence, Sneaking) and the Survival level above them, up to 40. See [skills-design.md](skills-design.md).
- **APPROVED:** the skills' own abilities, callings and teaching. **EXPERIMENTAL:** the skills book (K), a homemade journal with a camp that grows with the Survival level and a page for each skill.

## 10. Other work

| Work | State |
|---|---|
| Chickens, crabs, parrots | **BUILT** |
| Carrying chickens home, pen, eggs | **BEING BUILT** |
| Crabs that stay alive in your hand; a bigger paper for the map | **PROPOSED** |
| Boar | **APPROVED**, not started |
| Monkeys | **PROPOSED**: a plan is being written |
| Planting, seven plants | **EXPERIMENTAL** |
| Pets, pirate treasure | **APPROVED** as ideas, no plan yet |
| Bots | **BUILT**, off by default, only on the small test island |
| Esc menu, settings, changeable keys | **EXPERIMENTAL**. More languages come later |
| Sound | first axe sounds picked; nothing in the game yet |
| Version names and Easter eggs | names **PROPOSED**; the first five eggs come in an alpha after the sound system |

## 11. Controls (PC)

Every key in the first part can be changed in Settings (**EXPERIMENTAL**).

| Key | Action |
|---|---|
| WASD or arrows | Move |
| Shift, Ctrl, Space | Sprint (hold), crouch (tap or hold), step. Space while sprinting dashes |
| E | Interact: pick up, add to a blueprint, open the table, cook or feed a fire, coconut, berries, wreck, bag, drink, fish, stash, rob a downed survivor, tie with rope, take hold of a body. Point with the mouse to take exactly that one |
| 1, 2 (more with more slots) | Select a slot; again to eat or drink, or to deselect |
| R, Q, G | Store, drop, give the selected item |
| B | The wheel; mouse wheel changes group; left click places, right click or Esc cancels |
| X | Break a build, remove your blueprint, take down an alarm or snare, finish a downed survivor |
| C | Revive or feed a downed survivor, cut a tied one loose; while down, call for help |
| Left mouse or F | Strike; hold about 0.75 s for a heavy. Also cuts trees and breaks rocks |
| Right mouse or V | Guard |
| Z | Hold to aim, let go to throw the selected item |
| K, M, H | Skills, your own map, list of keys |
| Enter, Esc | Talk, menu |
| Mouse wheel, - and = | Three views for everyone; in admin mode out to the whole island |
| F1 | Player or admin mode and the debug menu (host and admins) |
| T, Shift+T, P, O, J, Shift+J | Admin mode only: time speed, +10 points, 0 points, jump between starts |

## 12. Art and sound

- ChatGPT makes the final art later. Claude draws the art for the alpha when Biscu asks.
- Sunlit tropical pixel art seen from above at an angle. Things stand in the ground, with shading; they never look pasted on. Biscu keeps today's survivor, and there are no character classes.
- Sound goes one small step at a time. An edited sound is always shown next to its original.

## 13. Tech and working rules

- Godot 4.8 (Compatibility renderer), GDScript. The host decides everything. Save version 2. Up to 8 players.
- `python tools/check.py` prints PASS or FAIL.
- How work is done: [working-rules.md](working-rules.md).

## 14. Open questions

- Is water still meant to be scarce? Biscu removed food scarcity only.
- Seasons (plenty, normal, harsh) are an old idea that clashes with plentiful food. They are off until Biscu says.
- What replaces the pillar "Too little to share".
- The normal game speed: x10 is built, Biscu once said x1.5.
- A choice between a melee and a ranged path at Fighting level 10.
- A new name gets fresh action points.
