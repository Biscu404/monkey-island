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

PROMPT 1 OF 2: COSY BASES

GOAL
A reason to make a camp nice instead of only useful. The more different things stand around a
burning fire, the cosier it is. Cosy means: health comes back faster, and food and water last
longer. It must never make anyone stronger in a fight.
Plan: Claude Doc "Cosy bases plan", https://claude.ai/artifact/QzkEmqPg6TGmavhBPAqKah
Picture: cosy-bases/four-levels.png in the project files (a sketch of the four levels)

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Other
  threads change the same files (skills, night, campfire, weapons, planting, flags). Merge the
  newest version again before you finish, and keep their work.
- Your own git worktree on Biscu's PC, one branch, one draft pull request. Build only this
  prompt. Don't merge it.
- The server decides every rule. Clients only show it.
- Every number is a named dial in scripts/tune.gd with a short comment. They are first guesses
  to test, not facts.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a
  default when an old save loads. Raise PROTOCOL to the next free number.
- Write tests for the rules first, in a new file under tests/, run by tests/selftest.gd.
  python tools/check.py must show PASS before you say anything is done. Don't wrap it in an
  outer timeout: killing it leaves its servers running.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Update that one, never make a
  second, separately named exe, and ASK BISCU before replacing it. Don't touch the online
  server or the friend's zip. Tell him the new exe can't join the online server until that is
  updated too.
- Quick actions: no new waiting bars. Little text on screen.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.

WHAT A HOME IS
- The middle is a finished campfire with flames. If embers are in the game, embers count too.
  A cold fire makes no home.
- Everything within 256 world units of that fire counts, and a survivor within 256 units of it
  is "at home".
- Nobody owns a home. Whoever stands there gets the bonus, also guests and thieves. It doesn't
  matter who built the things.
- Several fires near each other: work out each one by itself and use the best. They don't add up.

THE EIGHT KINDS
Each kind counts once, however many there are. Unfinished blueprints and things on fire don't
count.
1. Seat (new)      2. Mat (new)      3. Bed (new)
4. Crafting table  5. Chest          6. Sign with a drawing on it (an empty sign doesn't count)
7. Walls: 8 finished ones, leaf and log together
8. Floor: 6 plank tiles on land (a bridge over water doesn't count)
- The fire itself is not a kind. A leaf stash doesn't count: it is for hiding things.
- Keep the kinds in one table in tune.gd (kind, which builds, how many), so that flags, lamps,
  plants and pets can be added later with one line each.

THE LEVELS
| Level | Kinds | At home | After you leave |
| 1 Camp | 2 | health comes back 2x as fast | nothing |
| 2 Cosy | 4 | + hunger drops 30% slower | hunger bonus for 3 game hours |
| 3 Home | 6 | + thirst drops 30% slower | both for 4.5 game hours |
| 4 Dream home | 8 | health 3x as fast | both for 6 game hours |
- Use game hours (S.time, S.speed), because hunger runs on them. At x10 that is 18, 27 and 36
  real minutes.

TAKING IT WITH YOU
- 10 real seconds at home, in total since you came in, fills your time. No key and no bar. At
  home it stays full.
- When you leave, or the fire goes out, or the home is broken, the time starts running down with
  the level you had.
- A weaker home doesn't replace a stronger bonus that is still running.
- The time stands still while a survivor sleeps (is offline). Death ends it.

LIMITS
- Health bonus only when 60 real seconds have passed since that survivor hit someone or was hit
  (calm_t already counts this; check that both cases reset it). Hunger and thirst bonuses are not
  affected by fighting.
- Never touch stamina, damage, walking speed, action points, XP or item slots.
- The normal rule stays that health only comes back when food and water are both above 30.
- Together with other bonuses: hunger and thirst multiply (cosy x Survival skill x company at the
  fire), and together never go below half the normal speed. For healing, cosy and the Survival
  ability "Campfire rest" don't add up: use the larger. If a dead body nearby stops healing, that
  wins.
- Don't change how food refills, and don't slow hunger further for sleepers.
- Food doesn't rot more slowly at home.

THE THREE NEW BUILDS
All are yellow ground blueprints, like today, in the Camp group of the wheel. They follow the same
discovery rules as every other build. Breakable by hand, 8 s, loud, half drops.
- Seat: 1 log, 1 point. A cut log lying on its side.
- Mat: 3 palm leaves, 1 fibre, 1 point. Lies flat, under survivors and above floor tiles.
- Bed: 1 log, 2 dry grass, 2 palm leaves, 2 points. A low frame with a dry grass mattress and a
  leaf blanket.
- None of them blocks walking. They may stand on floor tiles and next to walls. If today's gaps
  between builds make a small house impossible, make the gap of these three smaller.
- Bed: a survivor who goes offline within 48 units of a finished bed gets health back at the
  normal speed while asleep, also when hungry. One line when you log in again: "You slept well."
  Without a bed nothing changes. A bed doesn't protect your things and is not a place to respawn.

WHAT YOU SEE
- A small wooden house icon by the health, food and water bars, in the style of the wooden UI,
  with one to four lit windows for the level. Only while a bonus is active. Away from home it
  slowly empties from the top down. No numbers on it.
- Pointing at the icon shows one short sentence, for example "Home: you heal faster, and food and
  water last longer." Away from home: "Still warm from home."
- Pointing at a burning fire, or standing at it, adds one row to its sign: a small picture of
  each kind that counts now, and an empty round place for each one missing until the next level.
  Never show or name a kind the survivor hasn't discovered.
- When a home reaches a higher level, everyone there reads its name once: "This place feels
  cosy." No message to the whole island.
- From level 2 the glow of the fire is slightly warmer. Nothing else changes in the light.

SPEED AND NETWORK
- Put the rules in one new file, scripts/home.gd, not spread over world.gd.
- Work it out once a second, only for burning fires, never per frame or per snapshot.
- Store what a fire has as one small whole number on that fire, so that it costs almost nothing
  to send. A survivor's level and time go only to that survivor, reliably, and only when they
  change, the way action points do. Never in the snapshot.
- Measure the frame rate with tests/bench_perf.gd before and after, with 5 homes of 40 builds.
  It may not get slower.

ART
- Draw the three builds in the game's muted pixel style with the Aseprite scripts in tools/
  (D:\aseprite\build\bin\aseprite.exe): 1 art pixel = 2 world units, light from the top left, no
  scaling. Each needs its finished picture, outline and one picture per part. Add them to
  docs/art-list.md. Show Biscu a screenshot in the game before you ask about the exe.

ALSO
- F1 menu: a button "Build a home here" that puts a burning fire and 2, 4, 6 or 8 kinds around
  you, and one that sets your remaining cosy time to 1 minute.
- Update docs/decisions.md and docs/materials-and-recipes.md.
- Bots don't need to build homes. They may profit when they stand in one.

TESTS
- 1, 2, 4, 6 and 8 kinds give level 0, 1, 2, 3 and 4. Two chests count once. 7 walls count as
  nothing, 8 as one kind. An empty sign doesn't count, a drawn one does.
- Something 260 units from the fire doesn't count. A cold fire is no home.
- Hunger after one game day at level 2 drops 70, not 100. Thirst at level 3 drops 140, not 200.
- With Survival and company it never drops below half the normal speed.
- The time lasts the same number of game hours at x1, x10 and x600, stops while offline, and is
  gone after death. Walking through a level 2 camp doesn't shorten a level 4 bonus.
- No healing bonus 59 seconds after a hit; it is back after 60.
- A stranger gets the same bonus as the builder.
- Breaking one of 8 kinds drops the home to level 3 within a second.
- Asleep by a bed heals; asleep without one doesn't.
- Old saves load, and builds and stashes stay where they were.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Build a fire, a seat and a mat. Do you notice that the place became a camp?
2. Look at the fire. Do you understand that something more would make it cosier?
3. Build up to 4 kinds, then walk away. Do you see the house icon slowly empty?
4. Let the fire go out while you stand there. Is it clear what happened?
5. Get hurt, then rest at home. Does healing feel faster?
6. Log off next to a bed while hurt, come back later: are you better?
7. With a friend: let them stand at your fire. Then break something of theirs and watch the level
   drop.
8. Play an hour with a level 3 home. Is the game still hard enough?
9. Do you want a nicer home, or does it feel like a shopping list?
