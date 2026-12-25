# Monkey Island: the complete game document

Updated 24 December 2026. Working title: "Monkey Island" is someone else's trademark and must be renamed before any public release.

## How to read this

| Label | Meaning |
|---|---|
| **BUILT** | In the combined test version ([PR 42](https://github.com/Biscu404/monkey-island/pull/42)). Much of it is in draft PRs 40 to 43, not yet on `main` |
| **BEING BUILT** | A chat is building it now, or it is built on its own branch and not yet combined |
| **PLANNED** | Has a plan; not built. Some plans are not approved yet, and the text says so |
| **OPEN** | No answer yet |

All numbers are test dials from `scripts/tune.gd`. Materials, items, recipes, fire, trees, animals, food values and weapons are in [materials-and-recipes.md](materials-and-recipes.md).

## 1. The game in one paragraph

A plane has crashed and survivors wash up on one island with too little food and water for everyone. The island keeps running while players are away. You move live in 2D seen from above, gather and hoard, talk to people near you, and help, trade with, steal from or fight the others. Alliances should be strong but not take over. It starts simple, stays playable, and grows one tested piece at a time.

## 2. Where the build stands

- **On `main`:** the full-size island and the small test island, Sector 1, action points, the first crafting system, coconuts, fire, torches and clay, drawing, tying and bridges, the admin mode and debug menu, the alpha art (PRs 36 and 38, protocol 21).
- **Combined test version, draft, not merged:** ground blueprints, B wheel and table menu (PR 40), animal art (PR 41), big trees (PR 43), animals part 1 (PR 42, protocol 28).
- **Separate drafts, not in the combined version:** Sector 1 plants (PR 44), seeing sounds on screen (PR 45).
- **Online server:** updated once on 2026-12-23 (protocol 12, small island) and not since, so newer copies are turned away. Test with **Host** or **Practice offline**. It is updated only when Biscu says.

## 3. Pillars (proposed, not approved)

1. **Too little to share.** Food and water never quite cover everyone.
2. **People are the content.** Alliances, trades, theft and betrayal make the stories.
3. **Time is exposure.** Actions take visible time and can be interrupted.
4. **The island lives without you.** You come back to news.
5. **Knowledge spreads hand to hand.** Skills are discovered, taught or kept secret.

The game is not a text RPG, not cute, and not won by spending money.

## 4. The island

- **BUILT, big island:** Biscu's Reef Gulf design (`maps/map-reef-gulf.png`). Walking speed 130; the test route across takes 12 minutes. Forests of fallen, small, medium and big trees under a closed leaf roof, palms, rivers, lake, mountains and volcano (they block), fords and natural bridges, 8 beach spawns, the cockpit wreck, planned food, water and fishing spots. Ridges, volcano, rocks and some landmarks are placeholder art.
- **BUILT, small test island:** about 30 seconds across, one of every kind of object near the spawn.
- **BUILT, Sector 1:** the southwest of the big island, closed along Biscu's red line. One start on Crash Beach, no building near it, drinking along the lake shore, bags from the wreck, three places to find, campfire smoke at the screen's edge, time at x10.
- There are no drawn paths; players find their way by landmarks.
- **OPEN:** whether shared landmarks refill or are protected from taking apart.

## 5. Survival and time

- **BUILT:** hunger empties in one game day, thirst in half a day. Each empty bar takes 200 health a day; health heals 100 a day while both bars are above 30. At 0 you die.
- **BUILT:** timers run on world time. A new island starts at x60 (a day is 24 real minutes; Sector 1 at x10). Admins change it with T.
- **BUILT:** when you quit, your survivor sleeps where you left them. Sleepers cannot be hit; their hunger and thirst drop at a third of the speed and stop at 10. The island saves itself.
- **BUILT:** death is permanent. You drop what you carry, wait 2 real minutes and start a new survivor at a random beach with 25% of your skill XP. The body stays 2 game days. Action points survive, with at least 10. Everyone is told who died and why.

## 6. Action points

- **BUILT:** whoever hosts picks **Action points** or **Real time**, and a refill every 6, 12 or 24 hours.
- **BUILT:** a new player starts with **70** points and gets 5 at each refill, also while asleep or while the island is closed. No cap.
- **BUILT costs:** a finished fishing cast 1, cutting a small tree 1, a medium one 2, a big one 3 for each cutter, a fallen dry tree nothing, lighting a fire 1, and building or making as listed in [materials-and-recipes.md](materials-and-recipes.md). Walking, talking, eating, picking up, defending and everything between players are free.
- **Known gap:** points belong to the player name, so a new name gets a fresh 70.

## 7. Keeping the leaders from running away (PLANNED)

Five systems, added one at a time, none built: raidable camps that give points; a rest bonus; newcomers in older worlds start with more; upkeep; a bully penalty (a much stronger player gets almost nothing for beating a newcomer). Later: bounties. Out: a jury of dead players, money methods, diminishing returns.

## 8. Carrying, stashes and making things

- **BUILT:** 2 slots, one item each, no stacking. Press the number to select; again to eat or drink, or to go back to fists.
- **BUILT:** one leaf stash (3 things) and one chest (12) per survivor. Anyone can take from them, even while the owner sleeps.
- **BUILT:** crafting by B wheel, ground blueprints and the table menu. See [materials-and-recipes.md](materials-and-recipes.md).
- **PLANNED:** more slots, at most five: 2 at the start, two from levels, one from a worn leather bag.

## 9. Fighting, stealing, talking

- **BUILT:** strike, guard and step, see [combat.md](combat.md). At 0 health in a fight you are down, not dead: others can rob (E), revive (C), finish you (X) or tie you up (E with rope).
- **BUILT:** G gives your selected item to the nearest survivor. Text chat bubbles that only nearby people see.
- **BUILT:** your own map (M) and signs, drawn by hand with a dipped pen.
- **BUILT, awaiting playtest:** your own flag: a cloth you draw on, cut into a shape with snips and can seal with resin.
- **BUILT:** rattle alarms, snares and bridges.
- **BEING BUILT:** seeing sounds on screen (ripples and edge marks; PR 45), then friendly play in parts. [Plan](https://claude.ai/artifact/GviLXioh4sjiNZRmZwZvHo).

## 10. Skills

- **BUILT:** Fishing levels 1 to 4 and the skill window on K (which still shows all eight skills).
- **PLANNED:** eight skills in five build prompts that Biscu starts one at a time. All eight in the game from the start, every level a small win. [Plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX). It replaces the table in [skills-design.md](skills-design.md).

## 11. Other work

| Work | State | Plan |
|---|---|---|
| Animals: chicken, crab, then boar, then parrot and monkey | chicken and crab **BUILT**, rest **PLANNED** | [animals](https://claude.ai/artifact/9r7Tarqu2dNLjzaZdJ5TjL) |
| Sector 1 plants and tall grass to hide in | **BEING BUILT** (PR 44 is round 1). Fixed hiding places are on hold | [atmosphere](https://claude.ai/artifact/PySA1fq2guD1rPRjWT6g4i) |
| Bots, for testing and for filling the island; 4 on the online server at first | **BEING BUILT** | [bots](https://claude.ai/artifact/QsXjHGd6iKGUkmTratye11) |
| Night: sunrise 10, day 60, sunset 10, night 20 real minutes | **PLANNED** | [night](https://claude.ai/artifact/39x6af55nYknj2cG9HoNPM) |
| Weapons, shields and armour | **PLANNED**, a proposal, not approved | [combat items](https://claude.ai/artifact/QD5voMW3FmHYtkhHqLd78b) |
| More items | **PLANNED**, Biscu is still reviewing | [items](https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt) |
| Sound recordings | parked by Biscu | |
| Walkable mountains and bases on heights | liked, design not approved | [heights](https://claude.ai/artifact/4QszNvhyPnZF2ntGWQ6xSX) |
| The first 10 minutes | proposed | [first ten minutes](https://claude.ai/artifact/1hZNsd8sZd86eNrEoAZVjc) |

## 12. Controls (PC)

| Key | Action |
|---|---|
| WASD or arrows | Move |
| E | Interact: pick up, add to a blueprint, open the table, cook or feed a fire, coconut, berries, wreck, bag, drink, fish, stash, rob a downed survivor, tie with rope. Point with the mouse to take exactly that one |
| 1, 2 (more with more slots) | Select a slot; again to eat or drink, or to deselect |
| R, Q, G | Store, drop, give the selected item |
| B | The wheel; mouse wheel changes group; left click places, right click or Esc cancels |
| X | Break a build, remove your blueprint, take down an alarm or snare, finish a downed survivor |
| C | Revive a downed survivor, or cut a tied one loose |
| Left mouse or F | Strike; hold about 0.75 s for a heavy. Also chops trees |
| Right mouse or V, Space | Guard, step |
| Enter, K, M | Talk, skills, your own map |
| H (hold), Esc | Help, close or menu |
| F1 | Player or admin mode and the debug menu (host and admins) |
| T, Shift+T, P, O, J, Shift+J, - and =, mouse wheel | Admin mode only: time speed, +10 points, 0 points, jump between beaches, zoom out and click to teleport |

**F1 menu:** works for the host, offline practice and island admins; the game starts in player mode. Tabs: **Player** (endless points, can't be hurt, no hunger, no thirst, walk through things; walking speed and slot sliders; fill or empty bars; points; give), **Items** (any item with search, free building, remove the closest build), **World** (time speed, pause, time of day, prices A or B, refill or empty spots, a test survivor, tree tools, spawn or bring animals, info on screen, reset the island), **Places** (teleport, map, beaches). Cheats never survive a restart.

**Menu:** Play (online server), Practice offline, and under testing: Action points or Real time, refill time, island (small, big, Sector 1), Host, or join by address. Up to 8 players.

## 13. Art and sound

- **DECIDED:** ChatGPT makes the final art later. Claude draws the art for the alpha when Biscu asks (asked on 23 and 24 December; the latter for all tools, items and animations). Claude does the programming. Art rules: `art-handoff.md`, `pixel-art-production-plan.md`.
- **DECIDED:** muted-to-tropical pixel art seen from above. The character should not be cute.
- There is no sound yet.

## 14. Tech and working rules

- Godot 4.8 (Compatibility renderer), GDScript. The host decides everything. Protocol 28, save version 2.
- All numbers are in `scripts/tune.gd`. `python tools/check.py` prints PASS or FAIL.
- How work is done: [working-rules.md](working-rules.md).

## 15. Open questions

- How does a world end?
- Approve, change or drop the pillars.
- A new name gets fresh action points.
- The name of the game.
