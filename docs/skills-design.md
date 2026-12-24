# Skills design

Full plan: [eight skills plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX). Part 1 of 5 is built: all eight skills, XP, stats, survivor level, sneak mode. Special abilities (parts 2 to 4) and the better skill window (part 5) are not.

Skills: foraging, fishing, building, crafting, fighting, defence, sneaking, survival. 20 levels; L to L+1 costs 50 + 25L XP; every level gives 1/20 of the level 20 numbers. No limit on total levels yet. All numbers are in `scripts/tune.gd`, names and effects in `scripts/skills.gd`.

| Skill | At level 20 |
|---|---|
| Foraging | picking 40% quicker, picked fruit fresh 60% longer, 20% luck (a bonus material, never food) |
| Fishing | casts 40% quicker, catch chance +40 points, your fish fresh twice as long |
| Building | felling 40% quicker, breaking others' builds 40% quicker, yours take 60% longer to break |
| Crafting | tools 60% more uses, 30% chance a part is left over, torches burn 60% longer |
| Fighting | see below |
| Defence | shield +40 degrees, raised again 0.2 s sooner, turns 60% faster, blocks cost 30% less |
| Sneaking | 50% to 70% of walking speed, seen from 40% closer, taking from a stash 40% quicker |
| Survival | hunger and thirst 20% slower, healing 50% faster, fuel you add burns 50% longer |

Fighting is one skill with two XP bars, melee and ranged (a proposal, not yet confirmed by Biscu); its level is the higher of the two, and both stop at level 10 for now. Each bar moves its own damage roll towards the top of that hit (never above it) and quickens its own recovery or wind-up; the Fighting level cuts stamina cost. Ranged stays at 0 until throwing exists.

Survivor level: its own XP (all skill XP counts), N to N+1 costs 100 + 50N, up to 20. Each level pays 5 action points the first time a player reaches it; refills give 6 from level 10 and 7 from level 20. A new survivor keeps 25% of each bar and of the survivor XP.

XP from another survivor (fighting, defence, stealing, reviving) is at most 100 per skill, per survivor, per real day.

---

# Older notes (history)


> Replaced 2026-12-24 by the [eight skills plan](https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX) (planned, not built); kept as history. Status: DESIGNED; only Fishing levels 1-4 are built (skill tree UI on K, PR 4; fishing PR 5). Full 20 levels per skill are in `scripts/skills.gd`. Rule from Biscu: no new skill until the current one is proven; never show unbuilt skills in the UI. Screenshots: `docs/art/skill-tree-fishing.png`, `docs/art/skill-tree-sneaking.png`.

Decisions after the first draft (2026-12-16):
- Perks are D&D-style: many small perks, earlier ones upgraded at later levels plus new abilities. Skill "fade" (skills lose level when unused) was liked.
- A new survivor after death keeps about 25% of skill XP (painful, not a total loss; to be adapted in playtests).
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

