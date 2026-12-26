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

PART 3 OF 5: TWO SHIELDS

GOAL
Two shields that make guarding better in two different ways. Guarding without one stays exactly as
it is now. Shield rules go in scripts/worn.gd next to the armour, or a small file of their own.
Parts 1 and 2 must be merged.

HOW TO WORK
- This chat builds. The planning is done: "Monkey Island weapons, shields and armour plan",
  https://claude.ai/artifact/QD5voMW3FmHYtkhHqLd78b. If it disagrees with this prompt, this prompt wins.
- Repo: Monkey Island (Godot, GDScript). Pull request 40 (the crafting wheel) must be merged
  into main. If it is not, stop and say so. Branch from the latest main. One branch, one draft
  pull request, only this part. Then stop until Biscu has played it.
- Read docs/working-rules.md, docs/combat.md, docs/decisions.md and docs/art-list.md first. Then
  the combat block and RECIPES/WHEEL in scripts/tune.gd, and in scripts/world.gd: _tick_combat,
  _begin_strike, _resolve_strike, _land, _down, _finish_downed, _die, _on_cmd, _draw_combat,
  _draw_hud, _craft_click, snapshot, _load_save.
- Other chats change the same files (animals, big trees, skills, night, bots). Merge the newest
  main before you finish. If the code has changed since this was written, keep the goal of a rule
  and tell Biscu what you adapted. If a rule can't be built as written, ask. Don't guess.

RULES
- The server decides everything: hits, flights, clouds, what is worn. Clients send wishes and draw.
- New logic goes in the file named below, not in world.gd. Every number goes in tune.gd as a named
  dial. All numbers here are first guesses.
- Keep the triangle: guard beats a quick hit, heavy beats guard, side step beats heavy.
- Nothing in a fight costs action points. Making a weapon or armour costs 1 point, arrows none.
- Hits do not wear weapons out, as today. Work, throwing and being hit do, where it says so.
- Do NOT change SAVE_VERSION: that throws the island away. Fill in new fields when an old save
  loads. Raise PROTOCOL to the next free number.
- "By hand" = a ground blueprint from the B wheel. "Table" = the crafting table's menu. Items are
  never dragged onto each other. Entries appear once one of their parts has been held.
- Fighting things go in a wheel group called "Fight". Check that wheel and table still fit.
- Every new item: ITEMS, ITEM_USE (one short sentence), the F1 give menu, the small test island.
- Pictures: simple stand-ins, one file each, same pixel size as the other items, listed in
  docs/art-list.md, so real art can replace them without code changes. Don't redraw the survivor.
- Little text on screen. No long action times.
- Bots must keep working. They may ignore the new things.
- Test first for every rule: write the failing test in tests/, then the code. python
  tools/check.py must show PASS. Open test windows with --screen 0 or headless.
- Do not touch build/personal-map, build/physical-crafting, the online server or the public
  download. Ask Biscu before replacing build/MonkeyIsland.exe.

  shell_buckler  by hand: 2 shell, 1 fibre   parry time 0.60 s, lasts 25
  plank_shield   table: 2 plank, 1 rope      parry time 0.25 s, covers 130 degrees, a block costs
                                             8 stamina, no push back, stagger after a broken guard
                                             0.7 s, lasts 50
Today without a shield: parry 0.45 s, 90 degrees, 15 stamina, stagger 1.1 s. What is not listed
stays as today.

- A shield lies in a normal item slot and works while ANY slot is selected. With two shields carried,
  the selected one counts, else the first.
- Spears and the bow need both hands: while one is selected, the shield does nothing.
- A heavy hit still breaks every guard.
- Go through the existing guard_arc(p) and guard_turn(p), and add the same kind of function for parry
  time, block cost and broken-guard stagger. The Defence skill improves the same numbers: apply the
  skill on top, but never above 150 degrees or 0.70 s.
- Wear: a blocked hit takes 1, a broken guard 3, a parry nothing. At 0 it breaks, and your bare guard
  is up at once.
- The plank shield also protects whoever is behind you: thrown things and arrows stop at the holder,
  if they come from inside the guard angle.
- If boars exist: a boar's charge into a raised plank shield does no damage, takes 10 off the shield
  and stuns the boar as a wall does. Without a plank shield a charge breaks guard, as planned.
- Look: a small shield on the arm while carried, held in front while guarding. The guard curve on
  the ground keeps its colours (yellow = parry, blue = block) and gets the real width.
- A plank shield on the back or arm must not hide the shirt colour.

TESTS
- Parry at 0.55 s works with the buckler, and not without. Parry at 0.35 s works without a shield,
  and not with the plank shield (it blocks instead).
- A quick hit from 60 degrees to the side is blocked only with the plank shield.
- With a spear selected, everything is as without a shield.
- Heavy breaks all three guards. Wear and breaking count right.

DONE WHEN
- check.py passes, an old save loads, and two test windows show the same thing.
- docs/combat.md and docs/art-list.md are up to date.
- The pull request says what is a guess and what is unfinished.
- Tell Biscu in under ten plain lines what to try, best with a friend. Then stop.
