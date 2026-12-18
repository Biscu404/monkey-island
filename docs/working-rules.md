# Working rules (how Biscu wants this project run)

These apply to any agent or person working on the game.

## Process
- **Discuss first, then build.** For every new thing: 1) discuss it, 2) draft the task prompt and get Biscu's OK or edits, 3) only then build. Never start a build before the prompt is agreed.
- **One simple mechanic at a time.** Keep the game playable at all times, test a lot, grow only from what proves fun. Prototypes can be ugly.
- Every feature states its goal and which pillar it serves; otherwise it goes in the parking lot. Offer 2-3 options per mechanic.
- Quality standard: top tier. Use only practices from sources that were actually opened and read, not unsourced "I just know" advice. Decide the boring stuff yourself, guided by sources. The playbook (playbook.md) is the reference; its "For Monkey Island" lines are hypotheses to playtest.
- Decision protocol for costly calls: look the rule up in the playbook; write 2-3 options tied to sourced rules; judge against the experience goals (Fellowship and Challenge under scarcity); a playtest is the final judge; for expensive calls get an independent anonymised review.
- Do not size the game around "only ~5 friends": more players are expected later.

## Models and cost
- Default model Sonnet 5.5 and low or medium effort for routine work (small fixes, builds, renames, file moves, short lookups). Opus 5.5 only for hard work (core design calls, netcode/multiplayer architecture, tricky bugs), and only when Biscu asks for it. One thread per task; web search only when the task needs it.

## Testing and delivery
- **Biscu tests only through the .exe**, never .bat scripts: any code task must build the Windows exe for him (D:\Monkey Island\build\MonkeyIsland.exe, plus MonkeyIsland-win.zip for friends).
- **Pass/fail check:** `python tools/check.py` (Windows: `tools\check.bat`), about 45 s, prints PASS or FAIL. Every code change must show PASS before it is called done. Evidence before claims.
- **No server redeploy** until the big island and its resources are in and the game is playable; Biscu will say when. (The Oracle server still runs the old protocol and engine 4.7.2.)
- No CLAUDE.md in the repo, on purpose (Biscu's call; this docs/ folder is the shared knowledge instead).
- Never install third-party skills unread; the plan is to copy vetted ideas into our own skills.

## Skills and tools to use
- Code tasks: verification before completion + the check; systematic debugging for bugs; test-driven development for rules with testable logic (XP, scarcity formula, spoilage); godot-optimization for speed work (measure first, pixel-identical proof, never change the look unasked); built-in code review at low or medium effort before merge.
- Avoid for cost: subagent-driven development, parallel agents, writing/executing plans for small work, git worktrees (one branch per task), unless Biscu asks.

## Repo and project hygiene
- Monkey Island is a separate project from any other game of Biscu's; never mix them.
- The name "Monkey Island" is a LucasArts/Disney trademark: rename before any public release.
- Keep private things (accounts, passwords, personal details) out of the repo.
- PRs: one branch per task, small commits, follow the repo's PR conventions.
