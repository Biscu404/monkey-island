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

PART 4 OF 5: BOW AND ARROWS

GOAL
A bow that is fun to use and fair to be shot at. This is the riskiest part, so keep it easy to
switch off: one dial in tune.gd hides the bow and the arrows from the wheel and the table.
It needs the item "feather" (animals, part 1). If that does not exist, stop and say so.
Use the flights in scripts/shots.gd from part 1.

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

ITEMS
- hunting_bow, "Bow" (table: 1 branch, 1 rope). 60 shots. Don't mix it up with fire_bow, the fire
  starter: give it a clearly different picture and card.
- arrows (by hand: 1 branch, 1 flint, 1 feather of any colour). One blueprint gives one bundle of 4,
  which is one item with a count.
- The bow itself holds up to 6 arrows, with a number on its picture. Picking up arrows with a bow in
  any slot fills the bow first. A bundle in a slot fills it too: select the bundle and press its
  number again. Leftovers stay in the bundle. Bundles never hold more than 4.

SHOOTING
- Bow selected: hold strike to draw, let go to shoot. Below 0.4 s nothing happens. From 0.4 to 0.9 s
  damage and range grow from half to full. Full: 12-16 damage, range 340, speed 520. You can hold it
  for 3 s, then the draw is let down.
- Drawing: walking speed x0.4. Guard or side step calls it off. Getting hit does too.
- 12 stamina a shot, 0.5 s recover. After selecting the bow, 0.4 s before you can draw.
- While drawing, everyone sees the bow bent and a short line in the aim direction. The full path is
  shown to the shooter only.
- With no arrows, or up close, it is a weak club: the damage and reach of fists.
- An arrow counts as a quick hit through _land, with a parry that does not stagger the shooter, a
  push of 6, and it does NOT interrupt a swing or stagger anyone. It does interrupt eating,
  gathering and the like, as every hit does.
- Trees, rocks, walls and a raised plank shield stop it. It flies over water.
- 340 is chosen so that a shooter is always on the victim's screen at the normal view. If the normal
  view changed, lower the range to match.
- After it lands, 1 in 4 breaks. The others lie on the ground, also at the feet of whoever was hit.
  Arrows in water are lost. Loose arrows vanish after 1 game day.
- An arrow through a set rattle alarm sets it off. One that lands on a snare springs it.
- Birds: one hit kills a chicken. Hit parrots fly off, as planned.

FAIR OVER THE INTERNET
- The server uses its own positions. No rewinding time for the shooter.
- Test with two windows and 100 ms of added delay. A walking target at full range should often be
  missed, and at 120 units mostly be hit. Write what you saw in the PR.

TESTS
- Damage and range at 0.3, 0.4, 0.65 and 0.9 s.
- Someone who walks straight at an archer from 340 away arrives before being knocked down, in at
  least 9 of 10 runs with the test survivors, without armour.
- An arrow does not stop a swing. Guard, parry and side step work against it.
- Arrow counts are right after shooting, breaking, picking up, filling, dying and robbing.

DONE WHEN
- check.py passes, an old save loads, and two test windows show the same thing.
- docs/combat.md and docs/art-list.md are up to date.
- The pull request says what is a guess and what is unfinished.
- Tell Biscu in under ten plain lines what to try, best with a friend. Then stop.
