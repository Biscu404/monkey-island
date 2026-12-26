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

PART 2 OF 5: ARMOUR FOR HEAD, CHEST AND LEGS

GOAL
Wear something on head, chest and legs, see it on the survivor, and feel the choice between strong
and quick. Logic goes in scripts/worn.gd.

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

PLACES
- p.worn = {"head", "chest", "legs", "back"}, each one item or null. Worn things use no item slot.
- "back" is only for the leather bag from the animals plan. If the bag already exists, move it
  there. If not, leave the place ready and unused.
- If the leather vest or the hide cloak exists, both take the chest place, one at a time. If they
  come later, the animals chat will use your code, so keep it easy to add a line in tune.gd.
- If the mask from the general items plan exists, it takes the head place and blocks nothing: you
  hide your face or you wear a helmet.
- Head bands and the trophy band are looks, not armour. They keep working and show over a helmet.

PIECES (all at the table)
  shell_helmet     head   2 shell, 1 rope             blocks 8%   slows 2%  35
  wood_chest       chest  3 plank, 2 rope             blocks 20%  slows 7%  35
  wood_leggings    legs   2 plank, 1 rope             blocks 9%   slows 3%  35
  leather_cap      head   1 leather, 1 fibre          blocks 5%   slows 0   40
  leather_leggings legs   1 leather, 1 fibre          blocks 5%   slows 0   40
  light vest       chest  as in the animals plan      blocks 15%  slows 0   40
- Leather pieces only if the item "leather" exists. If not, leave them out and say so.
- The table menu has room for about five cards today and will need about ten or more. Make its list
  scroll or split it into groups, and check it at 1280x720 and 1920x1080.

HOW IT WORKS
- Blocks: add up the worn shares, never above 40%. Taken off after the back bonus. At least 1 damage
  per hit. It works against people, thrown things and animals. Not hunger, thirst or bleeding out.
- One function gives the total share for a survivor. A later rule against bullying will read it.
- Slows: walking speed only, multiplied in _move_mult. Not the side step, not swing times.
- Wear: each hit that does damage takes 1 off every worn piece, a heavy hit 2. A blocked, parried or
  dodged hit takes nothing. At 0 it breaks with one short message. Use _new_item's "uses" field, so
  the wear bar and later repairs just work.
- Put on: press the number of the selected piece again. 1 second, stopped by a hit. If something is
  worn there, they swap.
- Take off: click its box. It goes to a free slot, or to the ground if there is none. 1 second.
- Boxes: three small ones beside the item slots with picture and wear bar, plus the back when it is
  used. Empty ones are faint. Pointing at one shows the item card with blocks, slows and hits left.
  They must fit with 2 to 5 slots and with the "10 slots" test switch.
- Robbing someone knocked down or tied: carried things first, as now. Then worn things, 3 seconds
  each, chest, head, legs. The bag last, and its extra slot must be empty or dropped first.
- Death: everything worn drops with the rest.
- Asleep: it stays on, and nobody can take it.

EXTRA USES
- Shell helmet: held at water it fills with 2 drinks, like a shell but it does not crack. Water in
  it puts out a fire. It can't be worn while full. If falling big trees hurt people, a worn one
  halves that damage.
- Wood chest: goes on a campfire as fuel worth 3 branches, only when it is the selected item.
- Leggings, both kinds: a snare holds you half as long, and so do bolas later. Wood ones stop a
  crab's pinch.
- Noise: with any wood piece on, animals notice you from 300 instead of 220 when you walk normally.
  Creeping stays at 70. Skip this if animals don't exist yet, and say so.

HOW IT LOOKS
- Draw each piece over the existing survivor in art.gd as extra rows in the same 12 x 17 grid, for
  all four walking frames, both directions, asleep, knocked down and tied. Leave shirt colour
  visible at the collar and sleeves: it is how players recognise each other.
- _sprite_rows draws one rectangle per pixel. Measure 8 survivors in full wood. If drawing got
  clearly slower, bake each worn combination into one texture. Write both numbers in the PR.
- These are stand-ins. A separate art chat may redraw them.

TESTS
- Each piece alone, full wood 37%, a mix, and the 40% limit. Fists on full wood still do at least 1.
- Wear counts right for quick, heavy, blocked and parried hits. A piece that breaks stops working.
- Swap, take off with full hands, rob, die, disconnect: never lose or double an item.
- Speed is 12% lower in full wood, and the side step goes equally far.
- An old save loads with nothing worn.

DONE WHEN
- check.py passes, an old save loads, and two test windows show the same thing.
- docs/combat.md and docs/art-list.md are up to date.
- The pull request says what is a guess and what is unfinished.
- Tell Biscu in under ten plain lines what to try, best with a friend. Then stop.
