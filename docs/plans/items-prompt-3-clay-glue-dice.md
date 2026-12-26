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

PROMPT 3 OF 6: CLAY POT, GLUE AND DICE

GOAL
Clay gets a purpose that players notice early, and glue becomes both an item and a material. All three
are made at a burning campfire. Bricks and the furnace are a different plan: don't build them.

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

MAKING THINGS AT A FIRE
- A third place to make things, "fire", next to "ground" and "table". The blueprint is laid within 60
  units of a campfire. When all parts are in and the fire burns, it takes 5 seconds by itself and is
  done. No fire: the sign says "Needs a burning fire". Nobody has to stand there.
- Show it: the soft clay thing gets darker while it is fired.
- The text of clay becomes "Shape it and fire it. Also fireproofs a wall."

CLAY POT: 3 clay, 1 point, group Camp
- A thing that stands on the ground, but you can pick it up in a slot and put it down again with Q.
  It keeps what is in it.
- Holds 6 drinks. E with a filled bottle, half coconut or waterskin pours in all that fits; the vessel
  stays in your hand, empty. (Drinking a bottle uses it up today. Pouring must not.) With an empty
  vessel in hand, E fills it from the pot. With empty hands, E drinks 1 drink, worth the same as a drink
  from a spring. Salt water can't go in.
- Anyone can drink from it and take it. It is not locked.
- The picture shows the water in 4 heights. The sign shows drops, not a number.
- Carrying one with water in it: 80% speed. An empty one costs nothing.
- Cooking: a pot standing within 60 units of a burning fire takes 3 raw foods with E and gives them
  back cooked after the normal cooking time of one. Exactly the same food values as on the fire, no
  bonus. It needs 1 drink of water in it.
- Pouring: with a filled pot in hand, E at a fire or a burning wall puts it out and uses 3 drinks.
- Knocked down while carrying it: the pot cracks, the water is gone, and it holds nothing until glue
  mends it. It shows a crack.

DICE: 1 clay, free, group Camp. Gives one item, "Clay dice" (a pair).
- Selected, left click throws them up to 80 units towards the mouse. The host rolls 2 honest dice when
  they land, with its own random numbers. They tumble for about 0.6 seconds.
- Everyone who can see them sees the same faces, big enough to read, for 10 seconds. After that they
  look like small dice. E picks them up.
- No bonus, no luck skill, no bot advantage. Don't build a betting menu: people put items down.

GLUE: 1 resin, 1 charcoal, free, group Fire. Gives one item, "Glue", with 4 dabs (uses).
- As an item in the selected slot:
  1. Mend: E with nothing else in reach and a worn tool in another slot gives that tool 40% of its full
     uses, never above full. Each tool can be mended twice, stored on the tool. If two tools fit, the
     most worn one. E at a cracked pot mends it.
  2. Stick: leaf paper comes with prompt 4. Prepare nothing for it here.
  3. Trap: left click on the ground within reach leaves a smear, 24 units wide, at most 3 per survivor.
     It holds the feet of the first stranger for 1.5 seconds and is then used up. Those who are known
     (prompt 1) and the owner are safe; "Show" works on it. It dries out after 1 game day. It looks like
     a faint wet spot. Right after being held, nobody can be held again for 5 seconds. Animals too.
  4. Jam: E at your own closed gate. A stranger then needs 12 seconds to untie it, a known person 3.
     Opening it uses the glue up.
- As a material: a recipe can ask for glue, and then one dab is used and the rest stays in your hand.
  Make this general, because other recipes will use it. Show on the sign what happens.
- Fire: a wall, gate or smear with glue on it burns like one with resin.
- Combat: mending must also work for weapons and shields that wear out, if those are in the game.

TESTS
- Pot: fill, drink 6 times, pour out, cook 3, no water, saving with water in it, cracking, mending.
- The food value of 3 fish from a pot is the same as of 3 fish from the fire.
- Water never appears from nothing: count drinks before and after 50 random pours.
- Dice: 6000 rolls, every face between 900 and 1100 times. Host and client see the same faces.
- Glue: 4 dabs, two mends per tool and no more, a recipe takes 1 dab, smear holds a stranger and not
  the owner, dries out, the 5 second pause works.
- The fire goes out while something is fired: it waits, and goes on when the fire burns again.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Pick up clay. Do you understand from the game alone that you can make something from it?
2. Make a pot, fill it from your bottle and drink from it. Does this make water less harsh, or too easy?
3. Put 3 fish in it by the fire.
4. Throw dice with a friend and bet something. Is it fun, and can you both read the numbers?
5. Mend a worn axe. Try the smear on the ground and the glued gate. Which use of glue feels weak?
