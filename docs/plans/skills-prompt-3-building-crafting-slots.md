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
- The Survival level changes this prompt: read survival-level/changes-for-the-skills-prompts.md too.

---

PROMPT 3 OF 5: ABILITIES FOR BUILDING AND CRAFTING, AND MORE ITEM SLOTS

GOAL
Make builders and crafters worth having in a group, and pay out the item slots that the
survivor level promises. Prompt 1 must be finished and merged first.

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
- Things that only some survivors can make appear on the wheel only for them.

FOR EVERYONE, NO SKILL NEEDED
- Taking down your OWN finished build (X) drops everything that went into it, and gives no
  action points back. Breaking someone else's still drops half.
- Removing an unfinished outline stays as it is: parts and points come back.

BUILDING
- 3 Clean cut: 1 in 3 felled small trees gives a third log.
- 5 Thrifty I: walls, plank tiles and bridge supports you place need a quarter less of the
  material they use most, rounded down, never less than 1. (3 logs become 2, 4 become 3.)
  If two materials are tied, reduce both.
- 8 Quiet work: your chopping and breaking is heard half as far.
- 10 Reinforce: on a finished log wall, anyone's, press E with a log selected. After 2 logs
  it takes twice as long to break. Once per wall, and visible on the wall.
- 12 Thrifty II: the same saving on everything you place from the Building and Camp groups.
  Mark this per build in tune.gd, so furniture added later joins by itself.
- The outline keeps the price it was placed with. What drops when it comes down is what
  really went in, so nobody gains materials by building and taking down.

CRAFTING
- 3 Mend I: at the crafting table, put a worn tool and 1 fibre on it to repair the tool to
  50% of its full uses. Only if that is more than it has. Once per tool. Costs no points.
  XP: 2.
- 5 Bandage: a new item, 1 moss and 1 fibre, no points. Anyone can use it on themselves or
  on someone next to them: 3 s, then 20 health over 60 s. Being hit stops the healing. A
  second one doesn't add up with the first.
- 7 Mend II repairs to 66%. 13 Mend III to 77%. 18 Mend IV to 100% and as often as you
  like. The limit of once per tool holds for every level below 18.
- 8 Take apart: at the crafting table, a tool on its own becomes half of its parts, rounded
  down but at least 1. It gives no points and no XP.
- 10 Fine tools: axes and fishing rods you make from now on work 20% faster for anyone who
  uses them. The item card says it is a fine tool and who made it.

ITEM SLOTS
- Survivor level 5 gives a third slot, level 12 a fourth. Show both as rewards in K.
- The leather bag from the animals plan gives one more. If it exists, make them work
  together. Never more than 5 in total.
- Number keys, the slots on screen, robbing, giving, storing and the table menu must work
  with 2, 3, 4 and 5 slots. The "10 slots" switch in the F1 menu keeps working.
- After death the slots follow the new survivor level. Items drop first, as now, so nothing
  is lost.

TESTS
- Each ability does nothing one level below its own level.
- Build and take down again, at every price and Thrifty level: never more materials than
  went in.
- Mend keeps the tool's bonus uses and maker. It never makes a tool worse.
- Take apart after Mend never gives more than the tool cost.
- Slots go 2, 3, 4 with the survivor level, 5 with the bag, and fewer after death.
- An old save with 2 slots loads.

DONE
Check passes, docs/skills-design.md is up to date. Tell Biscu in under ten plain lines
what to try, and how to set the levels in the F1 menu to test them.
