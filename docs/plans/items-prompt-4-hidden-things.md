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
- THE DIGGING STICK AND SMALL HOLES ARE ALREADY BUILT (with the graves, PR 80). Compare first, and build
  only what is missing.

---

PROMPT 4 OF 6: THINGS THAT ARE TRULY HIDDEN

GOAL
Players hide things in places they choose. Biscu wants no hiding places in fixed spots: if the
sector 1 scenery still plans any, leave them out. The chest stays exactly as it is.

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

THE BUSH STASH replaces the leaf stash
- Same recipe place: 2 palm leaves, 1 point, group Camp, 3 places, one each. New name: "Bush stash".
- Finished, it looks exactly like a normal bush of the ground it stands on (sand, grass, forest),
  drawn with the pictures from scenery.gd. It sways, and people walking through it move it, like the
  real ones. No sign, name, outline or pointer for others.
- You see a small mark on your own one, only within 200 units.
- Searching: anyone holds E at any bush of that size for 2 seconds. A real bush: "Nothing here." A bush
  stash opens for that person until they walk away. Real bushes never give anything.
- Using or searching a bush shakes it, and people who can see it see that.
- It burns like the leaf stash today. Existing leaf stashes become bush stashes and keep what is in
  them, also the one with more items than places.
- Guard crab: if a crab guards it, that still works, and it gives the place away.

THE DIGGING STICK: 1 branch, 1 stone, 1 fibre, 1 point, group Tools, 25 uses
- Selected, E on open soft ground (sand, grass, forest floor; not water, rock, floor tiles, builds, or
  places closed for building): dig, 3 seconds, a quiet noise. This opens a small hole.
- An open hole holds 3 items: R stores the selected item, E takes. Hold E to close it. It closes by
  itself after 60 seconds with what is in it. Closed and empty: it is gone.
- 3 holes per survivor. At the fourth the sign says so.
- After closing, fresh earth shows for 1 game day. With moss, dry grass or a palm leaf selected, E on
  fresh earth covers it at once; that item is used up.
- Digging within 30 units of a closed hole opens it, whoever made it. Digging where nothing is gives
  "Nothing here" and leaves fresh earth too, so false holes are possible.
- The owner sees a small mark within 200 units. Food rots in a hole as usual. Holes stay when the owner
  dies or never comes back. Store who made it and when, for the finding rod.
- The stick also takes 2 clay at once from a clay spot, and buries a body in 5 seconds if burying is in
  the game. With it in hand a hit is as weak as a branch.
- SECRET: closed holes, their contents and their number never leave the host. Not in the snapshot, not
  in debug text to other players. Send a hole only to its owner, and fresh earth as an anonymous spot
  to those near it. Keep them outside S's copy in snapshot(), the way deck and pictures are, but in the
  save file.

LEAF PAPER: 1 palm leaf, 1 fibre, free, group Tools
- An item with its own picture, using drawing.gd and draw_screen.gd as signs do, 128 x 76 pixels. The
  picture belongs to the item (its own id) and goes with it: hand, chest, stash, hole, ground, death.
- With a pen or quill in another slot and paper selected, E draws. Without a pen, E reads. Anyone who
  holds it can read it, and draw on it.
- Copying a piece of your map: in the map, with paper in a slot, a button "Copy to paper" copies the
  part on screen with your own drawings on it. If the friendly play build already copies maps, join the
  two: the copy always lands on a leaf paper.
- Sticking: with paper selected and glue in another slot, E at a wall, gate, sign or big tree puts it
  there and uses 1 dab. Everyone in reach reads it with E; holding E takes it off. It burns with the wall.
- Paper is also tinder. Pictures go only to people who look at them, never in the snapshot. Delete the
  picture when the paper is gone. At most 400 papers on an island; the sign says so after that.

TESTS
- A bush stash and a real bush on the same ground use the same picture. A client that is not the owner
  gets nothing that tells them apart as a stash with an owner or contents.
- Old save with leaf stashes loads, with every item still in it.
- Write down everything sent to a second client while the first one digs, fills and closes a hole. The
  hole's position and items must not be in it, apart from the anonymous fresh earth near them.
- 3 holes and no more, covered earth disappears at once, uncovered after 1 game day, saving and loading.
- A paper keeps its picture through giving, storing, burying, digging up by someone else, and saving.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Hide something in a bush stash and ask a friend to find it. How long does it take?
2. Bury something, cover it with moss, walk away and come back. Can you find it yourself?
3. Draw a treasure map on leaf paper and give it to a friend. Then make a false one.
4. Let a friend watch you from the trees while you bury something. Can they rob you?
5. Is one bush stash and three holes enough, too much or too little?
