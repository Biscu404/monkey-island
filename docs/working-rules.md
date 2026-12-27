# Working rules (how Biscu wants this project run)

Updated 27 December 2026.

These apply to any agent or person working on the game.

## Process
- **Food is plentiful (Biscu, 24 December 2026).** No food scarcity, no supply formula. Say this in every plan and build prompt.
- **Actions are quick.** Never plan or build long action times. What limits players is action points.
- **Show Biscu one thing at a time** when something needs him, and run one build at a time. He approves each build before it starts.
- **Keep the notes true.** When a new decision replaces an old one, change the old line in the same pull request. The newest message from Biscu wins.
- **Do not just agree.** For each idea Biscu brings, give honest pros and cons, then a recommendation.
- ChatGPT makes the final art later. Claude draws the art for the alpha when Biscu asks (asked on 23 and 24 December; the latter for all tools, items and animations). Claude does the programming.
- **Plan, approve, build.** For every new thing: 1) an **Opus** chat discusses it, researches it and returns a plan, a to-do list and a full build prompt; 2) Biscu approves or edits the prompt; 3) a **Sonnet** chat builds it. Never build in a planning chat, and never start a build before the prompt is approved. Small fixes after a playtest go straight to a Sonnet chat.
- **One simple mechanic at a time.** Keep the game playable at all times, test a lot, grow only from what proves fun. Prototypes can be ugly.
- Every feature states its goal and which pillar it serves; otherwise it goes in the parking lot. Offer 2-3 options per mechanic.
- **Evidence rule (Biscu's standing instruction):** aim for top-tier quality, not "good enough". Use only tried-and-tested practices backed by a source you actually opened and read (a design article, official docs, research). Never invent a rule, number or technique from memory and present it as fact. Before a design, balance, netcode or Godot decision, look for a reference first; link the source in the doc or PR. If no source exists, say so and mark the idea as a hypothesis to playtest. Numbers you pick yourself are test dials, marked as guesses.
- **Claude decides the boring stuff itself** (naming, file layout, tooling, routine technical choices), guided by sources, and only brings Biscu the choices that change the game or his goals.
- **Decision protocol** (from the playbook) for design and balance calls: 1) look the rule up in `playbook.md`, and research and add it if it is missing; 2) write 2-3 options, each tied to a sourced rule; 3) judge them against the experience goals (Fellowship and Challenge), swapping the order of options to avoid bias; 4) a playtest is the final judge, not debate; 5) for costly calls, get an independent anonymised review from a separate agent. (Evidence: debate helps somewhat but often does not beat simple voting.)
- Do not size the game around "only ~5 friends": more players are expected later.

## Models and cost
- Opus 5.6 only plans. Sonnet 5.6 builds, fixes, tests and writes, with low effort for routine work. Haiku 5.5 only searches the code and helps with documentation; it never changes code, tests or game files.
- One fresh thread per task. Few steps, read only what you need, send long output to a file. Web search only when the task needs it.

## Testing and delivery
- **Biscu tests only through the .exe**, never .bat scripts. His exe is D:\Monkey Island\build\MonkeyIsland.exe: **ask before replacing it**, and never make another one under a new name. Between releases, test builds go into D:\Monkey Island\experimental\, which has its own save folder.
- **Every export makes Windows and Linux (Biscu, 26 December 2026).** The same version for both systems: `python tools/export.py "D:/Monkey Island/experimental" BeyondTheReef-experimental-2` writes the .exe and the Linux .tar.gz (the archive keeps the program runnable). New content and systems go into both.
- **Every new exe comes with a list of things to test.**
- Merge a pull request only after Biscu has played it and likes it.
- The public download is replaced only when Biscu asks. The current release is Alpha 0.1.7 (protocol 53).
- **Tests (Biscu, 27 December 2026).** A feature runs only its own tests and the tests of what it touched. The full check (`python tools/check.py`, Windows: `tools\check.bat`, about 20 minutes, prints PASS or FAIL) runs once before a release to friends, not after every feature. Never run it inside a timeout (killing it leaves its servers running). Evidence before claims.
- **Long tests** run by themselves and write their result to a file. Nobody looks in while they run; afterwards a small fresh chat reads only the result and the failing lines.
- **One small feature per chat**, then that chat ends. Bundle edits and tests into few steps.
- **No server redeploy** unless Biscu says so. (Last updated on 27 December: Alpha 0.1.7, protocol 53.) The game files and the server only work together on the same protocol.
- No CLAUDE.md in the repo, on purpose (Biscu's call; this docs/ folder is the shared knowledge instead).
- Never install third-party skills unread; the plan is to copy vetted ideas into our own skills.

## Skills and tools to use
- Code tasks: verification before completion + the check; systematic debugging for bugs; test-driven development for rules with testable logic (XP, spoilage, refills); godot-optimization for speed work (measure first, pixel-identical proof, never change the look unasked); built-in code review at low or medium effort before merge.
- Avoid for cost: subagent-driven development, parallel agents, writing/executing plans for small work, unless Biscu asks. Builds on Biscu's PC may use their own git worktree.

## Repo and project hygiene
- Beyond the Reef is a separate project from any other game of Biscu's; never mix them.
- The old name "Monkey Island" is a LucasArts/Disney trademark: never use it on anything public. The game is Beyond the Reef; the repository, folder and exe keep the old name.
- Keep private things (accounts, passwords, personal details) out of the repo.
- PRs: one branch per task, small commits, follow the repo's PR conventions.
