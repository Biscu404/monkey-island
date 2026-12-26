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

PROMPT 6 OF 6: MASKS, TORN SHIRTS AND THE FINDING ROD

GOAL
Hide who you are, with real ways for others to find out. And a rare tool that brings old hidden things
back into the game. Prompts 3 (glue) and 4 (holes, drawing on paper) must be in first.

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

THE MASK: 2 palm leaves, 1 fibre, 1 dab of glue, 1 point, group Tools
- Worn on the head place, together with nothing else there: a mask or a helmet or a head band. If the
  armour isn't in the game yet, use the place of the head band. Put on and take off in 1 second.
- Its face is a small picture that you draw with a pen, like leaf paper (16 x 16 art pixels, front; the
  sides are worked out from the plain mask). It stays with the mask. Without drawing it is plain.
- While someone wears it, their name is "?" for everyone else: over the head, in chat and bubbles, in
  every message ("? tied you up"), in signs like "Give to" and "Show", on owner texts written in that
  time, and in the notebook of met people if that exists. Make ONE function that gives the name of a
  survivor as somebody sees it, and use it everywhere. Search all places that print a name.
- Admins in admin mode see the real name. The game's own log keeps the real name.
- Shirt colour stays visible. "(asleep)", "(DOWN)" and so on stay.
- A trap that knows you still knows you with a mask on.
- It falls on the ground, and the name is back, when: two heavy hits land within 20 seconds, the wearer
  is knocked down, or the wearer dies. It also comes off when the wearer leaves the game: a sleeping
  body shows its name.
- Anyone can take it from someone tied up or knocked down, before the carried things.
- Clients still receive the real name, as with leaves. Write that in docs/decisions.md.

TORN SHIRTS
- When a survivor loses 40 health in one fight (since the last calm moment, calm_t), the shirt tears at
  one place that is still whole: left, right or belly. At most once per fight. The host picks it.
- It is drawn on the survivor in every pose and direction and is easy to see at normal zoom.
- It stays after sleeping and leaving, until it is patched: 1 fibre and 1 hide in your slots, E with
  nothing else in reach, 3 seconds. You can also patch a friend who stands still. Until hide is in the
  game, a palm leaf does it and looks like a leaf patch.
- A patch stays visible for the rest of that life. Three places, so eight ways to look.
- Only for the look: no cold, no damage, no armour. Chest armour or a vest covers it while worn.
- With 3 torn places nothing more happens.

THE FINDING ROD: 1 branch, 1 blue feather, 1 rope, 2 dabs of glue, at the crafting table, 2 points
- Selected, left click: 2 seconds standing still, then the rod answers. Uses 1 of 5 searches.
- If a closed hole made at least 3 game days ago, with something in it and not your own, is within 600
  units: the rod dips, and a soft circle, 250 units in radius, shows on the ground for 60 seconds, only
  for you. The hole is at a random spot in it, not nearer than 60 units to the middle. The same hole
  gives the same circle every time, for everybody, so that searching again doesn't narrow it down.
- Otherwise the rod trembles: "Nothing old is hidden near here." The search is used up.
- It never says whose hole it is, what is in it or how many there are. It doesn't find bush stashes or
  chests. The host works it out and sends only the circle.

TESTS
- With a mask on, no text on another client has the real name in it: chat, tie, rob, give, save, break,
  show, notebook. After it falls, the name is back everywhere. An admin sees it.
- Heavy hits 21 seconds apart don't knock it off; 19 seconds apart do.
- A tear at 40 health lost in one fight, none at 39, one per fight, kept through leaving and loading.
  Eight looks, in every pose.
- The rod: a hole of 2.9 days isn't found, 3.0 is, your own isn't, an empty one isn't. The circle is the
  same for two players and always contains the hole.
- Old saves load with whole shirts.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Draw a mask, put it on and rob a friend. Can they still guess who it was?
2. Fight with the mask on. Does it fall off too easily or too rarely?
3. Get your shirt torn and patch it. Can your friend see the patch from a normal distance?
4. Look for an old hole with the rod (F1 can make holes older). Is the circle too big or too small?
5. Is it fun to be the one who got robbed by "?"
