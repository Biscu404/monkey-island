# Working rules (how Biscu wants this project run)

These apply to any agent or person working on the game.

## Process
- **Do not just agree.** For each idea Biscu brings, give honest pros and cons, then a recommendation.
- ChatGPT does the art; Claude does the programming.
- **Discuss first, then build.** For every new thing: 1) discuss it, 2) draft the task prompt and get Biscu's OK or edits, 3) only then build. Never start a build before the prompt is agreed.
- **One simple mechanic at a time.** Keep the game playable at all times, test a lot, grow only from what proves fun. Prototypes can be ugly.
- Every feature states its goal and which pillar it serves; otherwise it goes in the parking lot. Offer 2-3 options per mechanic.
- **Evidence rule (Biscu's standing instruction):** aim for top-tier quality, not "good enough". Use only tried-and-tested practices backed by a source you actually opened and read (a design article, official docs, research). Never invent a rule, number or technique from memory and present it as fact. Before a design, balance, netcode or Godot decision, look for a reference first; link the source in the doc or PR. If no source exists, say so and mark the idea as a hypothesis to playtest. Numbers you pick yourself are test dials, marked as guesses.
- **Claude decides the boring stuff itself** (naming, file layout, tooling, routine technical choices), guided by sources, and only brings Biscu the choices that change the game or his goals.
- **Decision protocol** (from the playbook) for design and balance calls: 1) look the rule up in `playbook.md`, and research and add it if it is missing; 2) write 2-3 options, each tied to a sourced rule; 3) judge them against the experience goals (Fellowship and Challenge under scarcity), swapping the order of options to avoid bias; 4) a playtest is the final judge, not debate; 5) for costly calls, get an independent anonymised review from a separate agent. (Evidence: debate helps somewhat but often does not beat simple voting.)
- Do not size the game around "only ~5 friends": more players are expected later.

## Models and cost
- Default model Sonnet 5.6 and low or medium effort for routine work (small fixes, builds, renames, file moves, short lookups). Opus 5.5 only when Biscu explicitly asks for it; never start it on your own judgement. One thread per task; web search only when the task needs it.

## Testing and delivery
- **Biscu tests only through the .exe**, never .bat scripts: any code task must **update the existing** Windows exe, D:\Monkey Island\build\MonkeyIsland.exe. Never make a new, separately named exe. (MonkeyIsland-win.zip is currently an old build; do not send it to friends.)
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
