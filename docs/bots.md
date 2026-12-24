# Island bots

A bot is a computer-controlled survivor run by the server. Bots are **off by default** and only run on the small
test island.

## Turning them on
- **F1 menu** (admin mode, the World tab): Bots 0, 4, 10, 20, 30 or 50, for the host of a test island only.
  "Bot reasons" steps through the bots and shows the chosen one's panel and route.
- **Command line:** `--bots N` (with `--island small`). An online server ignores bots unless it was started with this,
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

**Routes.** A grid over the small island. A cell is solid if its middle cannot be stood on or a trunk or wall comes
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
island automatically, the big island, Sector 1. Bots never give things away.

## Five-stage results
RESULTS
