# Skills design

Full plan: [eight skills plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX). This page describes what is built in the experimental version: seven skills, the Survival level, the XP variety rule and the sneaking rules (without a key yet). The plan's special abilities and its better skill window are not built yet.

The server decides the numbers and clients only show them. Names and effects are in `scripts/skills.gd`, and every number is in `scripts/tune.gd` (search for `XP_`, `SURVIVOR_` and `SURV_`).

## The seven skills

Each skill has 20 levels. Going from level L to L+1 costs 50 + 25 × L XP. Each level gives 1/20 of the level 20 effects, which are these.

- Foraging: picking takes 40% less time, picked fruit stays fresh 60% longer, and 20% luck drops an extra material at your feet (never food).
- Fishing: casts take 40% less time, the catch chance rises by 40 points, and your fish stay fresh twice as long.
- Building: felling takes 40% less time, breaking other survivors' builds takes 40% less time, and your own builds take 60% longer to break.
- Crafting: tools last 60% more uses, a part is left over 30% of the time, and torches burn 60% longer.
- Defence: the shield covers 40 degrees more, is raised again 0.2 s sooner, turns 60% faster, and blocks cost 30% less stamina.
- Sneaking: sneak speed goes from 50% to 70% of walking speed, you are seen from 40% closer, and taking from a stash takes 40% less time. Crouching (Ctrl) exists now, but it doesn't hide you from sight yet; that comes with the Sneaking abilities.

Fighting has two XP bars, melee and ranged, and its level is the higher of the two. Both bars stop at level 10 for now (`COMBAT_BAR_MAX`). The heavy charge falls from 1.8 s at level 0 to 1.2 s at level 9 and 0.9 s at level 10, with no extra damage. At level 10, a hit's roll moves 40% of the way to the top of that hit (never above it), melee recovery is 10% shorter, ranged wind-up is 10% shorter, and strikes, heavy hits, throws and shots cost 15% less stamina. Melee XP comes from strikes (3 for a quick hit, 5 for a heavy one, and 20 more for a knockdown). Ranged XP comes from throws and shots that do damage.

## The Survival level

The Survival level has its own XP and goes up to level 40 (`SURVIVOR_MAX`). XP goes straight to it. All skill XP also counts toward it, after the variety rule below, and each survivor who played since the last refill gets 15 XP at that refill. Going from level N to N+1 costs 100 + 50 × N XP.

Each level pays 5 action points the first time it is reached. A refill gives 5 action points, plus 1 for each of these levels reached: 1, 3, 7, 9, 12, 16, 20, 21, 23, 25, 27, 28, 29, 31, 32, 34, 35, 37, 39 and 40. So a refill gives 6 at level 1 and 25 at level 40.

The small bonuses grow with level and reach these values at level 40.

- Hunger and thirst run 30% slower.
- Health comes back 75% faster.
- Fuel you add lasts 75% longer.
- The stamina bar goes from 100 to 150.
- Walking is 10% faster. Guarding, striking and charging are not changed.
- Work done by hand takes 10% less time: picking, felling, casting, cooking, building and crafting.

## The variety rule

The rule applies per survivor and per real day, and the day starts at midnight UTC. The counts are saved per player, so dying does not reset them.

- Each XP bar (melee and ranged apart) counts the levels gained in it today, with the fraction. The first 5 levels of a bar (`XP_DAY_FREE_LEVEL`) are always full and don't count.
- Up to 3 levels gained (`XP_DAY_LEVELS`) a bar gives 100%. From there it sinks in a straight line to 65% (`XP_DAY_LOW`) at 6 levels (`XP_DAY_LOW_AT`), never lower: 4 levels 88.3%, 5 levels 76.7%. The Survival XP sinks with it. All numbers are guesses to test.
- The count before a gain sets the percent for the whole gain. A bar at its highest level counts each last level's cost as one more level. Cooking, lighting, reviving, refills and first-time items are always full and count nothing.
- Each time a skill passes 250 XP (`XP_BONUS_EVERY`) that day, one other skill from foraging, fishing, building and crafting is picked. It gets +30% (`XP_BONUS`) for 1200 real seconds of play (`XP_BONUS_SECS`), multiplied with the drop. The bonus ends early once that skill reaches 250 that day. Fighting and sneaking never get the bonus.
- The host keeps a hidden record of how fast skills are learned (`scripts/xp_log.gd`, fields in [server/README.md](../server/README.md)).
- Melee and ranged share one skill for the +30% bonus.
- Each skill takes at most 100 XP from one other survivor per real day (`XP_FROM_ONE`).

## Hiding and sneaking

Sneaking stops when you wind up a swing, when you are hurt, or when you carry a lit torch. It starts again only after you let go of the sneak key and press it again. Crouching with Ctrl doesn't switch this on yet. A sneaking survivor is hidden from anyone farther away than the seen distance (160 units at level 0, 40% less at level 20) when standing under a tree, under a palm crown, or in tall grass. The rule is `unseen()` in `scripts/skills.gd`. Hiding under trees is done by clients, which do not draw the survivor.

## Where to see it

Press K to open the skills book, a field journal. It opens on the Survival page: a painted camp that gets one new thing every 2 Survival levels, the XP, the refill, what is kept at death, the six Survival bonuses (now and next level) and the seven skill levels. Each skill has its own tabbed page with its painting and its numbers now, at the next level and on the first day; Fighting shows the melee and ranged bars. Nothing later than the next level is ever shown. Tabs, a skill's name, Up and Down change page; K, Esc, Tab and a click beside the book close it. Layout: `scripts/skill_tree.gd`, pictures: `art/ui/skills_book/`. From level 5 up each bar also says how many levels of full XP are left today, or its percent and when it is full again. The host works these out and sends them with the +30% bonus (`p.var`). One message says when a bar first drops below 100% that day.

---

# Older notes (history)


> Replaced 2026-12-24 by the [eight skills plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX); kept as history. The eight skills below and their milestones are not used. Fading isn't built, but Biscu liked the idea, so it stays open. Status: DESIGNED; only Fishing levels 1-4 are built (skill tree UI on K, PR 4; fishing PR 5). Full 20 levels per skill are in `scripts/skills.gd`. Rule from Biscu: no new skill until the current one is proven; never show unbuilt skills in the UI. Screenshots: `docs/art/skill-tree-fishing.png`, `docs/art/skill-tree-sneaking.png`.

Decisions after the first draft (2026-12-16):
- Perks are D&D-style: many small perks, earlier ones upgraded at later levels plus new abilities. Skill "fade" (skills lose level when unused) was liked.
- A new survivor after death keeps 25% to 55% of skill XP, by the Survival level of who died (25% up to level 5, 35% at 10, 42% at 20, 50% at 30, 55% at 40) (painful, not a total loss; to be adapted in playtests).
- A "Survivalist" skill collects utility perks: storm foresight, spotting sneakers from far away, vague estimates of others' action time, an auto-journal (from level 3, 2-5 entries, up to 20 entries at level 20), food/water time estimate, silhouettes at the canopy edge that grow with level. A perk may tell you something was stolen, never by whom.
- A motivation quiz idea (reward players who take it with a random good loot box) was liked.


## Skills: the full design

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

