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

PROMPT 2 OF 2: SITTING DOWN, AND MORE NICE THINGS

GOAL
Homes that look different from each other, and a reason to sit together. Prompt 1 (cosy bases)
must be built and played by Biscu first. If he changed rules after playing, those win.
Plan: Claude Doc "Cosy bases plan", https://claude.ai/artifact/QzkEmqPg6TGmavhBPAqKah

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Other
  threads change the same files (skills, night, campfire, weapons, planting, flags). Merge the
  newest version again before you finish, and keep their work.
- Your own git worktree on Biscu's PC, one branch, one draft pull request. Build only this
  prompt. Don't merge it.
- The server decides every rule. Clients only show it.
- Every number is a named dial in scripts/tune.gd with a short comment. They are first guesses
  to test, not facts.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a
  default when an old save loads. Raise PROTOCOL to the next free number.
- Write tests for the rules first, in a new file under tests/, run by tests/selftest.gd.
  python tools/check.py must show PASS before you say anything is done. Don't wrap it in an
  outer timeout: killing it leaves its servers running.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Update that one, never make a
  second, separately named exe, and ASK BISCU before replacing it. Don't touch the online
  server or the friend's zip. Tell him the new exe can't join the online server until that is
  updated too.
- Quick actions: no new waiting bars. Little text on screen.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.

SITTING
- E at a log seat with nothing better to do there: sit down at once. Two survivors fit on one
  seat. Walking, being hit or any other action stands you up at once.
- You can chat, eat, drink and give things while sitting. You can be hit and robbed as usual.
- It gives no bonus. It is only for the look, so draw it well: a sitting survivor from the front
  in the current style, with the shirt in the player's colour. Keep today's survivor.
- E must still do its normal job first: cooking, feeding the fire, picking up, adding a part.

NEW KINDS
Each is a yellow ground blueprint in the Camp group, breakable by hand in 8 s, half drops.
- Shell chime: 1 branch, 3 coconut shells, 1 fibre, 1 point. Hangs from a bent stick and moves a
  little in the wind. It makes no noise that others see: the shell alarm does that.
- Flower pot: 2 clay, 1 moss, 1 point. If the planting system is in the game, a plant from there
  can go in it and shows. If not, it has a small green plant.
- If they are in the game by then, count these as kinds too, with one line each: a finished flag,
  a burning lamp, a tame pet that is at home. Ask Biscu before adding any other.
- The levels keep needing 2, 4, 6 and 8 kinds. More kinds to choose from means nobody needs all
  of them, so homes can differ.

TESTS
- Any 8 of the 10 or more kinds give level 4, and more than 8 give nothing extra.
- Two sit on one seat, a third can't. A sitting survivor who leaves the game wakes up standing.
- Breaking a seat while someone sits on it stands them up.
- Homes from prompt 1 keep their level.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Sit down at a fire, alone and with a friend. Does it feel nice?
2. Get up in a hurry when someone attacks. Is it quick enough?
3. Build a level 4 home without walls. Does it still feel like a home?
4. Compare your home with a friend's. Do they look different?
