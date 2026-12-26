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
- The Survival level changes this prompt: read survival-level/changes-for-the-skills-prompts.md too, and
  sea-plan/changes-for-skills-prompt-2.md if "fish anywhere" is built.

---

PROMPT 2 OF 5: ABILITIES FOR FORAGING, FISHING AND SURVIVAL

GOAL
Give these three skills their special abilities, so each feels like its own role.
Prompt 1 (all eight skills, XP and stats) must be finished and merged first.

HOW TO WORK
- You are building in the Monkey Island repo (Godot, GDScript). Read
  docs/working-rules.md first, then docs/skills-design.md.
- Start from the latest main. The crafting wheel (pull request 40) must be in it.
  If it is not merged yet, start from its branch and say so. Other chats are changing
  the same files (big trees, animals, Sector 1): merge the newest main before you
  finish.
- One branch, one draft pull request. Build only this prompt.
- The server decides everything about XP, levels and effects. Clients only show it.
- Numbers go in scripts/tune.gd. Skill names, texts and levels go in
  scripts/skills.gd, with one small function per effect. Never copy a number into
  world.gd.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New
  fields must be filled in when an old save loads. Raise PROTOCOL by one above the
  newest number on main.
- Use test-driven development for the rules. tools/check.py must show PASS before you
  call anything done.
- Do not touch the online server or the public download. Ask Biscu before replacing
  build/MonkeyIsland.exe.
- Test windows open with --screen 0 or headless, never on Biscu's main monitor.
- Little text on screen. No new pictures beyond simple icons drawn in code.
- If the code has changed since this was written, keep the goal of the rule and tell
  Biscu what you adapted. If a rule can't be built as written, ask; don't guess.

RULES FOR ALL ABILITIES
- An ability works from its level on, on top of the stats.
- The skill window (K) lists it with its level, name and one short sentence.
- Reaching its level shows its name and that sentence.
- Never show an ability that isn't built.

FORAGING
- 3 Keen eye: full spots and items on the ground within 200 units shimmer softly. Only you
  see it.
- 6 Armful: hold E at a material to take every full material spot within INTERACT_RANGE in
  one action, as long as the slowest of them. What doesn't fit in your slots lands at your
  feet. A short press takes one, as before. Each picked spot gives its normal XP and luck.
- 8 Second look: point at an empty material or food spot to see the time until it has
  something again.
- 10 Green hand: a material spot you empty grows back in half the time, for everyone. Not
  food.

FISHING
- 3 Big fish: 10% of catches is a big fish. It takes 2 from the spot, as it did before.
- 5 Gutting: 3 s on a raw fish or raw big fish in your hand. It then stays fresh twice as
  long and drops one bait, a new item. Once per fish. A cast while you carry bait is 30%
  faster and uses one up. XP: 2.
- 8 Read the water: the fishing spot shows how many fish are left.
- 10 Fish trap: a new build on the wheel, only shown to survivors with this level.
  2 branches and 1 rope, 1 action point, placed at a fishing spot, one per survivor.
  It catches 1 fish every 4 game hours out of that spot's own stock and holds 3. Anyone can
  empty it or break it.

SURVIVAL
- 4 Know your body: see how many game hours of food and water are left before the bar is
  empty, for you and for awake survivors within 100 units.
- 6 Smoking: with a cooked fish or cooked big fish selected at a burning campfire, 10 s of
  smoking makes it stay fresh for 4 game days in total. Once per fish. No special building:
  a smokehouse for everyone may come later, so keep the smoking itself in one function.
  XP: 4.
- 8 Iron stomach: food that has rotted can still be eaten for 1 game day, for half its
  food and water. Other survivors see and treat it as rotten, as now.
- 10 Campfire rest: every survivor within 100 units of a burning fire that you lit gets
  health back twice as fast. Two such fires don't add up.

TESTS
- Each ability does nothing one level below its own level.
- Armful doesn't lose or double an item with full slots.
- Trap fish come out of the spot's stock.
- Bait is used up once per cast. Gutting and smoking work once per fish.

DONE
Check passes, docs/skills-design.md is up to date. Tell Biscu in under ten plain lines
what to try, and how to set the levels in the F1 menu to test them.
