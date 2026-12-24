# Working rules (how Biscu wants this project run)

These apply to any agent or person working on the game.

## Process
- **Do not just agree.** For each idea Biscu brings, give honest pros and cons, then a recommendation.
- ChatGPT does the art; Claude does the programming.
- **Plan, approve, build.** For every new thing: 1) an **Opus** chat discusses it, researches it and returns a plan, a to-do list and a full build prompt; 2) Biscu approves or edits the prompt; 3) a **Sonnet** chat builds it. Never build in a planning chat, and never start a build before the prompt is approved.
- **One simple mechanic at a time.** Keep the game playable at all times, test a lot, grow only from what proves fun. Prototypes can be ugly.
- Every feature states its goal and which pillar it serves; otherwise it goes in the parking lot. Offer 2-3 options per mechanic.
- **Evidence rule (Biscu's standing instruction):** aim for top-tier quality, not "good enough". Use only tried-and-tested practices backed by a source you actually opened and read (a design article, official docs, research). Never invent a rule, number or technique from memory and present it as fact. Before a design, balance, netcode or Godot decision, look for a reference first; link the source in the doc or PR. If no source exists, say so and mark the idea as a hypothesis to playtest. Numbers you pick yourself are test dials, marked as guesses.
- **Claude decides the boring stuff itself** (naming, file layout, tooling, routine technical choices), guided by sources, and only brings Biscu the choices that change the game or his goals.
- **Decision protocol** (from the playbook) for design and balance calls: 1) look the rule up in `playbook.md`, and research and add it if it is missing; 2) write 2-3 options, each tied to a sourced rule; 3) judge them against the experience goals (Fellowship and Challenge under scarcity), swapping the order of options to avoid bias; 4) a playtest is the final judge, not debate; 5) for costly calls, get an independent anonymised review from a separate agent. (Evidence: debate helps somewhat but often does not beat simple voting.)
- Do not size the game around "only ~5 friends": more players are expected later.

## Models and cost
- Default model Sonnet 5.6 and low or medium effort for routine work (small fixes, builds, renames, file moves, short lookups). Opus for planning chats, and for hard work only (core design calls, netcode architecture, tricky bugs). One thread per task; web search only when the task needs it.

## Testing and delivery
- **Biscu tests only through the .exe**, never .bat scripts. There is **one exe only**: D:\Monkey Island\build\MonkeyIsland.exe. **Ask Biscu before replacing it**, and never make a second, separately named one.
- **Every new exe comes with a list of things to test.**
- Merge a pull request only after Biscu has played it and likes it.
- The public download is replaced only when Biscu asks. (MonkeyIsland-win.zip is currently an old build; do not send it to friends.)
- **Pass/fail check:** `python tools/check.py` (Windows: `tools\check.bat`), about 45 s, prints PASS or FAIL. Every code change must show PASS before it is called done. Evidence before claims.
- **No server redeploy** unless Biscu says so. (It was updated once, on 2026-12-23, and runs an older protocol than the current builds.)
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

## Open question
- "ChatGPT does the art" is still written above, but since 22 December Claude has also drawn art (the alpha set, the animals, the plants). Which rule holds now?
