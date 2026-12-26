HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PROMPT 1 OF 5: ALL EIGHT SKILLS, XP AND STATS

GOAL
Replace the old skill list, of which only Fishing 1 to 4 ever worked, with eight
skills that all earn XP and all improve something from the first day. Special
abilities come in prompts 2 to 4. Do not build them here and do not show them.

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

THE EIGHT SKILLS, in this order
foraging, fishing, building, crafting, fighting, defence, sneaking, survival

LEVELS
- Level L to L+1 costs 50 + 25*L XP, as now. Highest level is 20.
- Remove XP_CAP. There is no limit on total levels yet.
- Every level raises all three stats of that skill by 1/20 of the value below.

STATS AT LEVEL 20 (level L gives L/20 of it)
- foraging: pick-up time of materials and fruit -40%; fruit you pick stays fresh +60%;
  luck 20%.
- fishing: cast time -40%; catch chance +40 points; your fish stays fresh +100%.
- building: felling time -40%; time to break builds of others -40%; time others need to
  break builds you placed +60%.
- crafting: tools you make get +60% uses; 30% chance that one part is not used up;
  torches you make burn +60% longer.
- fighting: damage is rolled as now, then moved 80% of the way to that hit's highest
  number; strike and heavy stamina cost -30%; recovery after a strike -20%.
- defence: shield covers +40 degrees; it can be raised again 0.2 s sooner and turns 60%
  faster; a block costs 30% less stamina. Use guard_arc() and guard_turn().
- sneaking: sneak speed from 50% to 70% of walking; the distance from which you are seen
  -40%; time to take from a stash -40%.
- survival: hunger and thirst drop 20% slower; health comes back +50% faster; fuel you
  put on a fire burns +50% longer.
Remove the old Fishing 1 to 4 effects, Big fish included. It returns in prompt 2.
Leave the food supply in _grow() alone: it must not shrink because people eat less.
The number of uses a tool started with must be saved on the tool, so its wear bar is right.

LUCK (foraging)
When a material is picked up, luck is the chance that one bonus item also drops at your
feet. Keep the list in tune.gd so rarer materials can be added later:
branch -> resin, vine -> resin, stone -> flint, dry_grass -> flint, clay -> flint,
flint -> flint, palm_leaf -> vine, moss -> clay. Never food.

XP
- One function adds all XP. It is called only when an action really finished, never when
  it was interrupted, refunded or called off.
- foraging: material 2, fruit 3, wreck search 5. The first time a survivor ever holds an
  item type: 20.
- fishing: a cast that lands a fish 15, an empty cast 5.
- building: tree felled 10. Build finished: 10 per action point it cost, to whoever placed
  it. Each part added to someone else's outline 2. Breaking someone else's finished build
  10, your own 0.
- crafting: 10 per action point of the recipe, 2 for a free recipe. On the ground it goes
  to whoever placed the blueprint, at the table to whoever made it.
- fighting: quick hit 3, heavy hit 5, knockdown 20.
- defence: parry 10, block 3.
- sneaking: taking an item from someone else's stash while no other awake survivor is
  within 300 units 15.
- survival: campfire lit 10, fish cooked 4, reviving someone 15, and 15 at each action
  point refill if the survivor is alive and was played since the last refill.
- XP is the same when action points are switched off.
- XP that comes from another survivor (fighting, defence, stealing, reviving) is at most
  100 per skill, per other survivor, per real day. Save the counts.
- The test survivor gives no XP. Bots, if the game has them, count as survivors.
  Animals give no fighting or defence XP yet.

SURVIVOR LEVEL
- Its own saved number, rising with every XP earned in any skill. Level N to N+1 costs
  100 + 50*N XP, up to 20.
- Each level pays 5 action points, only the first time this player ever reaches it. Save
  the highest level paid per player next to the points, and move it in _move_points().
- From level 10 a refill gives that player 6 points, from level 20 it gives 7.
- Slots as rewards come in prompt 3. Don't show them yet.

SNEAK MODE, for everyone
- Hold Ctrl: you walk at your sneak speed, a little crouched and darker on your own
  screen. Other players don't see your name.
- While you sneak under a tree or palm, players farther away than your seen distance
  (160 units at level 0) don't see you at all, and can't point at you. If hiding in tall
  grass exists by then, use the same rule there.
- Striking, being hit or holding a lit torch ends it. Letting go of Ctrl, or the window
  losing focus, ends it too.
- Hiding may be done by the clients not drawing the survivor. Say so in the pull request.

DEATH
The next survivor keeps 25% (KEEP_XP) of each skill's XP and of the survivor XP. Change
the death message, which now says the skills are gone for good.

OLD SAVES (once, marked in the save)
Keep Fishing XP, and set the survivor XP to the same number. Remove XP under every other
old skill name, also "fighting" and "sneaking". Do the same for the saved legacy XP.

SKILL WINDOW (K), plain for now: prompt 5 replaces it
- The eight skills with level and XP bar, the survivor level with its next reward, and for
  the chosen skill the three stats now and at the next level.
- Remove the practice button. In the F1 menu the host and admins can set any skill's level.
- On a level up, one short line: the level and what got better.

TESTS
- Interrupted, refunded and called-off actions give no XP.
- The limit of 100 per person stops, and starts again the next real day.
- An old save with Fishing XP loads and keeps it. The other old XP is gone.
- A level's action points are paid once per player, also after death.
- The highest damage at Fighting 20 equals the highest at Fighting 0.
- Luck never gives food. The food supply doesn't change with the Survival level.
- Replace the old skill tests in tests/selftest.gd.

DONE
Check passes, docs/skills-design.md describes the new skills, and the full plan is linked
in it: https://claude.ai/artifact/P9AjGcHkstoM58PokgFwzX
Tell Biscu in under ten plain lines what to try.
