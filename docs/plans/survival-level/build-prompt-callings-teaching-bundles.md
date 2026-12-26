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

SURVIVAL LEVEL, EXTRA BUILD: CALLINGS, TEACHING, BUNDLES AND THE SMALL REWARDS

GOAL
Give every Survival level that has no reward yet its own, let players build their own kind of survivor
with two callings, and give strong players a reason to help new ones.
Skills prompts 1, 2 and 3, the night and the sound marks must be in the branch you start from. If one is
missing, stop and say so.
Runs on Sonnet, after Biscu's OK. Plan: Claude Doc "The Survival level: the master skill".

HOW TO WORK
- Monkey Island repo (Godot 4.8, GDScript). Read docs/working-rules.md, then docs/skills-design.md.
- Start from the newest combined version; ask the coordinator which branch that is. Your own git
  worktree on Biscu's PC, one branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd; names, texts and levels in scripts/skills.gd.
- Do NOT change SAVE_VERSION. New fields get a default when an old save loads. Raise PROTOCOL to the
  next free number.
- Write the tests for the rules first. While fixing, run only the affected test. Run
  python tools/check.py once at the end, without an outer timeout; it must show PASS.
- Test windows open with --screen 0 or headless, never on Biscu's main monitor.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Update that one, never make a
  second one, and ask Biscu before replacing it. Don't touch the online server or the friend's zip.
- Little text on screen. Never show anything that isn't built.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu what you
  adapted. If a rule can't be built as written, ask; don't guess.

CALLINGS: THE FIRST AT LEVEL 13, THE SECOND AT LEVEL 17
- At level 13 the skill window (K) offers six cards, at 17 the five that are left. The choice waits
  there until it is made; nothing pops open during play. It asks once to confirm, and it stays until
  this survivor dies.
- Each calling has two ranks: Proficient when chosen, Master later. The first calling becomes Master
  at Survival level 30, the second at 36. Show the rank on its card.
- Wanderer. Proficient: walking 5% faster, added to the Survival level's own bonus. Master: 10%, and a
  small mark at the edge of the screen points to the last campfire you lit. Walking only, never the
  sprint, side step, crouch or fighting speeds.
- Provider. Proficient: food you cook or smoke fills 10% more, whoever eats it. Master: 20%, and it
  stays fresh 50% longer. Save the bonus on the food item.
- Handyman. Proficient: tools wear 15% slower while you use them. Master: 30%, and a tool that breaks in
  your hands leaves one of its parts. Keep the wear exact over many uses; don't round it away.
- Healer. Proficient: you revive others 25% faster, and bandages you put on others heal 25% more.
  Master: 50% for both, and someone you revive gets up with 20 more health.
- Firekeeper. Proficient: fuel you put on a fire burns 20% longer, multiplied with the Survival bonus.
  Master: 40%, and the light of a fire you lit reaches 25% farther.
- Lookout. Proficient: you hear sound marks from 15% farther. Master: 30%, and the mark shows whether a
  survivor or an animal made it. A crouched survivor's own quiet distance stays as it is.
- No calling gives damage, health, armour or sprint speed. One table, so more can be added.
- A new survivor who starts at 13 or 17 or higher after a death chooses again.

SMALL REWARDS
- 2 Sound sleeper: while you are away, hunger and thirst drop another 10% slower.
- 11 Weather eye: see how many game hours are left until dark or until sunrise.
- 15 Cool pack: food in your slots spoils 20% slower.
- 19 Deep reserves: with empty hunger or thirst you lose health 25% slower.
- 24 Good teacher: your student gets 60 XP instead of 40.
- 26 Wide fire: Campfire rest works 150 units around your fire instead of 100.
- 33 Bundles II: fibre and dry grass can be bundled too.
- 38 Deep sleeper: Sound sleeper becomes 20%.

LEVEL 14: TEACH
- Both survivors stand within 100 units of a burning fire that the teacher lit. The teacher points
  at the other one, picks a skill from a short list, and the other accepts with E. Both then stay
  for 10 s. Moving away, being hit or starting something else stops it, with nothing gained.
- The list holds only the normal skills in which the teacher is at least 5 levels higher.
- The student gets 40 XP in that skill, which also counts for their Survival level as usual. The
  teacher gets 20 Survival XP. The 80% and the +30% of the XP variety rule don't touch this.
- A survivor can be taught once per real day, by anyone. Save it per player, so that dying doesn't
  reset it. It costs no action points and counts under the limit of 100 XP per other survivor.
- Not possible with the test survivor.

LEVEL 22: BUNDLES
- One slot can hold two palm leaves, two vines or two branches: two of the SAME item. The list is in
  tune.gd. Never logs, stone, food or tools.
- The slot shows a small 2. Dropping, giving, throwing, storing, burning and building use one at a
  time. A robber takes one at a time. On death both drop.
- If a survivor no longer has this ability, a second item falls to the ground; nothing is lost.

LEVEL 40: THE NECKLACE
- A small carved necklace on the survivor, in the same pixel style, seen by everyone while the
  survivor is level 40. It gives nothing else. Show Biscu the drawing before you finish.

TESTS
- Each of these does nothing one level below its own level.
- Every level from 1 to 40 has a reward: the refill list in tune.gd and the reward list together leave
  no gap.
- A calling can't be changed or chosen twice, and is gone after death. The first is Master at 30, the
  second at 36, not before.
- A Wanderer at level 40 sprints exactly as fast as a new survivor.
- Teaching stops cleanly, pays once, and can't be repeated the same day or after a death.
- No item is lost or doubled by bundles when dropping, giving, robbing, storing, dying or crafting.
- An old save loads.

DONE
Check passes and docs/skills-design.md is up to date. Give Biscu a list of things to test, and say
how to set the Survival level in the F1 menu.
