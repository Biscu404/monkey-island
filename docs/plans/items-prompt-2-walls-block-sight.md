READ THIS FIRST (updated 25 December 2026). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch: ask the coordinator which one. Older pull requests named
  below (40, 60) are already inside it. Open the draft pull request into that branch, and never merge.
- UPDATE ONLY the experimental exe in D:\Monkey Island\experimental\ (it has its own save folder) and
  its WHAT-TO-TEST.txt. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
  Never make a new, separately named exe.
- Actions are QUICK. What limits players is action points, not waiting. Never
  build long action times. New survivors start with 70 points.
- Already in the game: campfire you feed, night, sprint (Shift), crouch (Ctrl), throwing (Z, 180
  units), seven skills and the Survival level, four sizes of trees, rocks and pickaxes, digging stick
  and holes, planting, flags, graves, settings with changeable keys, hidden recipes. Trees and rocks
  cost their points when they come down. Read docs/game-doc.md for the rest and don't build it twice.
- The game is called Beyond the Reef. Folder, repository and exe keep the old name.
- Sonnet builds, in one fresh chat, in its own git worktree, and only after Biscu has approved this
  prompt. One build at a time. Run only the affected test while fixing, and python tools/check.py
  once at the end (about 20 minutes, never inside a timeout).
- Update docs/ in the same pull request, and change old lines that the build makes wrong.

---

PROMPT 2 OF 6: WALLS HIDE WHAT IS BEHIND THEM

GOAL
Nobody can look into a closed base from outside. Prompt 1 (gate and connected walls) must be in first.

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4, GDScript, Compatibility renderer). Read
  docs/working-rules.md first, then docs/decisions.md and docs/materials-and-recipes.md if it exists.
- Plan: Claude Doc "More items to play with", https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt
- Start from the newest combined version: ask the coordinator which branch that is. Other threads
  change the same files. Merge the newest version again before you finish, and keep their work.
- Ask Biscu before you make a separate copy of the folder (git worktree). One branch, one draft pull
  request. Build only this prompt. Don't merge it.
- The host decides every rule. Clients only show it, and use the same checks for their hints.
- Every number is a named dial in scripts/tune.gd with a short comment. They are first guesses.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a default
  when an old save loads. Raise PROTOCOL to the next free number.
- New things go through the tables that exist: ITEMS, ITEM_USE, TOOLS, RECIPES, BUILDS, WHEEL in
  tune.gd, BUILD_ART in art.gd, objects.gd. They follow the same discovery rules as the rest. Every
  new kind also stands on the small test island.
- Items are never dragged onto each other. Little text on screen: the wooden sign at the thing.
- New rules go in a new file of their own, not spread over world.gd.
- Bots must not crash on anything new. They don't need to use it, unless this prompt says so.
- Write tests for the rules first, in a new file under tests/, run by tests/selftest.gd.
  python tools/check.py must show PASS before you say anything is done. Don't wrap it in an outer
  timeout: killing it leaves its servers running. Measure the frame rate with tests/bench_perf.gd
  before and after.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Art: draw it in the game's muted pixel style with the Aseprite scripts in tools/. 1 art pixel is 2
  world units, light from the top left, one PNG per thing, listed in docs/art-list.md. Builds need the
  finished picture, an outline and one picture per part. Show Biscu a screenshot in the game.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Never make a second one, and ASK
  BISCU before you replace it. Don't touch the online server, the friend's zip, build\personal-map or
  build\physical-crafting. Say that the new exe can't join the online server until that is updated.
- Update docs/decisions.md and the recipe list.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu what you
  adapted. If a rule can't be built as written, ask; don't guess.

THE RULE
- Draw a line from your survivor to the thing. If it crosses a square with a finished wall or a closed
  gate, you don't see the thing. Same in all directions, for walls you built and walls of others.
- It counts for: survivors with their names, bubbles and health, animals, items on the ground, builds,
  stashes, bodies, drawings on signs, alarms and snares. You can't point at them, open them or use them
  either: find_target and hover must give nothing through a wall, and the host must refuse it too.
- The walls you look at are always drawn. So a wall square is visible if one of its own sides can be
  seen from where you are. Unfinished walls hide nothing.
- Trees, ground, water and plants stay visible. The ground that you can't see gets a soft darker tone,
  so that it is clear that something could be there. No hard black.
- Smoke, fire glow, the crowns of trees and the sound signs still show.
- A corner must not leak: a line that passes exactly between two diagonal walls is blocked.
- Standing right against a wall doesn't let you look over it.
- Things appear and disappear softly, in about 0.15 seconds, so that they don't flicker at a corner.
- F1 admin mode gets a switch "see through walls". The zoomed-out map view of admins ignores walls.
- When you are knocked down or tied up, the same rule applies.

HOW TO BUILD IT
- One function decides if this screen may see a spot. Put it in the same place that decides about
  leaves and tall grass (_hidden_from_me in world.gd) and in the night's rule, so that there is one
  answer and not three. Ask it for everything that is drawn or pointed at.
- Step through the wall squares (a grid walk over map.walls), not physics. No walls near the screen
  must cost nothing.
- Remember the answer per square, and work it out again only when your survivor moves to another
  quarter of a square or a wall changes. Never for things off screen.
- The dark tone is one mesh or one small texture, not one draw call per square.
- Combat stays with the host and is not changed: if walls stop hits today, they still do; if not, tell
  Biscu and don't fix it here.
- Clients still receive what is behind a wall, as they do with leaves today. Write that down in
  docs/decisions.md; don't build secret sending here.

TESTS
- Survivor inside a closed room, viewer on each of the 8 sides: hidden. One wall removed: visible from
  that side only. Gate open: visible through it; closed: hidden.
- A diagonal pair of walls doesn't leak. An outline hides nothing.
- A chest behind a wall can't be opened, even when it is in reach, also if a client asks for it.
- Name, bubble and health are hidden together with the survivor.
- Speed: 5 bases of 40 wall squares and 20 survivors on screen. At most 5% slower than before.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Walk around your friend's closed house. Can you see anything inside from any side?
2. Stand inside your own house. Does it feel safe, or annoying that you can't look out?
3. Open the gate and look in from different corners. Does it feel natural?
4. Is the dark tone too strong, too weak or just right?
5. Light a fire inside. Can you still tell from outside that someone is home?
