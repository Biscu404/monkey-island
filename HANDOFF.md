# HANDOFF: how to continue Beyond the Reef in another chat (27 December 2026)
For any Claude or ChatGPT chat that only sees this repository. Read this first, then docs/working-rules.md and docs/decisions.md.

## Where things stand
- **Alpha 0.1.7 is released** (protocol 53): Windows, Linux and the online server match. The online island is sector 1 and was started fresh.
- It holds everything up to lizards (PRs 101 to 108 and 110 to 112). PR 109 (skill book) is not in it.
- "Wake up on the island" joins the online server. "Practise alone" is offline.
- A joining game builds sector 1 before it connects (main.gd). That takes about 15 to 30 seconds on a fast PC, and the window does not respond meanwhile. If the server ever runs another island, change that line too.

## Releasing
- Version text: `title.version` in lang/game.csv.
- Export both systems: `python tools/export.py "<folder>" MonkeyIsland`, then pack the Windows exe with a how-to-play text.
- Server: `server\deploy.ps1` (see server/README.md). Server and games need the same PROTOCOL (scripts/tune.gd).
- Test that a joined game STAYS connected for at least a minute, not only that it gets in.

## Next, only when Biscu picks it
- Make joining faster: building an island takes too long, and the window should not freeze while it does.
- Coast drawings (land meets sea), skill book (draft PR 109), monkeys and the other approved plans in docs/plans/.

## Rules Biscu set
- Discuss first, Biscu approves each build. One small feature per chat, on its own branch, with a pull request.
- All new work is for sector 1. The rest of the island is frozen.
- Food is plentiful. Never limit it. Water is a bit scarce. Actions are quick; action points are the limit, not waiting.
- Every version is made for Windows AND Linux, never as a new separately named exe.
- A feature runs only its own tests and those of what it touched. The full check runs once before a release. Long tests run by themselves into a file, and nobody looks in.
- With every new build give Biscu a short list of things to test, in plain words.
- Drawing: only with Opus 5.6 (Claude). First check whether the picture already exists. No strong dark outlines, one asset set. Every plant and tree has a shadow. Every tree can be cut.
- Sizes: plants, trees and rocks 1 art pixel = 2 world units (survivor about 17 px); people and animals 4/3 units (survivor 26 px).
- Show Biscu playable pages or pictures, not long papers. Plain words, no jargon.
- On Biscu's PC: test windows on `--screen 0`, or without a window.

## Needed to work on it
Godot 4.8 standard with its export templates, Git, Python. A chat without Biscu's PC can write code and run the tests without a window, but releases are exported on a PC with Godot.
Plans in docs/plans/ that start with "HISTORY" are finished or replaced. The newest message from Biscu wins over any file.
