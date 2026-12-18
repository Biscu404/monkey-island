# Monkey Island: the complete game document

> **Snapshot of 2026-12-16.** Later decisions (combat PR 10, the big island map, water and crafting, death rules) are in the other files of this folder and override this document where they differ. See README.md for the index.

Written 2026-12-16 from the code on `main` (Godot project at `D:\Monkey Island`), the design one-pager, the skills design, the roadmap, the sourced playbook, the project's saved notes and Biscu's own messages. Working title: "Monkey Island" is a LucasArts/Disney trademark and must be renamed before any public release.

## How to read this document

Every feature carries one of three labels:

- **BUILT** means it is in the game today (checked against `scripts/*.gd` on main).
- **DESIGNED** means a written design exists but no code does.
- **IDEA** means it was discussed or parked, with no agreed design.

**(guess)** marks a rule Claude picked so the game could be played. Biscu has not confirmed it. Numbers come from `scripts/tune.gd` and `scripts/skills.gd` unless marked **(derived)**, which means my own arithmetic from those numbers. A section called "Not verified" lists what I could not check. The next-step critique threads should read the "Known problems" section (11) as a starting point, not as a complete list.

---

## 1. The game in one paragraph

A plane has crashed. A handful of friends wash up on one small island with too little food and water for everyone. The island is persistent: it keeps running, and hunger keeps ticking, while players are offline. You move live in 2D top-down view, gather and hoard in real time, talk to people near you through text bubbles, and can help, trade, steal from or fight the others. Alliances are powerful but meant not to be dominant. Skills are learned by doing and passed on by teaching. The one sentence from the roadmap: *a persistent island where a handful of friends have too little to share, and every choice to help, trade, hide or steal becomes a story they tell each other later.*

## 2. Who it is for and how it is made

- **Audience:** Biscu and his friends only, for now. A small, invite-only group. Player count is not decided; the server is set to a maximum of 8 (`MAX_PLAYERS`).
- **Platform:** PC first (WASD). Controls are meant to stay touch-friendly so a mobile version is possible later. Other platforms were discussed (mobile website, Discord, app, Steam) and not chosen.
- **Engine:** Godot 4.7.2 (standard, GDScript), Compatibility renderer. Chosen over Unity because it already worked.
- **Architecture:** one always-on, server-authoritative island. Clients send inputs and commands; the server decides what happens and sends back the state.
- **Biscu's working rules (from project notes):**
  - Discuss first, then build. Add one simple mechanic at a time, keep the game playable, test a lot. Reason: too much built before anything is playable makes a project drift from its idea.
  - Players love spending limited resources (lesson from Tank Turn Tactics).
  - Top-tier quality. Use only practices from sources Claude actually opened and read; no unsourced "I just know" advice. Claude should decide the boring stuff itself.
  - Usage plan: new threads run on Sonnet 5.5; Opus 5.5 only for hard design, netcode or tricky bugs.

## 3. Vision and design pillars

The five pillars are **a draft awaiting Biscu's approval**. Every feature is supposed to serve at least one, or go to the parking lot.

1. **Too little to share.** Food and water never quite cover everyone. Every item matters and every choice costs someone something.
2. **People are the content.** Alliances, trades, theft and betrayal make the stories. The island is the stage, not the story.
3. **Time is exposure.** Every action takes visible time and can be interrupted. Doing something useful means being vulnerable.
4. **The island lives without you.** The world keeps running for days. You come back to news: hunger, a robbed stash, a new alliance.
5. **Knowledge spreads hand to hand.** Skills and tech are discovered by someone and passed on by teaching or watching, or kept secret.

**What the game is not** (roadmap): not a crafting-tree game (few items, each with weight); not a text RPG (live movement, real-time moments); not cute (grounded people in a hard place); not a grind (progress comes from people and knowledge); not won by spending money.

**Experience goals the playbook uses to judge features:** Fellowship and Challenge under scarcity (deals, betrayal, survival). Retention drivers cited from research: feeling competent (skills), autonomous (open choices of how to survive) and related to others (alliances).

## 4. The core loop

**Intended loop (from design discussions):** bars drain, including while you are offline; you walk to finite resource spots; you perform timed gathering actions that others can see and interrupt; you eat, stash or give what you got; stashes can always be stolen; you form alliances for protection; you come back later to see what happened.

**What the loop is today (BUILT):** spawn near the wreck, search the wreck, pick coconuts, drink at the spring, fish at the jetty, build a stash, hit or rob others, give items, chat nearby, log off and sleep. Food and water supply is tied to how many players are awake.

## 5. Mechanics as built (BUILT unless marked)

### 5.1 World and time

- **World:** one island. Props: the plane wreck, 5 palm trees, 1 spring, a fishing jetty on the south-east beach, 13 giant trees (decor, from `forest.gd`), sea around. Island radius about 560 world units (irregular coastline, so the radius varies by angle). You cannot walk into the sea; the game clamps you inside the coast (26 units in). There are no collisions with props **(guess)**.
- **Map positions:** wreck (-290, 190), spawn (-200, 250), spring (180, -150), fishing spot (377, 377), palms at (-90,-330), (250,-320), (390,80), (70,310), (-390,-120).
- **World time dial:** every survival timer (hunger, thirst, regrowth, spoilage, healing, food spawn) runs on world time. Actions, movement and fights always run in real time. Speeds are x1, x10, x60, x600. New islands start at **x60** (test mode). A world day is 86,400 world seconds, so at x60 a day takes 24 real minutes and at x1 a day takes 24 real hours. The world starts at 08:00.
- **Who sets the speed:** on the server, admins press T (faster) or Shift+T (slower). Admins are the names in `server/admins.txt` (currently "Biscu"; the live server's admin list shows Biscu). A name only counts as admin once its owner has played under it (the secret key). Speed is saved with the island. Offline practice: T cycles the speed.
- **Persistence:** the server saves every 20 real seconds and on shutdown to `/var/lib/monkey-island/island.save`, plain text, one island. The island keeps simulating while nobody is online, as long as the server is up.

### 5.2 Needs, health and fainting

- Hunger bar and thirst bar, 0 to 100. Hunger drains 100 points per world day (empty in 1 day). Thirst drains 200 per world day (empty in half a day). Start values: food 70, water 70.
- If either bar is empty you lose health: 200 HP per world day per empty bar (both empty doubles it). Health is 100.
- If both bars are above 30 you heal 100 HP per world day.
- **Fainting (guess):** at 0 HP you faint, drop what you hold on the ground where you fell, and wake up near the wreck (spawn) with 100 HP and at least 50 food and 50 water.
- **Sleeping players (guess):** your body stays on the island, asleep, protected (cannot be hit), and its hunger and thirst do not drain. Sleepers do not count towards food supply.

### 5.3 Hands, items, stashes

- **Hands:** exactly 2 slots, one item each, no stacking. Biscu decided on 5 Dec: do not add extensions.
- **Items:**

| Item | Food | Water | Spoils |
|---|---|---|---|
| Coconut | 20 | 5 | 3 world days after picking |
| Canned beans | 35 | 0 | never (guess) |
| Water bottle | 0 | 35 | never (guess) |
| Raw fish | 25 | 0 | 1 world day |
| Big fish | 50 | 0 | 1 world day |

- **Stash (guess):** one per player, 6 slots, built with B (3 s) at least 70 units from other props. Anyone can take from any stash, including the stashes of sleeping players. Stashes are never safe. Spoiled items vanish from hands, stashes and the ground.
- **Ground:** dropping (Q) puts the item on the ground; anyone can pick it up.
- **Give:** G hands your held item to the nearest awake survivor within 60 units. A 1.5 s timed action with a bar everyone can see ("Giving to Bob"); moving or being hit cancels it; it fails if their hands are full. The server logs every give.

### 5.4 Food and water supply (the scarcity engine)

- **Formula:** per world day, food spawned = awake players x 100 x season multiplier; water spawned = awake players x 200 x season multiplier. The season multiplier today is a constant **0.85**.
- Food regrows as coconuts on a random palm with room (max 3 per palm, start 2 each, 5 palms). Water regrows as sips at the spring (25 thirst points each, max 8, start 5).
- **Opening loot (finite):** the plane wreck holds 8 cans of beans and 8 water bottles. Searching takes 4 s and gives one random item.
- **Fish never run out (by design in the skills doc).** This is flagged to check in playtests; see section 11.

### 5.5 Timed actions (visible, interruptible)

Pick coconut 3 s, search wreck 4 s, drink at spring 3 s, eat or drink 2 s, build stash 3 s, take from or store in stash 1 s, pick up from ground 0.6 s, give 1.5 s, fish cast 10 s at Fishing 0. Every timed action shows a progress bar over the player's head. Moving cancels an action. Getting hit cancels it and tells the victim who hit them. The interrupt is the core tension: doing something useful makes you vulnerable.

### 5.6 Fighting

F or Space attacks the nearest awake survivor within 50 units. 12 damage, 0.8 s cooldown, 30 units knockback, and the hit interrupts their action. A fainted target drops their items. Sleeping players cannot be hit. There is no weapon, block or dodge today. Two hits each way is slow: 9 hits drop a full-health player **(derived)**.

### 5.7 Chat

Enter to talk. Text only, no voice. Speech bubbles are seen only by players within 380 units ("shouting range").

### 5.8 Multiplayer, identity and the server

- Each copy of the game has the server's address built in (`SERVER_ADDRESS` in `tune.gd`). Open it, type a name, press Play. A `server.txt` file next to the exe overrides the address. Offline practice creates a private island on your own PC.
- **Identity:** your name is tied to a secret key saved on your PC, so nobody else can wake your sleeping body; a duplicate name becomes "Name2".
- **Protocol version** (currently 3): old clients get a "please update" message. The server is updated by running `server\deploy.ps1`.
- Snapshots go out at 20 Hz. Other players are drawn smoothed. There is no client-side prediction or lag compensation yet (planned in M1).
- **Admin:** only time speed so far. No kick or ban yet (planned).

### 5.9 Skills as built

Only **Fishing levels 1 to 4** are playable (`Sk.BUILT = {"fishing": 4}`). Fishing works like this: stand on the jetty, press E, a 10 s cast, a 50% chance to catch, 10 Fishing XP per fish. Level 1 casts 10% faster; level 2 raises the catch chance to 60%; level 3 adds big fish (worth 2 meals, 10% of catches); level 4 keeps fish fresh 25% longer. XP cost from level L to L+1 is 50 + 25L, so the first level takes 5 fish **(derived)**. The skill tree screen opens with K and shows all 8 skills and all 20 levels, with only the built levels working.

### 5.10 Art and look (BUILT)

See section 8.

---

## 6. Controls (PC, as built)

| Key | Action |
|---|---|
| WASD / arrows | Move |
| E | Interact: pick coconut, search wreck, drink at spring, fish at the jetty, take from a stash, pick up |
| 1 / 2 | Eat or drink what is in hand 1 or 2 |
| R | Store the held item in the stash you are next to |
| B | Build your stash |
| Q | Drop |
| G | Give your held item to the nearest survivor |
| F or Space | Hit the nearest survivor in range |
| Enter | Chat |
| K | Skill tree |
| T / Shift+T | Island time speed up or down (admins only on the server) |
| H | Show or hide the controls help |
| Esc | Back to the menu (quits without a confirmation, which is a known complaint) |

Planned: Ctrl for sneak mode (not built).

---

## 7. Skills: the full design

**Structure (DESIGNED, Fishing 1-4 BUILT).** 8 skills, 20 levels each, XP-based. Cost from level L to L+1 is 50 + 25L, so one skill to 20 costs 5,750 XP **(derived: sum for L=0..19)** and the total cap across all skills is 11,500 XP, "about two masteries" with fading. Every level is meant to feel important, plus bigger milestones:

- **Milestones** at 5, 10, 15, 20 (a new power; level 10 gives a badge, level 20 a title).
- **Perks** at 3, 7, 12, 17 (a new small trick).
- Other levels are "steps": one number gets better.

Other skill rules from the design talks (DESIGNED): basic skills open to all, specialised skills gated by levels; progress is by doing, watching others (slow, about 5% per action) and being taught (about 25% per session for both teacher and student); you can teach up to your own level minus 1; teaching is a timed action; skills fade if unused; discovery of tech happens individually (one person finds fishing, another hunting).

**The 8 skills, with level 0 start, milestones and titles** (the full 20 levels are in `scripts/skills.gd` and the skills doc https://claude.ai/artifact/QW46fbpNc4DQEPUefjFZuT):

| Skill | Level-0 start | Milestones (5 / 10 / 15 / 20) | Role |
|---|---|---|---|
| Fishing (levels 1-4 BUILT) | Cast from shore, 10 s, half come up empty | Gutting (spoils at half speed) / Deep water, badge Fisher / Two traps / Old Salt title (3% of casts find a water bottle or crate) | Food that never runs out but rots in about a day; fish traps anyone can empty |
| Gathering | Pick from a palm, about 8 s | Forager (berry bushes) / Coconut water, badge Gatherer / Tend a grove (one tree refills 50% faster) / Islander (plant a tree weekly) | Never adds food; makes you faster and lets you reach food others cannot |
| Scavenging | Search wreck piles, about 10 s | Cargo hold / Salvage parts, badge Scavenger / Hidden tail section / Salvager (know where the supply drop lands 1 h early) | The wreck and beach hold finite leftovers; find them first |
| Hunting | Grab crabs, about 6 s | Tracking (footprints) / Boar, badge Hunter / Stalker (see who touched a stash) / Apex (mark a player, see their trail) | Read animals, then people |
| Fighting | A weak punch that interrupts | Weapons (stick or pipe, fills a hand) / Disarm, badge Fighter / Throw / Warlord (allies do 15% more damage) | Decides who can take and who can keep |
| Medicine | Patch up another survivor: 8 s, both stand still | Revive fainted players / Cure sickness, badge Medic / Triage (heal everyone within 3 tiles) / Healer (instant revive daily) | Works on others; medics get protected |
| Sneaking | Sneak mode for everyone (Ctrl) | Pickpocket / Nameless (name tag hidden) / Ghost (no footprints) / Phantom (invisible 10 s daily) | Stealth: dark, see-through, slow, silent; hidden under trees unless people come close |
| Endurance | A 3 s sprint | Iron stomach (eat spoiled food) / Last stand, badge Survivor / Hard to kill (20% less damage) / Unbreakable title | Keeps you standing; trained by hunger, hits and running |

**Sneak mode** (DESIGNED, Biscu loves it): hold Ctrl; the character darkens and turns translucent, moves much slower and silently; under trees or tall grass you are hidden unless someone is close, like Total War forests but in 2D. Available to everyone at Sneaking level 0; levels shrink the spot distance and raise sneak speed.

**Tech discovered live (IDEA):** Biscu adds tech live, such as fish traps, water mill and containers, so players discover it in real time. Several perks above (fish trap, snares, planted trees) are the first form of this.

---

## 8. Art, look and sound

- **Style (approved 2026-12-16, Biscu loves the colour scheme):** muted pixel art, 2D top-down. Giant trees (a crown about 10 people wide) forming a wall-like canopy; no visible branches (Biscu disliked them); trunks solid most of the way up, with roots, fading near the top as if they rise past the camera. Under the canopy, a circle around your own player fades the leaves away (your screen only). Other players under leaves are hidden unless they are inside your circle (reveal radius 100 units). Planned: sneaking shows as a faint dark ghost visible only nearby. Human characters, customisation later.
- **How it is made:** `tools/gen_island_art.py` (Python with numpy and Pillow) paints the ground, trunks, canopy and palms into `art/`, and writes the tree list into `scripts/forest.gd`. A shader (`canopy.gdshader`) does the circular leaf fade. The wreck, spring, stash, characters and menu are still vector-drawn in code.
- **Display settings:** 1280x720 base viewport, stretch mode `canvas_items`, aspect `expand`. The playbook recommends viewport stretch with integer scaling for pixel art; whether the project meets this is an open check.
- **Earlier art feedback:** the v1 art was too cartoonish; keep 2D top-down; colours slightly desaturated, less neon, more variation, real shading (darker grass under the canopy); far more detail later; the character should not be cute (maybe a "cute toggle").
- **Open art to-dos from Biscu (not acted on):** the plane wreck looks bad; animate the waves; make the island much bigger; adjust the green shades (unclear if more or fewer nuances); richer character animations; the character is still slightly cute.
- **Audio:** none built. Direction: the island is heard before it is seen (waves, wind, birds, a quieter night); every timed action makes a sound others nearby can hear; hits and theft sharp; sparse or no music; free CC0 packs first (Kenney, Freesound CC0), with credits.
- **Art pipeline plan (roadmap M6):** an art bible first (15 to 20 references, fixed palette, tile size, camera angle, character proportions, light direction); tile size 16 or 32 px undecided.

---

## 9. Tech, hosting and process

- **Repo:** https://github.com/Biscu404/monkey-island (private, branch `main`). Game folder on Biscu's PC (DESKTOP-0BRHUQ0): `D:\Monkey Island`. Source files: `scripts/world.gd` (the game: server, clients, rules, drawing), `skills.gd`, `skill_tree.gd`, `tune.gd` (all numbers), `art.gd`, `forest.gd` (generated), `canopy.gdshader`, `main.gd` (menu); `tests/selftest.gd` (rules self-test, run headless); `server/` (deploy script, systemd service, setup script, admins list).
- **Builds:** `D:\Monkey Island\build\MonkeyIsland.exe` and `MonkeyIsland-win.zip` (a Windows export so friends do not need Godot). Copies are in the project files under `builds/`. The `.bat` files only work on Biscu's PC.
- **Server:** the same game run headless with `--server`. Live 24/7 since 2026-12-14 on an Oracle Cloud Always Free VM in Frankfurt (VM.Standard.E2.1.Micro, 1 OCPU, 1 GB, Ubuntu 24.04, public IP 92.6.143.21, UDP port 24565, a systemd service that restarts itself). Update with `.\server\deploy.ps1 -Server ubuntu@92.6.143.21` after merges that change server code; players are dropped for about 5 seconds. Back up `/var/lib/monkey-island/island.save` by hand (nightly backups are planned, not built).
- **Hosting history:** a research page ranked about 28 options (Oracle Always Free first, Cloudflare Durable Objects second, Fly.io third). Biscu chose Oracle on 2026-12-13 and rejected Tailscale/IP join and paying for hosting. A playit.gg tunnel on his own PC was a fallback and was dropped.
- **Hosting risks:** Oracle can reclaim an Always Free machine that stays nearly idle for 7 days; upgrading to Pay As You Go (still free within limits, with a 1 euro budget alert) stops that and is awaiting Biscu's decision.
- **Pull requests so far:** PR 1 dedicated server; PR 2 auto-connect to the Oracle server; PR 3 new art; PR 4 skill tree UI on K; PR 5 trainable fishing levels 1-4, Give (G), and admin time speed. All are merged on main. **The Oracle server was updated for PR 5 at 03:15 UTC on 2026-12-16** (per the coordinator): protocol 3, fishing, Give and admin speed work online, the server's admin list shows Biscu, and the island save was kept (about day 79). Friends on an older zip are refused with a "please update" message until they get the new build.
- **How decisions are made ("council", from the playbook):** look the rule up in the sourced playbook first; write 2 or 3 options each tied to a sourced rule; judge against the experience goals, swapping option order; let a playtest be the final judge; for costly calls, get an independent anonymised review by a separate agent. Evidence the playbook cites: debate between models helps a little in some studies and often does not beat simple voting.
- **Process rules (roadmap):** before any feature, answer which pillar it serves, the smallest version playable this week, whether it can be tested at x60 in 10 minutes, and what gets removed if it is not fun. A task is done when it works with 2 players on one PC, the self-test passes, numbers live in `tune.gd`, DESIGN.md is updated, it is pushed with a new build if needed, and someone else has played it.
- **Documents that exist:** DESIGN.md and PLAY.md in the repo and project files; the roadmap page https://claude.ai/artifact/3Crne8bpiE4e3Lo4u2AouK (source `roadmap/index.html`); the skills doc https://claude.ai/artifact/QW46fbpNc4DQEPUefjFZuT; the sourced playbook https://claude.ai/artifact/NLSS6FgpJ6Ez3nWwiVfFLN (copy `playbook/game-design-playbook.md`); the survival and society experiments research https://claude.ai/artifact/RBXpeBV27HmtmsA8dV4YPb; the hosting research https://claude.ai/artifact/8epB9Bnzi6Dwi5FS5K2r7z.

---

## 10. Decisions and their reasons

| When | Decision | Reason |
|---|---|---|
| Early Dec | Plane-crash island, scarce food and water, alliances and stealing | Biscu's concept; players loved spending limited resources in Tank Turn Tactics |
| Early Dec | Hybrid pacing: persistent world, needs tick over hours, live movement | Must feel like a proper game, not a text RPG |
| Early Dec | 2D top-down, Godot 4 / GDScript, server-authoritative | Small team, free engine, fair multiplayer |
| Early Dec | PC first (WASD), touch-friendly later; audience Biscu and friends | Player comfort; test small, invite-only |
| Early Dec | Text proximity chat, no voice | Simple, fits rumours and secrets |
| Early Dec | Sleeping bodies protected, stashes never safe | Offline players do not die, but nothing is safe |
| Early Dec | Skills by levels; basic open to all, specialised gated; teaching is a timed action | Knowledge as a resource |
| Early Dec | Fast test mode: one time-scale dial | Test hours of play in minutes |
| 5 Dec | Exactly 2 plain hand slots, no stacking, rest in stashes | Keep it as simple as possible |
| 6 Dec | Godot 4.7.2; v1 built and playable | Start with something playable |
| 13 Dec | Real multiplayer: press Play, same world; no IP Host/Join or Tailscale | Biscu wants friends to just play |
| 13 Dec | Server on Oracle Always Free; playit.gg dropped; stay with Godot over Unity | Free, always on, keeps the Godot server |
| 13 Dec | Art: less cartoonish, slightly faded, more detail, not cute | v1 art was only a test |
| 14 Dec | Server live 24/7 on Oracle; game auto-connects on Play | A1 Ampere had no capacity; the small free VM is enough |
| 14 Dec | Work moves to game mechanics | Server is online |
| 16 Dec | 8 skills, XP levels 0-20 cost 50+25L, milestones 5/10/15/20, perks 3/7/12/17 | Every level should feel important, with big milestone levels |
| 16 Dec | Giant-tree pixel art approved; sneak mode for everyone at level 0 | Biscu loved the mockups and the sneak idea |
| 16 Dec | Admin-only time speed on the server (T / Shift+T) | Biscu wants to test fast without friends changing it |
| 16 Dec | New threads default to Sonnet 5.5, Opus only for hard calls | Cut Claude usage |

---

## 11. Known problems, risks and open questions

### 11.1 The "fresh eyes" review (2026-12-16, a playthrough of the new build; screenshots in `fresh-eyes-review/`)

Findings as recorded in project notes (I did not re-run the game for this document):

- Art and forest look great.
- **Nothing to do after about 2 minutes** and **no reason to need other players.**
- The island can be walked around in **18 seconds**, so it feels tiny.
- Wanted: a reason to need others; "X robbed you" notices.
- Fixes listed: hit range and miss feedback; warnings at 0 water and when your stash is robbed; E at sea does nothing; Esc quits without a confirmation; overlapping text; name box hint; wreck and menu art.

### 11.2 Design questions Biscu has not answered (the v1 guesses)

Can players walk through props (guess: yes, no collisions)? How many stashes per player (guess: one, 6 items)? Do sleepers get hungry (guess: no)? What happens on fainting (guess: drop items, wake at the wreck at half stats)? Can you take items from a fainted player (not decided)? Do cans and bottles spoil (guess: no)? Do sleepers count towards supply (guess: no)? Does hunger drain while the server is off (not decided; the server currently just keeps simulating while it is on)? The normal supply level (0.85 in code; 70-80% and 80-90% were both discussed)? How does a world end (not decided; no rescue or ending exists)? Tile size for real art (16 or 32 px)?

### 11.3 Gaps flagged by the research doc

Offline-player protection, a world end or reset, anti-snowball rules for alliances, a small invite-only test group, and catch-up for late joiners.

### 11.4 Risks from the roadmap risk register

Building too long without playtests (the trap of building too long without playing); feature creep; too few friends online at once; friends not coming back; Oracle reclaiming the idle machine; losing the island save; one alliance dominating; unfair-feeling griefing; lag spoiling movement; art taking over the schedule; trademark trouble with the name; solo burnout.

### 11.5 Design tensions visible in the numbers **(derived, to be checked in playtests)**

- At 85% supply every player gets 85 food points per day against a need of 100, so the island is meant to be short by 15%. But the wreck alone holds 280 food and 280 water of finite loot and the five palms can hold 15 coconuts (300 food), and fish are unlimited. A single player eating fish needs under a minute and a half of casting per world day at Fishing 0 (one fish per 20 s on average, 25 food each), so fishing may remove scarcity entirely.
- Fainting costs very little: you lose what you held and wake at the spawn with at least half stats and full HP. Fighting does not kill. Theft has no consequence beyond the victim's notice, which does not exist yet.
- A sleeping player's hunger and thirst do not drain, so logging off is a perfect escape from scarcity, and sleepers do not count in supply.
- At the default x60, thirst empties in 12 real minutes and a day is 24 real minutes. Whether the live server is currently at x60 was not checked.

### 11.6 Not verified in writing this document

Whether the live Oracle server is up and at which speed; whether Biscu's in-game name matches `admins.txt`; the exact content of the 20 levels beyond what `skills.gd` says; the screenshots in the project files (I used the written notes); anything in the Claude Docs skills design that differs from `skills.gd` (I used the code, which matches the project notes).

---

## 12. Roadmap (draft, from the roadmap page of 2026-12-14)

Each milestone ends with a gate. Current position at the roadmap's last update: **M1 Online world**, with work moving to mechanics. Several M2 and M3 items were done early (Give, skill tree, fishing).

| Milestone | Goal | Gate |
|---|---|---|
| M0 Foundation (done) | A playable first version exists | v1 runs, code in GitHub, one-page design |
| M1 Online world | Friends press Play and land on the same island from home | 3 friends join from home on 3 days; island survives a restart; smooth movement. Left: catch-up of hunger after server off, smooth movement (prediction and interpolation), backups, version block (done as PROTOCOL), friend joining pack, Oracle follow-ups |
| M2 Fun check (prototype gate) | Is scarcity plus other people fun? | 4+ friends play 2+ sessions each; most say they would come back; every v1 mechanic gets keep/change/cut; pillars approved. Needs play logs and a first fast test (x60, 45 min) and a long run (x10 or x1 over days) |
| M3 Social survival | Alliances, theft, betrayal are readable and meaningful | An alliance forms and a betrayal that players talk about; actions readable from a distance; nobody quits over an unfair rule. Planned: action icons and sounds, combat v2, "stash news" on waking, chat polish, basic admin and anti-grief |
| M4 Skills and discovery | Knowledge is traded, taught, hidden and lost | A skill spreads to 2+ others by teaching or watching; skills fade |
| M5 Living island (alpha gate) | The island changes over days and every core system is connected | Seasons, live tech, late joining; a full week at x1 with no game-breaking bug |
| M6 Look and sound (vertical slice) | Grounded, slightly faded, detailed, never cute | One corner at final quality; friends prefer it to v1 in a blind compare; runs on the weakest PC |
| M7 The long season (beta gate) | Stable and clear for newcomers; no new features | A 2-week run with 6 to 10 players and no data loss; a new player understands in 3 minutes; the game has its new name |
| M8 Launch | Share beyond the first friends | itch.io page, server always on, a feedback place (Discord) |

**Playtest plan (roadmap):** a fast session (x60, 30 to 45 min, everyone together) checks controls and moment-to-moment fun; a long run (x1 or x10, over days) checks persistence, return visits, alliances and balance. After each session: five questions (most memorable moment; confused or stuck; trust and betrayal; would you come back tomorrow; what one thing would you change). Numbers to watch: return rate, session length, faints per day and their cause, thefts, gifts and trades per day, food and water left at the end of each day.

---

## 13. Designed or imagined but not built (collected list)

- Skill levels 5 to 20 of Fishing and all levels of the other 7 skills; XP from anything other than fishing; teaching and watching to learn; skill fading.
- Sneak mode, sprint, weapons, block, charged hits, stun, revive, pickpocket, footprints, snares, traps, berry bushes, boar, herbs, crab and bird hunting, beachcombing and tides, a second wreck, supply drops, flares.
- Seasons (Bounty about 120% for the first 2-3 days, Normal about 80%, Harsh about 60% in short announced bursts), plus catch-up supply for late joiners.
- A rescue or ending; a world reset.
- Day and night, weather, sound, trading UI, alliance markers, stash locks or hiding, several islands or a server browser, mobile.
- Stash news and robbery notices, kick or admin tools, protection after waking, a report path.
- Prediction and interpolation netcode; nightly backups; rotated saves.
- Hunger catch-up for time the server was off.
- Character customisation, a cute toggle, a name for public release.

---

## 14. Where to find things

- Repo: https://github.com/Biscu404/monkey-island
- Project files (shared folder): `DESIGN.md`, `PLAY.md`, `roadmap/index.html`, `playbook/game-design-playbook.md`, `art-style/`, `skills/`, `fishing/`, `fresh-eyes-review/`, `hosting/`, `builds/`, and this file at `game-doc/monkey-island-game-doc.md`.
- Tuning numbers: `scripts/tune.gd`. Skills data: `scripts/skills.gd`. Game rules: `scripts/world.gd`.
- Rules self-test: `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`.
