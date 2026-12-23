# Monkey Island: project knowledge

This folder holds everything about the game that is not code, so that anyone (or any AI agent) with only this repository knows what the game is, what is decided, and how the work is done. Written 2026-12-18, updated 2026-12-22, from the project's notes and files. Start here, then read `working-rules.md`.

Working title: "Monkey Island" is a trademark of someone else and must be renamed before any public release.

## The game in three lines
A plane has crashed; survivors wash up on one persistent island with too little food and water for everyone. Live 2D top-down movement, timed visible actions, text chat bubbles, skills learned by doing and teaching, stealing, fighting and alliances. Godot 4.8, server-authoritative, Biscu and friends first, more players later. A host can play with action points or in real time.

## Files
| File | What it holds |
|---|---|
| `working-rules.md` | How Biscu wants the work done: discuss then prompt then build, Sonnet by default, exe-only testing, the check, no server redeploy yet |
| `decisions.md` | Decisions log, newest last, including the 2026-12-18 map decisions |
| `game-doc.md` | **Start here for the rules.** The complete game document (2026-12-22): built, not merged, decided, proposed, open, and the 8 build steps |
| `roadmap.md` | The current build order, then milestones M0 to M8, pillars, decision log, open questions, risks |
| `island-plan.md` + `maps/` | Island resources and areas, supply engine, water, crafting, areas, spawns; base map, requested-changes map, site list (CSV) |
| `skills-design.md` | The 8 skills, 20 levels, milestones, perks |
| `combat.md` | Strike, guard, step combat |
| `art-direction.md` + `art/` | Pixel-art style, art kit, art to-dos |
| [Art handoff](art-handoff.md) | Start here for art work. Responsibilities, approved colour direction and next review |
| [Pixel art production plan](pixel-art-production-plan.md) | Approved workflow, proposed survivor scale trials and production checks |
| [Vegetation guide](vegetation-art-guide.md) | Visual reference notes, modular trees and open palm review |
| [Palm study 01](prompts/palm-trees-01.md) | Approved historical prompt for the first three crowns |
| `critique-verdicts.md` | Biscu's yes/no on the 118 critique proposals |
| `playbook.md` | Sourced game-design playbook (read before design or tech decisions) |
| `hosting.md` | How the server is hosted |
| `bots-research.md` | Research on test bots (not started) |

Also in the repo root: `DESIGN.md` (the v1 one-pager, partly outdated), `PLAY.md` (controls, partly outdated), `server/README.md`, `tools/`.

## Status (2026-12-22)

### On main
Server-authoritative island server (online copy not updated since 16 December); permadeath; strike, guard and step combat; Fishing levels 1-4 and the skill window; the full-size island from the Reef Gulf design with temporary art (PRs 14, 15); action points with a Real time setting (PR 16); the pass/fail check; Godot 4.8.

### Not merged (draft, waiting for Biscu's test)
- PR 18: small test island built from the same pieces as the big one, plus item slot selection (PR 19).
- PR 20 (on PR 18): six materials, campfire, leaf stash, leaf wall.
- PR 11: island art kit.

### Next
Step 3, working food and water spots on the big island. The 8 steps are in `game-doc.md` section 14.

### Proposed, waiting for Biscu (not rules)
- [Animals](https://claude.ai/artifact/NfU4vfieJV7JoFFUsLDYf2)
- [Mountains and heights](https://claude.ai/artifact/4QszNvhyPnZF2ntGWQ6xSX)
- [The first 10 minutes](https://claude.ai/artifact/1hZNsd8sZd86eNrEoAZVjc)
- [Food and water simulation](https://claude.ai/artifact/WXtCif1SixdobYCW9Tvwf4)

The open questions are in `game-doc.md` section 18.

## Caveats
`game-doc.md` and the top of `roadmap.md` are current as of 2026-12-22. `island-plan.md`, `full-island.md`, `combat.md`, `skills-design.md` and `playbook.md` are older; where they disagree with `game-doc.md` or `decisions.md`, the newer files win. For example, the map scale in them is out of date (`T.MAP_SCALE` in `scripts/tune.gd` is the current value), and "exactly 2 slots" is replaced.
