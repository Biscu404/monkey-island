# Beyond the Reef: project knowledge

This folder holds everything about the game that is not code, so that anyone (or any AI agent) with only this repository knows what the game is, what is decided, and how the work is done. Updated 25 December 2026. Start here, then read `working-rules.md`.

The game was called "Monkey Island" until 25 December 2026. That name is a trademark, so nothing public may use it. The repository, the folder and the exe keep the old name.

## Read this before you plan or build anything
- **Food is plentiful (Biscu, 24 December 2026).** There is no food scarcity, no supply formula and no food budget. Never limit food to make it rarer. Any older text that says otherwise is wrong.
- **The newest message from Biscu wins** over every file here.
- **When a decision replaces an old one, change the old line in the same pull request.** Old lines left standing have made builds go wrong.

## The game in three lines
A plane has crashed and survivors wash up on one persistent island. Live 2D top-down movement, quick visible actions, text chat bubbles, skills learned by doing, stealing, fighting and alliances. It is hard because you have two hands, limited action points, recipes with many parts, jobs for two people, dark nights and permanent death, not because food runs out. Godot 4.8, the host decides everything, Biscu and friends first, more players later.

## Current files
| File | What it holds |
|---|---|
| `working-rules.md` | How Biscu wants the work done |
| `game-doc.md` | **The rules of the game**: built, planned, open, and the controls |
| `materials-and-recipes.md` | Materials, recipes, builds, fire, trees, rocks, planting, animals, food, weapons |
| `decisions.md` | Decisions log. "Where things stand" at the end of it is the state of every piece of work |
| `skills-design.md` | The seven skills and the Survival level |
| `combat.md` | Strike, guard, step, throwing, sprint, fire damage |
| `islands.md` | How the islands are built, and how to add a new object or material |
| `bots.md` | The bots: how they work and what the tests showed |
| `art-direction.md`, `art-list.md`, [art handoff](art-handoff.md), [production plan](pixel-art-production-plan.md), [vegetation guide](vegetation-art-guide.md) | Art style, the list of every picture, and how art is made |
| `hosting.md` | How the server is hosted |

## Older files, kept as history
Where they disagree with the files above, the files above win.

| File | What it holds |
|---|---|
| `roadmap.md` | The milestones of 14 December; its first section is current |
| `island-plan.md` + `maps/` | The island proposal of 18 December. Its food supply engine was dropped |
| `full-island.md` | How the big island was made (22 December) |
| `playbook.md` | Sourced game-design rules. The sources are still good |
| `critique-verdicts.md` | Biscu's yes/no on 118 proposals (16 December) |
| `bots-research.md` | Research from before the bots were built |
| `personal-map.md`, [Palm study 01](prompts/palm-trees-01.md) | One trial and one approved prompt |

In the repo root: `DESIGN.md` (one page about the game), `PLAY.md` (controls), `server/README.md`, `tools/`.

## Status (25 December 2026)
- **`main`:** version 0.9 ([PR 58](https://github.com/Biscu404/monkey-island/pull/58), tag `v0.9.0`).
- **Biscu's exe:** [PR 72](https://github.com/Biscu404/monkey-island/pull/72). The online server and the friend's zip are one step older (PRs 69 and 70, protocol 34), so this exe can't join them.
- **Experimental 0.10:** draft PRs 80 to 84, one on top of the other, protocol 41. It has its own exe and save folder. These docs describe this version.
- **On top of it:** crab eyes ([PR 85](https://github.com/Biscu404/monkey-island/pull/85)) and the chicken build.
