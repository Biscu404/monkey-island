# Critique verdicts (Biscu's yes/no on the 118 proposals, 2026-12-16)

Source: the playbook critique (118 ranked proposals from four AI critics, a blind ranking and a chairman). Biscu's rule: discuss, don't implement yet. Read this before planning features.

> Replaced since then: food is plentiful, so no shared supply formula and no harsh seasons (24 December); a revive gives no immunity (23 December); the skills came all together, and the Survivalist skill became the Survival level; bots, tree cutting, key changes and animals are built.

## Process
- Roadmap: log every finished change; update it every 3 merges. Keep a cut list (keep what's cut). Always write 2-3 options per mechanic. Ugly prototypes first. Feedback from non-dev friends beats AI reviews.
- Every feature states its goal. Every tool should be as broad in uses as possible (e.g. a writable plaque: mean, funny, helpful or alliance messages).
- Playtests: Biscu watches silently and asks open questions. Hypotheses are written by the server/AI, never by players. Server stats (CSV, XP/hour, steals vs gives) are hidden from players but kept.
- Release style: a simple ~30-minute base game, then numbered, titled updates; update notes on a paper dropped by a passing plane (skippable).
- No new skills until the current one is proven; never show unbuilt skills.

## Rules decided
- Death: permadeath, cooldown, random preset spawn points spread over the island (no parachute animation).
- ALL food sources count in one supply formula (water separate). Idea: food saturation (one food type alone is not enough).
- No theft notice by default; a Survivalist perk may say something was stolen, never by whom. Knockout notices are fine (PvP).
- Warnings when starving or dehydrated: yes. Esc uses in-world wording ("getting late, survivor needs to sleep"). Sleepers get hungry slower: yes.
- Multiple one-time wrecks as early supply, then debris slowly washes up (good loot sometimes) to force exploration. No personal catch-up crate.
- Island 10-25x bigger (later superseded by the island plan: layout fixed, size is one dial); resources everywhere with biome densities and biome-only items (reef: fish, pearls). Later biomes: mountain/cliffs, volcano, waterfall, jungle, ruined pirate ship. Shallow water, animated waves, landmarks, many hidden places and Easter eggs.
- Two-person actions (big prey etc.): yes; two-person fishing as proposed: no. Campfire cooks all meat and burns fuel; tree cutting gives wood, the tree falls loudly, the stump marks it, it regrows later.
- Stashes = hidden leaf piles (find by being close, seeing use, or an active search tool; never pure luck). Craftable chests: bigger, food keeps longer, findable. A chest-finding tool (stick %) is open to alternatives.
- No alliance system, markers, nameplates or ally bonuses for now; alliances form naturally. Claim flags (no protection) OK in v1. Later: alliance research perks, voting.
- Knocked-out players can be revived; the revived player is immune to that attacker. 60 s protection: no unless convinced. No new-player hit immunity. Combat was reworked separately (combat.md).
- Gift/help ledger: yes. Whisper and proximity chat (voice) wanted. Pixel emote wheel. Betrayal log/wanted mark: doubtful.
- Survivalist perks: see skills-design.md.
- Seasons: Bounty at the start, then harsher; the first harsh season is announced via the plane flyer. Spots deplete with overuse; several fishing spots. Freshness bar on icons. Dried/smoked food keeps longer but gives ~80%. Seawater hurts and makes you thirstier. Bottles disappear when drunk (for now).
- Simulate the economy for 5/10/15/20/30 players with graphs (must do). Animals: parrots, boars, bears, crabs, sharks far out. Bots for playtesting wanted (bots-research.md; not started).
- UI: full HUD rework, pixel icons, themed menus and music, sound for every action including walking, volume sliders, key remap, colourblind mode, readable text, a tutorial (maybe a book), wind-moving trees, a pixel wreck with smoke.
- Netcode: yes to send only nearby things, delta snapshots, and a server-only build without art (priority). Skeptical of client prediction (movement may feel weird): test before keeping.
- Reports go to a file; bans/blocks tied to the player key. Community guidelines tab. One big island now; more islands maybe later. Name: later.

## Real bugs the critique found in the code (state as of 2026-12-16, check before assuming)
`_load_or_new` overwrites a save on version mismatch; the first player under an admins.txt name becomes admin; keyless body takeover; srv_hello ghosts; fainting refilled food/water (fixed by permadeath); fish endless and outside the supply formula; full world state sent to every client; stretch mode is canvas_items rather than viewport with integer scaling.
