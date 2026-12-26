READ THIS FIRST (updated 26 December 2026, after Biscu played part 1). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch: it must have prompt 2a (the tree
  families) in it. Ask
  the coordinator for its name. Open the draft pull request into that branch, and never merge.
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

PROMPT 2B: VINES ON THE TRUNKS (small, after prompt 2a)

GOAL
Vines grow on the side of the trunks and no longer lie on the ground at the tree's foot. Biscu asked
for this on 24 December. It was split off to keep that build small before the release.

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Other threads may change the same files. Merge the newest version again before you finish, and keep
  their work.
- Your own git worktree on Biscu's PC (Biscu allowed this), one branch, one draft pull request. Build only this prompt. Don't
  merge it.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd or scripts/islands/rules.gd with a short comment. They are
  starting guesses to test, not facts.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a
  default when an old save loads. If what is sent changes, or trees or ground move, raise
  PROTOCOL by one above the newest number, because exe and server must then match.
- Write tests for the rules first. `python tools/check.py` must show PASS before you say
  anything is done. Don't wrap it in a timeout: killing it leaves its servers running. Change
  an old test only when this prompt changes the rule it checks.
- Every new kind of thing also stands on the small test island.
- Update docs/decisions.md and the other docs this touches.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things to
  test, starting from the list below.

HOW THE ART MUST LOOK
- Biscu asked for this art in Aseprite: extend tools/big_trees.lua and the gen scripts in
  tools/ (Aseprite on his PC: D:\aseprite\build\bin\aseprite.exe). Same muted colours, same
  angled 3/4 view and light from the top left as today.
- In the tree pictures 1 pixel = 2 world units, so a survivor is about 17 tree pixels tall. Never
  scale a picture up or down, never make one tree by resizing another.
- NO STRONG DARK OUTLINES on trees, rocks or stones (Biscu, 26 December). Edges are soft: the edge
  colour is a darker tone of the leaves or bark themselves, never near black. Everything must look
  like one set.
- Before you draw anything, check whether it was already drawn (galleries, art-lab) and use that.
- No visible branches, no black outlines, no fuzzy single-pixel noise in the leaves: clear
  clumps of leaves with a light side and a dark side.
- The pictures in the project files, folder forest-plan/, are sketches of size, shape and mood.
  Match those three things; draw the final art better than the sketch.
- Attach a screenshot of a trunk with a vine inside the game to your final message.

VINES ON THE TRUNKS
- Vines hang on the side of the trunk, on the side facing the player, and no longer lie on the
  ground beside it. Draw a green vine with small leaves from the crown down to about knee height.
- About 1 in 4 medium and big leafy trees on forest ground carries one, and about 1 in 12 on grass. Never on
  small trees, fallen trees, pines or palms.
- Stand beside the trunk and press E. The trunk is bare afterwards and the vine grows back after
  a quarter of a game day, as now. Same price and speed as now.
- Fell a tree with a vine on it and the vine drops beside the logs. A stump has no vine.
- The island keeps about as many vine spots as the version you start from. Change the shares above to
  get there.

TESTS
- Vines hang only on allowed trees, can be reached, grow back, and drop when the tree falls.
- Server and client agree about every vine. An old save loads; picked spots that no longer exist are
  dropped.

THINGS FOR BISCU TO TEST
1. Find and pick three vines from trunks. Easy to see?
2. Fell a tree with a vine on it. Does the vine drop beside the logs?
