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

PART 5 OF 5: BOLAS AND DUST SHELL

GOAL
Two thrown things that change a fight without hurting anyone. Both use Z and scripts/shots.gd.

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

BOLAS (by hand: 2 stone, 1 rope)
- Range 260, speed 360, width 20. No damage.
- Hits the legs: walking speed x0.35 for 3 s, no side step. The person can still strike, guard and
  use things. Guard does not stop it. The first part of a side step dodges it. Trees and walls do
  stop it.
- Afterwards nobody can tangle that person again for 10 s.
- Any leggings halve the time.
- It falls beside the target, and can be picked up again. 8 throws, then it breaks.
- Animals, if they exist: a tangled chicken lies still for 5 s and can be picked up with E, which
  gives what catching it gives. A charging boar slows to a third for 3 s. Monkeys drop what they
  hold.
- Thrown through a set rattle alarm, it sets it off.
- Look: cord around the legs, on every walking frame.

DUST SHELL (by hand: 1 shell, 1 charcoal)
- Range 260. Breaks where it lands or on what it hits. A dark cloud, radius 90, for 5 s, fading in
  the last second. Used up.
- Nobody outside sees people, names, health, chat bubbles, hits or held things inside it. The server
  must not send the exact position of someone hidden inside to people outside. Sending the cloud's
  centre instead is fine.
- From inside you see yourself and 40 units around you. Everyone is treated the same, friends too.
- Hits, arrows and thrown things still work in it.
- A boar loses its target when that target is inside. Parrots nearby fly up.
- At most 3 clouds at once on the island. A fourth removes the oldest.
- It goes dark, not white, so it stays easy on the eyes. No flashing.
- If friendly play's or night's own way of hiding people exists, use that code.

TESTS
- Tangle time with and without leggings, the 10 s of safety, dodge by side step, not by guard.
- Someone outside gets no exact position of a person in the cloud. They get it again when it ends.
- Throwing the last use of either leaves no item behind and doubles nothing.

DONE WHEN
- check.py passes, an old save loads, and two test windows show the same thing.
- docs/combat.md and docs/art-list.md are up to date.
- The pull request says what is a guess and what is unfinished.
- Tell Biscu in under ten plain lines what to try, best with a friend. Then stop.
