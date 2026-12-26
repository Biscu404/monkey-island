NOTE 2026-12-26: "the first 250 XP a day count fully, then 80%" below is replaced. Biscu wants full XP for 3 levels per skill per day, then a slow drop to 65%. See xp-spam/build-prompt-less-xp-for-spamming.md. The +30% bonus stays.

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

CHANGES TO THE SKILLS PROMPTS: THE SURVIVAL LEVEL, VERSION 3 (2026-12-25)
APPROVED by Biscu, 2026-12-25 05:37 (numbers to be tested). Replaces skills-prompt-changes-survival-level.md.
Where this differs from skills prompts 1, 2, 3 and 5, this wins. It includes point 1 (stamina) of
pickaxe-campfire-sprint/changes-for-the-skills-build.md; the other points there still count.
Plan: Claude Doc "The Survival level: the master skill".

THE RULE
The Survival skill and the overall survivor level are ONE thing, called the Survival level. There
are SEVEN normal skills (foraging, fishing, building, crafting, fighting, defence, sneaking), each
up to 20. The Survival level stands above them, rises with all of them, and goes up to 40.
It never raises damage, health, armour or sprint speed.

PROMPT 1
- Rename "survivor level" to "Survival level" everywhere a player can read it. Remove survival
  from the list of normal skills.
- Highest level 40, one number in tune.gd. Level N to N+1 costs 100 + 50*N XP, as written.
- All XP earned in any normal skill also counts here, also after that skill has reached 20.
- What used to give Survival skill XP (campfire lit, fish cooked, reviving, refill while alive)
  goes straight here, once, with the same amounts and the same limit per other survivor per day.
- Small bonuses. Values at level 40; each level gives 1/40. One table in skills.gd, easy to extend:
  - hunger and thirst drop 30% slower
  - health comes back 75% faster
  - fuel you put on a fire burns 75% longer
  - full stamina bar 100 -> 150, in stam_max(p). Percentage rules work on the new size.
  - walking 10% faster. WALKING ONLY: sprint, sprint dash, side step, crouching, and moving while
    guarding, striking or charging keep the same speed for everyone. Work the sprint out from the
    base speed, not from the raised one, and check it stays clearly faster than walking at 40.
    The server's movement check must know the raised speed, or it will pull players back.
  - faster hands: 10% less time to fell, mine, pick up, cast, cook, smoke, craft and build. It
    multiplies with the skill's own bonus (Building 20: 0.60 x 0.90 = 0.54). NOT for breaking
    other people's builds, taking from a stash, pickpocketing, reviving or anything in a fight.
- Rewards: 5 action points for each level, once per player, as written.
- Refill: every refill gives the normal 5 points plus 1 for each of these levels reached:
  1, 3, 7, 9, 12, 16, 20, 21, 23, 25, 27, 28, 29, 31, 32, 34, 35, 37, 39, 40. That is +7 (12 in all) at
  level 20 and +20 (25 in all) at level 40. Keep the list in tune.gd. It replaces the refill of 6 and 7
  points in skills prompt 1. It follows the current survivor's level, also after a death.
- XP variety, for the seven normal skills:
  - The first 250 XP a player earns in one skill in a real day count fully. After that the skill
    gives 80% until the next real day. The 20 XP for holding a new item type is always full and
    doesn't count. Save the counts per player, so dying doesn't reset them.
  - Each time a skill passes another 250 XP that day, one random OTHER skill gets +30% XP for 20
    minutes of play. Pick only from foraging, fishing, building and crafting, never one that is at
    80%; if none is left, nothing happens. Never fighting, defence or sneaking, so that the game
    doesn't push people to attack or rob. Only one bonus at a time; a new one replaces the old one.
    The time stops while the player is away.
  - The Survival level gets the same amount the skill got, after the 80% or the bonus.
  - Show the bonus as a small skill icon with its time left, and both states in the K window.
  - All four numbers in tune.gd.
- Death: the next survivor keeps 25% of the Survival XP (level 40 comes back as 19, 18 as 8).
- Old saves: Fishing XP stays and the Survival XP starts at the same number, as written.
- K window: seven skills, and the Survival level apart from them with its bonuses and next big
  reward. A level-up line names the next big reward, not the small percentages. F1 sets the
  Survival level like a skill.
- Tests: cooking counts once, not twice; an old save loads; level 40 is the end; a maxed skill still
  raises the Survival level; the refill is 5, 12 and 25 points at levels 0, 20 and 40; the 80% starts after
  250 XP, survives a death and ends the next day; the bonus never lands on a fighting skill; two survivors at level 0 and 40 sprint equally fast; walking at 40 is
  10% faster and isn't corrected by the server; faster hands doesn't change breaking or stealing.

PROMPT 2
- The four Survival abilities (4 Know your body, 5 Smoking, 8 Iron stomach, 10 Campfire rest) unlock
  at those Survival levels. Smoking XP goes straight to the Survival level.

PROMPT 3
- The third slot comes at Survival level 6 and the fourth at level 18 (it was 5 and 12).

PROMPT 5
- Seven round badges in the ring, with the Survival level in the middle. It also shows the rank
  (rank 2 at level 6, rank 3 at level 18) once ranks are in the game.

MACHINES PROMPT 1
- Rank 2 is at Survival level 6 and rank 3 at 18, everywhere it says 5 and 12, also in its tests.

ALL NUMBERS are first guesses to test.
