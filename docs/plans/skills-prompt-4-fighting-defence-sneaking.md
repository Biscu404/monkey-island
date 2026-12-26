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
- THROWING IS ALREADY BUILT: skip that part, and only check that it gives XP.
- Ctrl crouch exists, but it does not hide you yet. That belongs here.

---

PROMPT 4 OF 5: ABILITIES FOR FIGHTING, DEFENCE AND SNEAKING, AND THROWING

GOAL
Give fighters, defenders and thieves their own tricks, without making a new player
helpless. No ability raises a hit's highest damage. Prompt 1 must be finished and merged
first. Read docs/combat.md.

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
- Nothing between players costs action points.
- XP from other survivors stays under prompt 1's limit of 100 per skill, per person, per
  real day.

FOR EVERYONE, NO SKILL NEEDED: THROWING
Z throws the selected stone or branch where you aim, up to 180 units (already built). It costs the stamina
of a strike, does that item's quick damage, can be blocked, parried without staggering the
thrower, and dodged. It then lies on the ground. It gives the XP of a quick hit. If Z is
taken by now, pick a free key near WASD and say which.

FIGHTING
- 3 Shove: a heavy hit with fists knocks back twice as far.
- 5 Feint: press guard while your heavy hit is charging. The swing is called off, the shield
  goes up at once, and the stamina already spent is gone. Without this level, guard during
  a charge does nothing, as now. Others must see the charge stop.
- 8 Read them: see the stamina bar of a survivor you hit or who hit you in the last 10 s.
  Keep it in one place, because a rough guess at their health may be added later.
- 10 Disarm: a heavy hit that lands on someone with less than 15 stamina knocks their
  selected item to the ground, about 60 units away. They can pick it up again. At most once
  a minute per target. Fists can do it too.

DEFENCE
- 3 Firm feet: blocking doesn't push you back.
- 5 Riposte: within 1 s after your parry, your next quick hit goes through a guard.
- 8 Light step: a side step costs 20% less stamina.
- 10 Brace: with more than half your stamina, a heavy hit doesn't break your guard and does
  no damage. It costs the normal guard-break stamina. Once every 20 s. Show when it is
  ready again.

SNEAKING (sneak mode exists since prompt 1)
- 4 Disarm alarms: 3 s of E at a set alarm takes it down with no sound and no message to
  anyone, and gives back all its parts. Everyone else keeps today's ways: moss, or taking
  it down for half the parts. XP: 10, not for your own alarm.
- 6 Peek: look into a stash or chest from 200 units, in sight of the mouse. Everyone else
  still has to stand next to it, as now. Looking is never announced.
- 8 From the shadows: your first strike that lands within 1 s after sneaking counts as a
  hit from behind, from any side. You must have sneaked for at least 2 s before.
- 10 Pickpocket I: while sneaking behind an awake survivor, within INTERACT_RANGE, hold E
  for 7 s to take one random item from a slot they have not selected. Moving more than a
  step apart, or them turning to face you, stops it. They are told 10 s later that
  something is gone, never by whom. XP: 20.
- 15 Pickpocket II: 5 s. 20 Pickpocket III: 3 s.

TESTS
- Each ability does nothing one level below its own level.
- A feint costs the stamina, does no damage and raises the shield at once.
- Disarm never deletes or doubles an item, also when the slot is empty.
- Pickpocket never takes the selected item, and never from someone asleep.
- From the shadows doesn't add up with a real hit from behind.
- A new player's stone axe still knocks down a level 20 defender who doesn't defend in the
  same number of hits.

DONE
Check passes, docs/skills-design.md and docs/combat.md are up to date. Tell Biscu in under
ten plain lines what to try with a friend, and how to set the levels in the F1 menu.
