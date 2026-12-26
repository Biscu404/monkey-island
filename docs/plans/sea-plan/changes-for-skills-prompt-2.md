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

CHANGES FOR SKILLS PROMPT 2 (skills-prompt-2-foraging-fishing-survival.md), from the sea plan
Attach this when that prompt is built after sea prompt 1. It replaces these lines:

FISHING
- 3 Big fish: about 10% of catches, but no longer pure luck, so that it can be seen in the
  water. Each game day the server lets a big fish live in 1 of every 6 places (squares of 240
  units of water, chosen new each day). There, every fish you land is the big one with a
  chance of 50%, until it is caught. Everywhere else a landed fish is big with a chance of 8%.
  Below Fishing 3 it gets away and a normal fish is landed. It counts as 2 fish for the
  hidden circle.
- 8, 12, 16 and 20 Read the water: crouch at the water's edge, or in the shallows, and hold
  still. A round piece of water in front of you goes calm and clear, and you see the fish
  below, only on your own screen. It ends when you move. No text, number or icon.
  See read-the-water.gif in project files, folder sea-plan/ (example: read-the-water-example.py).
    level                 8         12        16        20
    hold still          1.6 s      1 s      0.6 s     0.2 s
    width (units)        96        132       160       192
    the water          murky    clearer     clear   very clear
    you see         few or many  how many   + where   + big fish
  - 8: blurred shadows: 5 when fresh or stage 1, 2 at stage 2 or 3, 1 at stage 4, none at 5.
  - 12: sharp shadows, one step per stage: 11, 8, 6, 4, 2, none.
  - 16: from stage 2 on they swim towards the nearest water that is at least one stage better,
    so they show you where to go. Look within 1,500 units; with nothing better they circle.
  - 20: a big fish living in this place shows as a much larger shadow. In deep water at night
    a squid shows too, if the next bite there will be one.
  - The edge is stepped, in blocks of 3 art pixels, with a loose ring of lighter blocks.
  - No fish ever touches or crosses the edge. Fish that arrive or leave rise from below or
    dive and fade well inside the circle.
  - The circle is only drawn on water: never on sand, bridges or survivors.
  - Reaching a new step shows its one short sentence, like any ability.
  - Until real crouching is built: stand still with a rod in hand.
- 10 Fish trap: placed in any water you can wade in, at least 150 units from another trap.
  Each fish it catches counts for the hidden circle there, and it catches nothing at stage 5.

TESTS
- Each step shows nothing of the next one. The player program only gets what its level may see.
- Big fish: about 10% over 10,000 catches spread over places, and a big shadow is only shown
  where a big fish really is.
