# Monkey Island: the complete game document

Updated 22 December 2026. Working title: "Monkey Island" is someone else's trademark and must be renamed before any public release.

## How to read this

Every rule carries one of these labels.

| Label | Meaning |
|---|---|
| **BUILT** | In the game on the `main` branch |
| **NOT MERGED** | Built, but only in a draft pull request. It is in the test .exe, not on `main` |
| **DECIDED** | Biscu said so, but it is not built |
| **PROPOSED** | A plan waiting for Biscu's decision. Not a rule |
| **OPEN** | No answer yet |

"Test dial" means a number picked to get started, to be tuned by playing.

## 1. The game in one paragraph

A plane has crashed and survivors wash up on one island with too little food and water for everyone. The island keeps running while players are away. You move live in 2D seen from above, gather and hoard, talk to people near you, and help, trade with, steal from or fight the others. Alliances should be strong but not take over. Biscu wants the game to start simple, stay playable, and grow one tested piece at a time, later in themed updates (for example an alliance update).

## 2. Where the build stands

- **Played through:** `D:\Monkey Island\build\MonkeyIsland.exe` on Biscu's PC. It holds everything below, including the unmerged work. `MonkeyIsland-win.zip` is an old build: do not send it to friends.
- **On `main`:** the full-size island with temporary art (PRs 14, 15), action points (PR 16), and everything before them.
- **Draft, not merged, waiting for Biscu's test:**
  - PR 18: a small test island made from the same pieces as the big one. It also holds item slot selection (PR 19).
  - PR 20 (on top of PR 18): first materials and the first things to build.
- **Online server:** not updated since 16 December, by decision. It runs an old version, so **Play** turns newer copies away. Testing is done with **Host** or **Practice offline**.

## 3. Pillars (PROPOSED since 14 December)

1. **Too little to share.** Food and water never quite cover everyone.
2. **People are the content.** Alliances, trades, theft and betrayal make the stories.
3. **Time is exposure.** Actions take visible time and can be interrupted.
4. **The island lives without you.** You come back to news.
5. **Knowledge spreads hand to hand.** Skills are discovered, taught or kept secret.

The game is not a text RPG, not cute, and not won by spending money.

## 4. The island

### 4.1 Big island
- **BUILT:** the layout follows Biscu's Reef Gulf level design (`maps/map-reef-gulf.png`, a 16 by 13 grid). Older drawn maps are drafts.
- **BUILT:** walking speed 130 units a second. Walking across along the test route takes 12 minutes. **DECIDED:** Biscu approved this size ("feels right"). It feels a bit empty, which is expected until there is more to do.
- **BUILT:** forests with giant trees and a closed leaf roof, palms on beaches, rivers, lake, mountains and volcano (they block), fords and natural bridges, 8 beach spawns, 5 coconut groves, the cockpit wreck, one spring and one fishing spot. Ridges, volcano, rocks and bridges are placeholder art.
- **DECIDED:** the drawn paths are only for testing. The real game has none, and players find their way by landmarks.
- **BUILT (test only):** the host and admins can zoom out with M and the mouse wheel, click to teleport, and jump between spawns with J. This is not a player feature.

### 4.2 Small test island
- **NOT MERGED (PR 18):** about 30 seconds across, with one of every kind of object near the spawn. New things are tried here first, then checked once on the big island.
- **NOT MERGED (PR 18):** objects are defined once and placed by area rules, so both islands are generated from the same pieces.

### 4.3 Planned
- **DECIDED:** every resource comes in several patches of different size and richness. Water, plane sections along a crash trail, a pirate ship wreck and a reef are in the plan.
- **DECIDED:** a bamboo region (tropical Asian feel), a desert area later, sulphur between the volcano and the mountains.
- **OPEN:** shared landmarks such as the wreck may refill or be protected from taking apart. Biscu has two ideas and will decide later.

## 5. Survival and time

- **BUILT:** hunger empties in one world day, thirst in half a day. Health drops 200 a day for each empty bar and heals 100 a day when both bars are above 30. Starving kills. All test dials.
- **BUILT:** every survival timer runs on world time. A new island starts at x60 (a day is 24 real minutes). Admins change it with T and Shift+T (x1, x10, x60, x600).
- **BUILT:** when you quit, your survivor sleeps where you left them. Sleepers cannot be hit and their hunger does not move. The island saves itself.
- **DECIDED, not built:** sleepers get hungry slowly (today they do not get hungry at all).
- **DECIDED:** sleeping bodies can never be hurt. Camps and loot can be raided while the owner is away.

### 5.1 Death
- **BUILT:** death is permanent. You drop what you carry, wait 2 real minutes, then start a new survivor at a random beach spawn with 25% of your old skill XP.
- **BUILT:** action points survive death, with at least 10.
- **Check:** the game tells everyone when someone dies. A 16 December note said no death or theft notices by default, maybe as a skill perk.

## 6. Action points and pace

The idea came from Tank Turn Tactics (spending a limited number of actions), sped up so there is enough to do on a big map, without offline players falling behind.

- **BUILT:** whoever hosts picks **Action points** or **Real time**, and a refill every 6, 12 or 24 hours. Testing starts at 6 hours.
- **BUILT:** a new player starts with 40 points and gets 5 at each refill, also while asleep or while the island is closed. There is no cap on saving.
- **BUILT:** fishing costs 1 point per finished cast. **NOT MERGED:** placing a build costs points (campfire 2, leaf stash 1, leaf wall 1).
- **DECIDED:** walking, talking, eating, picking up and defending are free. Fishing, building, crafting and tree cutting cost points, set one by one.
- **DECIDED:** nothing between players costs points. Attacking is free and never locked. This was read to include robbing, finishing off and raiding camps, so raids are limited by time, noise and tool wear.
- **DECIDED:** a full day away should bank about 30 minutes of play. Skills, levels and some items add extra points.
- **Known gap:** points belong to the player name, so a new name gets a fresh 40. Close this before friends play for real.
- **OPEN:** whether extra points come mostly from camps or also from skills; the cost of each action.

## 7. Keeping the leaders from running away (anti-snowball)

**DECIDED:** the first version has five systems, added one at a time. None is built.

| System | What it does | Still open |
|---|---|---|
| Raidable point camps | Camp builds add points at each refill and can be broken or robbed. No protection while the owner sleeps or is away: your defence is walls and hiding the base | How much they give; can the wrong tool slowly break a strong wall |
| Rest bonus | Time away still earns you something | Size |
| Newcomers in older worlds | They start with more points | How many more |
| Upkeep | What you own costs some materials and a bit of time, without making people give up on building | Numbers and wear speed |
| Bully penalty | A much stronger player gets almost nothing for beating a newcomer. The weaker one gets a small, hard-limited edge, judged on level and armour | All numbers, to come from fight bots and friends |

- **DECIDED:** walls come in material tiers that need better tools to break, so strong protection is earned.
- **DECIDED:** camps and raids learn from Unturned and Rust without copying them.
- **DECIDED:** out: a jury of dead players, money or economy methods, and diminishing returns on point bonuses.
- **DECIDED, later update:** bounties.

## 8. Carrying and items

- **NOT MERGED (PR 19):** press 1 or 2 to select a slot (it grows and gets a bright border), press it again to eat or drink. Fighting, giving, dropping and storing use the selected item.
- **BUILT:** 2 slots, one item each, no stacking.
- **DECIDED, not built:** players can earn more slots, from gear and skills, up to 4 or 5 in total. This replaces the earlier "exactly 2" rule.
- **BUILT:** items are coconut, canned beans, water bottle, raw fish, big fish, and two test weapons (stick and rock). Coconuts keep 3 days and fish 1 day.

## 9. Materials and building

Scarcity lives in **food**. Other materials are neither plentiful nor scarce (**DECIDED**). Biscu gave Claude control of the material list and then trimmed it.

### 9.1 Built so far (NOT MERGED, PR 20)
- **Materials:** branches, stones, palm leaves, vines, moss, dry grass. Picking one up takes 2 to 4 seconds, is free and fills one slot. A picked spot returns after half a game day, and more spots appear with more players awake.
- **Building:** press B, choose, place an outline; anyone can bring materials and nobody can take them back.

| Build | Needs | Points | Does |
|---|---|---|---|
| Campfire | 2 branches, 2 stones, 1 dry grass | 2 | Light, cooks fish. Burns a branch every 6 game hours; relight with dry grass |
| Leaf stash | 2 palm leaves | 1 | Holds items. Anyone can rob it |
| Leaf wall | 2 branches, 1 vine, 1 moss, 1 palm leaf | 1 | A weak wall that blocks walking |

- A raw fish now feeds 70% of a cooked one. Campfires and walls can be broken with X: 8 seconds, loud, half the materials drop.
- Every material and build is its own image file, listed in `docs/art-list.md` (only on the PR 20 branch so far), for the artist.

### 9.2 Decided, not built
- Fibre is **made** from vines and palm leaves, not found.
- Wood comes in grades: branches, logs, planks, and hidden hard-to-get **ironwood** as the top one. Better things need better wood.
- Giant trees **can** be felled; tall trees need two players, small young ones need one. The canopy opens where one falls.
- Finished builds can be broken slowly and loudly. On an unfinished one, anyone can add and nobody can take.
- Each area has its own premium material (for example obsidian at the top of the volcano). Bamboo is an early alternative with its own later recipes.
- Liked for later: clay, flint, salt, charcoal, resin, rope, leather, bones, hide, feathers, fat, shells, claws, tusks, scrap metal, cloth, wiring, glass, rubber, fuel, parachute silk, electronics, bricks, glue, iron ore, sailcloth. Rejected: bark and seat foam. Coral is parked.
- A pirate flintlock as a find on the ship; a makeshift gun later.

### 9.3 Proposed or open
- Taking almost everything apart for materials, as in Dysmantle: better tools break tougher things and give more. Proposed: bare hands, stone and metal tool grades, a point cost, built things give back half, natural things regrow. Biscu has not confirmed it.
- Whether the flintlock is a rare one-shot find.
- Materials design page: https://claude.ai/artifact/DrFrM4aPUyiVxvkTVKVb9g (older than the trimmed list).

## 10. Food and water

- **BUILT:** food and water are made for **awake** players: players x daily need x 0.85. Food grows on palms, water refills the spring. The wreck holds 8 cans and 8 bottles once.
- **BUILT:** fish never run out. This may remove scarcity and needs testing.
- **DECIDED:** one supply formula counts all food. Seasons: plenty at the start (about 120%), normal (about 80%), short announced harsh bursts (about 60%). Springs keep flowing, the waterfall pool refills with rain, seawater is not drinkable, containers differ by number of sips.
- **Missing on the big island:** working food and water spots. Today there is only one spring, about 6 minutes from Crash Beach. This is build step 3.
- **PROPOSED:** a simulation for 5 to 30 players is ready. It finds that at normal time speed nobody can go hungry today. It suggests food that grows with the number of survivors, at 90% of what they burn (instead of the 80% normal level above), and warns that players who are mostly away take most of the hunger. Four decisions are waiting. https://claude.ai/artifact/WXtCif1SixdobYCW9Tvwf4

## 11. Fighting, stealing and talking

- **BUILT:** strike, guard and step. Left mouse or F strikes (hold for a heavy hit), right mouse or V guards, Space steps. Guard beats strike, heavy beats guard, step beats heavy. Back hits ignore guard. Stamina shrinks when hungry or thirsty.
- **BUILT:** at 0 health in a fight you are down, not dead, for 90 seconds. Others can rob (E), revive (C) or finish you (X). A revived player is safe from that attacker for 10 minutes.
- **BUILT:** stashes can always be robbed, even while the owner sleeps. G gives your selected item to the nearest survivor.
- **BUILT:** text chat bubbles that only nearby players see. No voice.
- **Waiting:** combat has not had a friend playtest.

## 12. Skills

- **DESIGNED:** 8 skills (Fishing, Gathering, Scavenging, Hunting, Fighting, Medicine, Sneaking, Endurance), levels 0 to 20, cost 50 + 25 x level, big milestones at 5, 10, 15, 20 and perks at 3, 7, 12, 17. Learning by doing, watching and teaching; unused skills fade. Full table: https://claude.ai/artifact/QW46fbpNc4DQEPUefjFZuT
- **BUILT:** Fishing levels 1 to 4 and the skill window on K.
- **DECIDED, not built:** sneak mode for everyone (hold Ctrl: see-through, slow, hidden under trees unless someone is close). No unbuilt skill should be shown to players (the K window still lists them all).

## 13. Plans waiting for Biscu's decision

Nothing in this section is a rule or built.

### 13.1 Animals
Biscu **likes the idea of animals** because they make the island feel alive. The plan itself is **PROPOSED**: first crabs, parrots (they cry out when someone runs close) and wild boar (a team hunt giving hide, tusks, bones and fat); later turtle, monkey, shark, eagle and bear. Animals only knock you down, never hurt sleepers or camps, and meat comes out of the food supply. https://claude.ai/artifact/NfU4vfieJV7JoFFUsLDYf2

### 13.2 Mountains and heights
Biscu **wants** to walk on mountains and the volcano except certain parts, and to make bases on different heights in the first 10 minutes. The design is **PROPOSED**: flat height steps 0 to 3, cliffs block, ramps lead up, no jumping, at least two ways up each hill, no damage bonus for high ground, and a test hill on the small island first. https://claude.ai/artifact/4QszNvhyPnZF2ntGWQ6xSX

### 13.3 The first 10 minutes
**PROPOSED:** no tutorial; short prompts and three small goals (drink, make a fire, make a hiding place); first-time players wash up on Crash Beach with a rock pool there. https://claude.ai/artifact/1hZNsd8sZd86eNrEoAZVjc

## 14. Build order

Each step has its own prompt, which Biscu approves first, and then Biscu plays it.

| Step | What | State |
|---|---|---|
| 1 | Action points, with real time as a setting | BUILT (PR 16), waiting for Biscu's verdict |
| 2 | Wood, stone, fronds: gather and regrow; campfire and leaf stash | NOT MERGED (PR 20), waiting for Biscu's test |
| 3 | Working food and water spots on the big map | **Next** |
| 4 | Tools and taking things apart: crafting table, tool grades, planks | Later |
| 5 | Camps: shelter or bed give points, first log walls, raiding | Later |
| 6 | Rest bonus and newcomer head start | Later |
| 7 | Upkeep, stronger walls, metal, extra carry slots | Later |
| 8 | Fight-only bots for numbers, then the bully penalty | Later |
| After | Bounties, an alliance update | Later updates |

Also built on the way: the small test island (PR 18) and item slot selection (PR 19).

## 15. Controls (PC, in the current test .exe)

| Key | Action |
|---|---|
| WASD or arrows | Move |
| E | Interact: pick up, add to an outline, cook or feed a fire, coconut, wreck, spring, stash, fish |
| 1, 2 | Select a slot; press again to eat or drink |
| R, Q, G | Store, drop, give the selected item |
| B, X | Build; break a build or remove your own empty outline |
| Left mouse or F, right mouse or V, Space | Strike, guard, step |
| E, C, X | Next to a downed survivor: rob, revive, finish |
| Enter | Talk |
| K, H, Esc | Skills, help, menu |
| T, Shift+T, M, J, P, O | Test keys for host and admins: time speed, zoom map, jump spawns, +10 points, 0 points |

## 16. Art, look and sound

- **Who:** since 22 December, ChatGPT makes the art and Claude does the programming. Art rules: `art-handoff.md` and `pixel-art-production-plan.md`.
- **DECIDED:** muted-to-tropical pixel art seen from above, alive and harmonious, neither washed out nor neon. Giant trees with a solid leaf roof that fades in a circle around you. A survivor is 26 art pixels tall in the scale plan. The character should not be cute.
- **BUILT:** temporary art. **Not built:** sound.

## 17. Tech and working rules

- Godot 4.8 (Compatibility renderer), GDScript. The server decides everything; clients send input. Up to 8 players today (a setting); the game should not be sized around a handful of friends.
- Repository: https://github.com/Biscu404/monkey-island. All numbers are in `scripts/tune.gd`. `python tools/check.py` prints PASS or FAIL and every code change must show PASS.
- The server is Oracle Always Free; see `server/README.md`. No redeploy until the big island with resources is playable, and Biscu says when.
- Discuss, agree the prompt, build, then Biscu plays it. Always update the existing .exe, never make a new one with another name.

## 18. Known gaps and open questions

- Nothing to do for long and no reason to need others (16 December review); materials, food spots and camps are meant to fix this.
- A new name gets fresh action points.
- How does a world end? Should hunger run while the server is off?
- Approve, change or drop the pillars.
- Food spots: should the south come first, should emptied spots regrow slower, should foods feel different?
- Should agents update `docs/` after every change?
- The name.

## 19. Where to find things

- Roadmap: https://claude.ai/artifact/3Crne8bpiE4e3Lo4u2AouK
- Skills: https://claude.ai/artifact/QW46fbpNc4DQEPUefjFZuT
- Island plan page: https://claude.ai/artifact/PpfGbh6xtTcFHKPM348NLU
- Playbook: https://claude.ai/artifact/NLSS6FgpJ6Ez3nWwiVfFLN
- Repo docs: `README.md` in this folder is the index.
