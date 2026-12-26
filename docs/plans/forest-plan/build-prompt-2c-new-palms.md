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

PROMPT 2C: TWO NEW PALMS (small, after prompt 2a)

GOAL
More kinds of palm. Biscu likes the three palms in forest-plan/6-palms.png (26 December). The coconut
palm is already redrawn by the thread "Fix the beach palms": keep that one, upright. Biscu does not want
leaning palms. This prompt adds the other two.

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
- Attach a screenshot of the new palms inside the game to your final message.

THE PALMS
- Royal palm: straight pale trunk about 100 high with a green neck, small dark crown.
- Fan palm: low, about 50 high, round fans. Stands on sand and at the grass edge.
- 5 wind pictures each, as the palm has today. Two different crowns per kind.
- They REPLACE some palms, so the number of palms on the island does not grow: about 2 in 10 beach palms
  become fan or royal. A few of these royal palms stand on grass within 300 units of the lake and rivers.
- They have no coconuts. Coconut palms keep all their rules, and food stays plentiful.
- Both can be felled. The width of the stem sets the price, as for every palm. Each new palm picture
  also gets its three cuts, its stump and its fall.
- Old islands: raise T.TREE_LAYOUT. Builds, stashes, bodies and items stay free of trees.

TESTS
- The number of palms is within 5% of the version you start from.
- Every palm that shows coconuts gives them; fan and royal palms show none.
- Every new palm can be felled at the price of its stem. Server and client agree about every palm.

THINGS FOR BISCU TO TEST
1. Walk along a beach. Do you see three kinds of palm, and do they fit together?
2. Fell a fan palm and a royal palm.
