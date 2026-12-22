# Monkey Island: project knowledge

This folder holds everything about the game that is not code, so that anyone (or any AI agent) with only this repository knows what the game is, what is decided, and how the work is done. Written 2026-12-18 from the project's notes and files. Start here, then read `working-rules.md`.

Working title: "Monkey Island" is a trademark of someone else and must be renamed before any public release.

## The game in three lines
A plane has crashed; survivors wash up on one persistent island with too little food and water for everyone. Live 2D top-down movement, timed visible actions, text chat bubbles, skills learned by doing and teaching, stealing, fighting and alliances. Godot 4.8, server-authoritative, Biscu and friends first, more players later.

## Files
| File | What it holds |
|---|---|
| `working-rules.md` | How Biscu wants the work done: discuss then prompt then build, Sonnet by default, exe-only testing, the check, no server redeploy yet |
| `decisions.md` | Decisions log, newest last, including the 2026-12-18 map decisions |
| `game-doc.md` | The complete game document (snapshot of 2026-12-16): mechanics built, controls, problems, risks |
| `roadmap.md` | Milestones M0 to M8, pillars, decision log, open questions, risks |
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

## Status

### Decided and built (on main)
Server-authoritative always-on island server; new pixel art with giant trees and leaf roof (PR 3); skill tree window on K (PR 4); trainable Fishing levels 1-4, Give (G), admin time speed (PR 5); permadeath with respawn rules (PR 6); one-command pass/fail check (PR 7); Godot 4.8 (PRs 8, 9); combat strike/guard/step (PR 10, awaiting playtest).

### In progress
- PR 11: island art kit (terrain autotiling, animated water, props, showcase). Open.
- Island plan: the map layout and the north-region changes are decided; a redraw of the map is being made.

### Decided but not built
The big island, resource patches, water rules, containers, crafting table and blueprint building, supply formula covering all food, warnings and in-world wording, debris washing up, skill perks, sneak mode.

### Open (Biscu has not answered)
- Map scale: recommended about 64x today; the drawn map is about 215-265x.
- The list of proposed map fixes (north-east debris cove, 3 debris beaches, cockpit holds water first, plane-section contents, pirate camp workbench, faster trails, swimming, map edge, river split): yes/no each.
- Who may touch someone's build: recommended anyone can add, nobody can take.
- Supply engine (recommended hybrid), raw 70% vs cooked 100%, spawn rule (recommended random and far from where you died), water purifying (recommended: only lake and river murky, boil later).
- Design questions from the v1 guesses (game-doc.md 11.2), how a world ends, offline protection, late-joiner catch-up, tile size 16 or 32 px.
- Bots for playtesting: researched, not started. Economy simulation for 5 to 30 players: wanted.
- When to redeploy the server (Biscu will say). Whether agents should keep this docs/ folder updated after every change.
- Pillars (game-doc.md section 3) are a draft awaiting approval.

## Caveats
game-doc.md and roadmap.md are snapshots (2026-12-16 and 2026-12-14); where they disagree with decisions.md, island-plan.md, combat.md or this README, the newer files win.
