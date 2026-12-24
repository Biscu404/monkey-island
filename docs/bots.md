# Island bots

A bot is a computer-controlled survivor run by the server. Bots are **off by default** and run on the small
test island and on Sector 1.

## Turning them on
- **F1 menu** (admin mode, the World tab): Bots 0, 4, 10, 20, 30 or 50, for the host, on either of those islands.
  "Bot reasons" steps through the bots and shows the chosen one's panel and route.
- **Command line:** `--bots N` (with `--island small` or `--island sector1`). An online server ignores bots unless it was started with this,
  and then allows 4 at most.

Bots carry a small robot mark beside their name.

## How the brain works
Code: `scripts/bots/`. A bot is an ordinary survivor in `S.players` with `bot = true` and a negative peer id. It acts
only through what a player's keys reach (`_on_cmd`, `_on_build`, `_on_chat`, the walking direction and the aim), so it
follows every player rule: action points, timed actions, reach, stamina, two slots and permadeath. It uses no
connection, is sent no messages, and is not written to the save. A dead bot washes up again after the normal wait
with no memories.

| File | What it does |
|---|---|
| `bots.gd` | The manager: creating and removing, taking turns to think, respawn, hooks for what happens to them |
| `bot.gd` | One bot's hands and feet: walking, slots, eating, drinking, cracking, fighting |
| `brain.gd` | Scores the goals and picks one |
| `senses.gd` | What it can see |
| `memory.gd` | Places and people, fading with time |
| `route.gd` | The 32-unit walk grid and A* |
| `menu.gd`, `panel.gd` | The F1 buttons, the reason panel and the name mark |

**Senses.** Sight reaches `BOT_SIGHT`. Somebody under the leaf roof is only seen close up, as for a player. A bot sees
the slot somebody holds (everyone does) but never their other slot, and never what is in a stash. It hears chopping,
breaking, alarms and fighting as far as the game already carries them.

**Memory.** Places (water, palms, berries, the wreck, stones, danger) with when they were seen. One record per person:
trust, fear and grudge from -100 to 100. Other bots are people too. Being hit, downed, robbed, given something or
revived changes the record. Everything fades; a second gift counts for less.

**Goals.** Drink, eat, find food, crack a coconut, explore, rest, flee, fight back, take food from somebody, help a
downed friend. Each is scored 0 to 1 by multiplying its considerations. The current goal gets a small bonus, and one
of those within 5% of the best is chosen at random. Being attacked interrupts at once, after the bot's reaction time.

**Personality.** Greed, courage, kindness, grudge-holding, curiosity and skill, from a seed. Skill sets reaction time
(0.8 to 0.25 s), aim error and fumbled choices. Never health or damage.

**Speech.** A short line only when its mood changes, at most one every 20 s.

**Routes.** A grid over the island (on Sector 1, inside the line only; see below). A cell is solid if its middle cannot be stood on or a trunk or wall comes
near any part of it. The cells round a change are looked at again when a wall or bridge changes or a tree is cut or
grows back. A bot that gets nowhere for 2 s plans again, then gives that goal up for a while. A place with no way to it
is given up at once.

**Thinking time.** 3 times a second with a player within 1500 units, otherwise once. Bots take turns; all of them
together may use `BOT_BUDGET_MS` (1 ms) per step and the rest wait.

## Numbers you can tune (`scripts/tune.gd`)
| Name | Value | Meaning |
|---|---|---|
| `BOT_CHOICES` | 0, 4, 10, 20, 30, 50 | the F1 buttons |
| `BOT_SERVER_MAX` | 4 | the most an online server allows |
| `BOT_NAMES` | list | names, numbered when they run out |
| `BOT_SEED` | 20261224 | personalities come from this |
| `BOT_SIGHT` | 600 | how far a bot sees |
| `BOT_NEAR` | 1500 | a player this close means faster thinking |
| `BOT_THINK_NEAR`, `BOT_THINK_FAR` | 3, 1 | thoughts a second |
| `BOT_BUDGET_MS` | 1.0 | thinking time for all bots per step |
| `BOT_CELL` | 32 | route grid cell |
| `BOT_REACT` | 0.8 to 0.25 | reaction seconds, unskilled to skilled |
| `BOT_MISTAKE` | 0.35 | how often an unskilled bot fumbles (scaled by 0.3 for goal choice) |
| `BOT_AIM_ERROR` | 0.5 | radians of aim error at no skill |
| `BOT_STUCK_SECS`, `BOT_STUCK_MOVE` | 2, 24 | when a bot counts as not getting anywhere |
| `BOT_GIVE_UP` | 20 | seconds a failed place is left alone |
| `BOT_GOAL_BONUS` | 0.08 | stickiness of the current goal |
| `BOT_NEAR_BEST` | 0.05 | random choice within this share of the best |
| `BOT_SPEECH_GAP` | 20 | seconds between lines |
| `BOT_TRUST_HALF`, `BOT_FEAR_HALF`, `BOT_GRUDGE_HALF`, `BOT_PLACE_HALF` | 48, 6, 24, 12 | world hours to fade by half |
| `BOT_GIFT_TRUST`, `BOT_HIT_TRUST`, `BOT_HIT_FEAR`, `BOT_HIT_GRUDGE`, `BOT_ROB_TRUST`, `BOT_ROB_GRUDGE`, `BOT_REVIVE_TRUST` | 25, -25, 20, 22, -30, 30, 40 | what events do to a record |

The goal scores themselves are in `brain.gd` (`decide`).

## Not in this version
Crafting beyond cracking coconuts, building, fishing, stealing from stashes, trading, alliances, gossip, filling the
island automatically, the whole big island. Bots never give things away.

## Five-stage results
The small test island, three seeds at each stage, three game days each (72 minutes of game time, run headless as
fast as the PC allows in 1/60 s steps). Every run used `--near`, so every bot thinks 3 times a second as it would
with a player close by. **The timings are not clean:** other Godot builds and tests were running on the PC, so read
the worst steps especially as upper bounds. The full runner is `tools/bot_stages.gd`.

### The five stages side by side
| | 4 bots | 10 bots | 20 bots | 30 bots | 50 bots |
|---|---|---|---|---|---|
| Average step (ms) | 0.5 | 1.1 | 2.0 | 3.0 | 4.8 |
| Slowest 1% of steps (ms) | 1.3 | 2.5 | 3.6 | 4.3 | 6.4 |
| Worst step (ms) | 34 to 660 | 13 to 70 | 20 to 62 | 18 to 21 | 19 to 51 |
| Thinking per step (ms) | 0.06 | 0.21 | 0.52 | 0.92 | 1.47 |
| Times a bot waited to think | 2 | 78 | 769 | 4,821 | 390,205 |
| Longest wait (s) | 0.02 | 0.03 | 0.10 | 0.25 | 0.80 |
| Memory (MB) | 107 | 107 | 109 | 110 | 114 |
| Island update to a player, average (KB) | 2.4 | 4.4 | 8.4 | 11.4 | 18.0 |
| Island update, largest (KB) | 3 | 7 | 13 | 18 | 29 |
| Bots that never died (3 seeds) | 12 of 12 | 15 of 30 | 3 of 60 | 1 of 90 | 0 of 150 |
| Deaths per run | 0 | 5 to 6 | 30 to 34 | 55 to 58 | 106 to 110 |
| Average hunger | 66 | 64 | 61 | 61 | 59 |
| Average thirst | 77 | 35 | 21 | 19 | 17 |
| Times stuck (longest, s) | 0 (0.3) | 0 (2.2) | 1 (4.0) | 2 (4.0) | 3 (4.0) |
| Script errors | 0 | 0 | 0 | 0 | 0 |

### 4 bots
**Speed.** Average step 0.51 ms, slowest 1% 1.26 ms, worst 34 to 660 ms. Thinking 0.06 ms a step, 2 waits (longest 0.02 s). Memory 107 MB. Island update 2.4 KB on average, 3 KB at most.

**Life.** 12 of 12 never died. 0 deaths over the three runs. Average hunger 66, thirst 77. Time per goal: explore 71.4%, rest 17.3%, find food 6.1%, drink 3.3%, eat 1.2%, crack 0.6%.

**World** (averages of the three seeds).

| | Start | End of day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Food on the island / what the supply aims for | 120 / 238 | 215 / 238 | 230 / 238 | 214 / 238 |
| Food spots stripped bare (of 6) | 0.0 | 0.3 | 0.0 | 0.3 |
| Water places dry (of 2) | 0.0 | 0.0 | 0.3 | 0.0 |
| Food left in the wreck | 19 | 12 | 8 | 6 |
| Branch ready | 47 | 47 | 47 | 47 |
| Clay ready | 12 | 12 | 12 | 12 |
| Dry grass ready | 16 | 16 | 16 | 16 |
| Flint ready | 7 | 7 | 7 | 7 |
| Moss ready | 17 | 17 | 17 | 17 |
| Palm leaf ready | 16 | 16 | 16 | 16 |
| Stone ready | 16 | 15 | 16 | 16 |
| Vine ready | 18 | 18 | 18 | 18 |
| Things lying on the ground | 3 | 38 | 65 | 90 |

**People.** Over the three runs: 0 blows landed, 0 knocked down, 0 robberies, 0 gifts, 0 revivals. At the end nobody had strong trust, distrust or a grudge. Others within reach of a bot: 0.06 on average, 1.5 at the busiest.

**Trouble.** Stuck 0 times, longest 0.3 s. No script errors.

Three strangest things: (1) Nobody met anybody: no blows, gifts or changes of trust in nine game days. (2) Most of the time goes to `explore` because `curious`, with nothing pressing. (3) One worst step of 660 ms in one seed only, most likely the other programs on the PC.

### 10 bots
**Speed.** Average step 1.13 ms, slowest 1% 2.49 ms, worst 13 to 70 ms. Thinking 0.21 ms a step, 78 waits (longest 0.03 s). Memory 107 MB. Island update 4.4 KB on average, 7 KB at most.

**Life.** 15 of 30 never died. 16 deaths over the three runs, all from hunger and thirst. Average hunger 64, thirst 35. Time per goal: explore 71.7%, rest 15.0%, find food 6.4%, drink 5.0%, eat 1.2%, crack 0.8%.

**World** (averages of the three seeds).

| | Start | End of day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Food on the island / what the supply aims for | 120 / 594 | 520 / 594 | 539 / 594 | 540 / 594 |
| Food spots stripped bare (of 6) | 0.0 | 0.3 | 0.0 | 0.0 |
| Water places dry (of 2) | 0.0 | 1.3 | 1.7 | 1.7 |
| Food left in the wreck | 19 | 1 | 0 | 0 |
| Branch ready | 61 | 61 | 61 | 61 |
| Clay ready | 12 | 12 | 12 | 12 |
| Dry grass ready | 20 | 20 | 20 | 20 |
| Flint ready | 8 | 8 | 8 | 8 |
| Moss ready | 19 | 19 | 19 | 19 |
| Palm leaf ready | 18 | 18 | 18 | 18 |
| Stone ready | 18 | 16 | 18 | 17 |
| Vine ready | 20 | 20 | 20 | 20 |
| Things lying on the ground | 3 | 88 | 169 | 245 |

**People.** Over the three runs: 0 blows landed, 0 knocked down, 0 robberies, 0 gifts, 0 revivals. At the end nobody had strong trust, distrust or a grudge. Others within reach of a bot: 0.53 on average, 4.7 at the busiest.

**Trouble.** Stuck 0 times, longest 2.2 s. No script errors.

Three strangest things: (1) Deaths start here although food is plentiful: thirst sits at about 35. (2) One or both water places are dry by the end of day 1. (3) The wreck is emptied on day 1 or 2 and never refills.

### 20 bots
**Speed.** Average step 2.03 ms, slowest 1% 3.63 ms, worst 20 to 62 ms. Thinking 0.52 ms a step, 769 waits (longest 0.10 s). Memory 109 MB. Island update 8.4 KB on average, 13 KB at most.

**Life.** 3 of 60 never died. 97 deaths over the three runs, all from hunger and thirst. Average hunger 61, thirst 21. Time per goal: explore 75.8%, rest 11.5%, find food 6.3%, drink 4.2%, eat 1.2%, crack 1.0%.

**World** (averages of the three seeds).

| | Start | End of day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Food on the island / what the supply aims for | 120 / 1188 | 668 / 1109 | 797 / 1129 | 849 / 1069 |
| Food spots stripped bare (of 6) | 0.0 | 0.7 | 0.0 | 0.0 |
| Water places dry (of 2) | 0.0 | 1.3 | 1.3 | 1.3 |
| Food left in the wreck | 19 | 0 | 0 | 0 |
| Branch ready | 61 | 61 | 61 | 61 |
| Clay ready | 12 | 12 | 12 | 12 |
| Dry grass ready | 20 | 20 | 20 | 20 |
| Flint ready | 8 | 8 | 8 | 8 |
| Moss ready | 19 | 19 | 19 | 19 |
| Palm leaf ready | 18 | 18 | 18 | 18 |
| Stone ready | 18 | 14 | 15 | 17 |
| Vine ready | 20 | 20 | 20 | 20 |
| Things lying on the ground | 3 | 223 | 391 | 543 |

**People.** Over the three runs: 0 blows landed, 0 knocked down, 0 robberies, 0 gifts, 0 revivals. At the end nobody had strong trust, distrust or a grudge. Others within reach of a bot: 0.90 on average, 4.8 at the busiest.

**Trouble.** Stuck 1 times, longest 4.0 s. No script errors. The bots' own reasons when stuck: `117s Taro: at (1723.0, 2438.0) while: curious (4%)`.

Three strangest things: (1) About as many deaths as there are bot places, every run, with hundreds of food points still on the island. (2) Over 500 pieces of litter (husks, shells, halves) are lying about by day 3. (3) Still no fights: they die of thirst next to each other without turning on each other.

### 30 bots
**Speed.** Average step 2.96 ms, slowest 1% 4.32 ms, worst 18 to 21 ms. Thinking 0.92 ms a step, 4,821 waits (longest 0.25 s). Memory 110 MB. Island update 11.4 KB on average, 18 KB at most.

**Life.** 1 of 90 never died. 171 deaths over the three runs, all from hunger and thirst. Average hunger 61, thirst 19. Time per goal: explore 77.0%, rest 10.0%, find food 6.3%, drink 4.0%, crack 1.3%, eat 1.2%.

**World** (averages of the three seeds).

| | Start | End of day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Food on the island / what the supply aims for | 120 / 1782 | 795 / 1604 | 864 / 1723 | 856 / 1703 |
| Food spots stripped bare (of 6) | 0.0 | 0.0 | 0.0 | 0.0 |
| Water places dry (of 2) | 0.0 | 2.0 | 2.0 | 2.0 |
| Food left in the wreck | 19 | 0 | 0 | 0 |
| Branch ready | 61 | 61 | 61 | 61 |
| Clay ready | 12 | 12 | 12 | 12 |
| Dry grass ready | 20 | 20 | 20 | 20 |
| Flint ready | 8 | 8 | 8 | 8 |
| Moss ready | 19 | 19 | 19 | 19 |
| Palm leaf ready | 18 | 18 | 18 | 18 |
| Stone ready | 18 | 8 | 15 | 15 |
| Vine ready | 20 | 20 | 20 | 20 |
| Things lying on the ground | 3 | 314 | 550 | 780 |

**People.** Over the three runs: 0 blows landed, 0 knocked down, 0 robberies, 0 gifts, 0 revivals. At the end nobody had strong trust, distrust or a grudge. Others within reach of a bot: 1.19 on average, 5.1 at the busiest.

**Trouble.** Stuck 2 times, longest 4.0 s. No script errors. The bots' own reasons when stuck: `4022s Ollie: at (3564.0, 1799.0) while: curious (52%)`; `117s Taro: at (1723.0, 2438.0) while: curious (4%)`.

Three strangest things: (1) Stone ready to pick drops to under half on day 1, then recovers. (2) Over 750 things on the ground by day 3. (3) Island updates pass 11 KB, about 225 KB a second to each player at 20 updates a second.

### 50 bots
**Speed.** Average step 4.81 ms, slowest 1% 6.44 ms, worst 19 to 51 ms. Thinking 1.47 ms a step, 390,205 waits (longest 0.80 s). Memory 114 MB. Island update 18.0 KB on average, 29 KB at most.

**Life.** 0 of 150 never died. 322 deaths over the three runs, all from hunger and thirst. Average hunger 59, thirst 17. Time per goal: explore 77.0%, rest 8.7%, find food 6.6%, drink 3.9%, crack 1.7%, eat 1.3%, flee 0.2%, fight 0.2%, take food 0.1%.

**World** (averages of the three seeds).

| | Start | End of day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Food on the island / what the supply aims for | 120 / 2970 | 856 / 2594 | 848 / 2693 | 850 / 2772 |
| Food spots stripped bare (of 6) | 0.0 | 0.0 | 0.0 | 0.0 |
| Water places dry (of 2) | 0.0 | 2.0 | 2.0 | 2.0 |
| Food left in the wreck | 19 | 0 | 0 | 0 |
| Branch ready | 61 | 61 | 61 | 61 |
| Clay ready | 12 | 12 | 12 | 12 |
| Dry grass ready | 20 | 20 | 20 | 20 |
| Flint ready | 8 | 8 | 8 | 8 |
| Moss ready | 19 | 19 | 19 | 19 |
| Palm leaf ready | 18 | 18 | 18 | 18 |
| Stone ready | 18 | 0 | 13 | 14 |
| Vine ready | 20 | 20 | 20 | 20 |
| Things lying on the ground | 3 | 520 | 908 | 1308 |

**People.** Over the three runs: 251 blows landed, 2 knocked down, 0 robberies, 0 gifts, 2 revivals. At the end nobody had strong trust, distrust or a grudge. Others within reach of a bot: 1.23 on average, 7.3 at the busiest.

**Trouble.** Stuck 3 times, longest 4.0 s. No script errors. The bots' own reasons when stuck: `4022s Nono: at (3504.0, 980.0) while: curious (55%)`; `2704s Tess: at (1707.0, 2352.0) while: curious (56%)`; `3612s Cleo: at (1567.0, 2004.0) while: curious (43%)`.

Three strangest things: (1) Thinking is over its 1 ms budget, so each bot thinks about twice a second instead of three times. (2) The first blows appear (about 80 per run) but almost no one is knocked down. (3) Both pools were already dry by late morning of day 1 in the test window.

### In a normal game window
Five minutes each on screen 0 (GeForce GTX 1660 SUPER), which is five game hours on the test island.

| | 4 bots | 50 bots |
|---|---|---|
| Average frame (ms) | 4.6 | 17.1 |
| Slowest 1% of frames (ms) | 5.4 | 22.7 |
| Worst frame (ms) | 44 | 71 |
| Frames over 33 ms | 3 | 8 |
| Longest anyone was stuck (s) | 0.2 | 0.3 |

4 bots is smooth. 50 bots holds just under 60 frames a second. The bots walk their routes, pick berries with the
normal progress bar, carry coconuts and show readable reasons in the panel.

### Where does the world start to break?
Between 4 and 10 bots. At 4 everyone survives; at 10 about half the bot places have had a death within three days.

### What breaks first?
**Water.** The small island has one spring (5 portions) and one pool (6), each refilling over 6 game hours, and no lake
water. That is about 1,100 thirst a day, and a survivor uses about 200, so it carries about 5 people. Food grows
with the number of survivors (up to about 850 points lying ready here, well under the supply's aim
at 30 or more); water does not. Speed is not the first problem: 50 bots still fit in a 60 fps frame
on this PC. After water, the next limits are the island update size (about 18 KB at 50) and thinking time.

### What would I change?
1. Make water grow with the number of survivors, as food does, or give the small island drinkable lake water.
2. Then run the stages again, because thirst hides everything that would come later (crowding, theft, fights).
3. Clear ground litter after a while, which would also shrink the island update.
4. For more than about 30 bots, raise the thinking budget to 2 ms or make a single thought cheaper.

None of these are done: they change the game's balance, so they are Biscu's call.

### Notes
- Bots revive a starving friend with food or water in the selected slot, which the friendly play work (not part of
  this branch) requires.
- Fixed during the stages: a bot holding two coconuts could never free a slot for a stone and starved; thirsty bots
  wandered off looking for water they already knew was dry; time spent dead was counted as waiting to think.

## Sector 1
Sector 1 is about 35 times wider than the test island, so three things differ there:
- **Route grid.** Only land and water are worked out when bots are switched on. Trunks and walls are looked at
  along the routes bots actually take. Switching bots on still freezes the game for about 6 seconds.
- **Known places.** Bots are told where the food and water inside the line are, the lake shore nearest the start
  included. A sight of 600 units is too short to find places thousands of units apart.
- **Stones** are looked for in the decoration around the bot rather than in a list of the whole island.

### Results (seed 1, two game days, time speed 10, every bot thinking as if a player were near)

| Bots | Deaths | Never died | Sips of water left at day 0 / 1 / 2 | Average step | 99th percentile | Update size |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | 0 | 4 of 4 | 36 / 36 / 33 | 0.7 ms | 1.9 ms | 2.0 KB |
| 10 | 0 | 10 of 10 | 36 / 32 / 26 | 1.4 ms | 3.6 ms | 3.4 KB |
| 20 | 0 | 20 of 20 | 36 / 10 / 3 | 2.8 ms | 8.6 ms | 6.1 KB |
| 30 | 10 (hunger and thirst) | 20 of 30 | 36 / 1 / 2 | 4.3 ms | 18.3 ms | 8.9 KB |

- One seed, two days. The 50-bot run was stopped before it finished, so there is no Sector 1 figure for 50.
- **Water carries about 10 comfortably.** At 20 nobody died, but the water was nearly gone by the end of day 2, so a
  longer run is needed to know whether they last. At 30 it runs out.
- Food did not run short.
- Timings were taken while other work was running on the same PC, two runs at a time.
- **Open: single slow steps of 2 to 3 seconds** were seen in every run. The cause is not found yet. One guess is the
  route grid being relabelled after a bot gets stuck; a probe for that was stopped before it could tell.
- Not yet done on Sector 1: looking at the bots in a window, more seeds, and the full `tools\check.bat` since the
  Sector 1 change (the bot checks alone passed).

