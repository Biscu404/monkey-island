# Monkey Island: project knowledge

This folder holds everything about the game that is not code, so that anyone (or any AI agent) with only this repository knows what the game is, what is decided, and how the work is done. Written 2026-12-18, updated 2026-12-24, from the project's notes and files. Start here, then read `working-rules.md`.

Working title: "Monkey Island" is a trademark of someone else and must be renamed before any public release.

## The game in three lines
A plane has crashed; survivors wash up on one persistent island with too little food and water for everyone. Live 2D top-down movement, timed visible actions, text chat bubbles, skills learned by doing and teaching, stealing, fighting and alliances. Godot 4.8, server-authoritative, Biscu and friends first, more players later. A host can play with action points or in real time.

## Files
| File | What it holds |
|---|---|
| `working-rules.md` | How Biscu wants the work done: Opus plans, Biscu approves, Sonnet builds; one exe; the check; server rules |
| `decisions.md` | Decisions log, newest last, including the 2026-12-18 map decisions |
| `game-doc.md` | **Start here for the rules.** The complete game document (2026-12-24): built, being built, planned, open, and the controls |
| `materials-and-recipes.md` | Materials, recipes, builds, fire, trees, animals, food, weapons |
| `roadmap.md` | Current state, then milestones M0 to M8, pillars, decision log, open questions, risks |
| `island-plan.md` + `maps/` | Island resources and areas, supply engine, water, crafting, areas, spawns; base map, requested-changes map, site list (CSV) |
| `skills-design.md` | The first 8-skill design (history; replaced by the eight skills plan) |
| `combat.md` | Strike, guard, step combat |
| `art-direction.md` + `art/` | Pixel-art style, art kit, art to-dos |
| [Art handoff](art-handoff.md) | Start here for art work. Responsibilities, approved colour direction and next review |
| [Pixel art production plan](pixel-art-production-plan.md) | Approved workflow, proposed survivor scale trials and production checks |
| [Vegetation guide](vegetation-art-guide.md) | Visual reference notes, modular trees and open palm review |
| [Palm study 01](prompts/palm-trees-01.md) | Approved historical prompt for the first three crowns |
| `critique-verdicts.md` | Biscu's yes/no on the 118 critique proposals |
| `playbook.md` | Sourced game-design playbook (read before design or tech decisions) |
| `hosting.md` | How the server is hosted |
| `bots-research.md` | Older research on bots (they are now being built) |

Also in the repo root: `DESIGN.md` (the v1 one-pager, partly outdated), `PLAY.md` (controls, partly outdated), `server/README.md`, `tools/`.

## Status (2026-12-24)

- **On `main`:** everything up to PR 38: both islands and Sector 1, action points, the first crafting, fire and coconuts, drawing, tying and bridges, the debug menu, alpha art.
- **Draft, waiting for Biscu to play:** PRs 40 to 43 (wheel and blueprints, animal art, chicken and crab, big trees). These docs describe that combined version.
- **On their own branches:** PR 44 (Sector 1 plants), PR 45 (seeing sounds).
- **Being built:** bots, friendly play, tall grass.
- **Planned:** see [decisions.md](decisions.md), "Where things stand".

## Caveats
`game-doc.md`, `materials-and-recipes.md`, the end of `decisions.md` and the top of `roadmap.md` are current as of 2026-12-24. `island-plan.md`, `skills-design.md`, `bots-research.md`, `full-island.md` and `playbook.md` are older; where they disagree with the newer files, the newer files win. `DESIGN.md`, `PLAY.md` and the root `README.md` are outside this folder and partly outdated.
