HISTORY, 25 December 2026: BUILT. Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PART 1 OF 5: FLINT KNIFE, FLINT SPEAR AND THROWING

GOAL
Two weapons that feel different from the axe, and throwing whatever you hold.
Throwing and everything that flies: scripts/shots.gd (parts 4 and 5 use it too).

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

FLINT KNIFE (by hand: 1 flint, 1 fibre)
- reach 40, arc 90, wind 0.22, recover 0.28, quick 4-6, heavy 9-13, 8 stamina a strike.
- A hit from behind does x2 instead of BACK_MULT x1.5. Give WEAPONS optional "back" and "cost"
  fields. The heavy is charged like every other heavy.
- Selected, it halves the time to pick vine, palm leaf and dry grass, to cut someone loose, and to
  cut up a boar if boars exist. 40 such jobs, then it breaks. A throw counts as one.
- It must not lock anyone in place: hits push the target out of its reach. Test this against
  someone swinging a flint axe, also with their back to a wall. If it locks, tell Biscu.

FLINT SPEAR (by hand: 2 branch, 1 flint, 1 fibre)
- reach 88, arc 35, wind 0.50, recover 0.50, quick 7-10, heavy 13-18. No charge move, no bracing.
- Spear fishing: selected at a fishing spot, E fishes without a rod. Same time, 35% chance instead
  of FISH_CHANCE, one use per catch attempt. Rod bonuses don't apply. Same food stock and XP.
- 25 uses, for throws and fishing.
- If the tusk spear exists, it follows the same rules, thrown too: quick 9-12, heavy 17-23, thrown
  15-19, no fishing. If it does not exist yet, leave it alone.

THROWING (everyone, no skill)
- Hold Z: a thin line shows where it goes, up to 260 units, only on your own screen. Let go: it
  flies toward the mouse and lands there or at full range. Right click while holding Z calls it off.
  If Z is taken, pick a free key near WASD and say which.
- If the skills chat already built throwing, extend that. Never have two versions.
- The throw: 0.35 s visible wind-up, 0.5 s recover, 10 stamina, speed 420. It throws the selected
  slot. Not while tied, down, guarding or stepping.
- Damage: spear 12-16, knife 8-11, stone 5-7, branch 4-6, any axe half its quick damage. Anything
  not in WEAPONS does none and lands softly.
- It hits the first awake, standing person within 14 units of its path, never the thrower. It goes
  through _land as a quick hit with two changes: a parry does not stagger the thrower, and the push
  is a third. Guard angle, back hits and the first part of a side step work as usual, measured from
  the direction of flight. In _down, the thrower counts as the one who did it.
- Trees, rocks and walls stop it. It flies over water. An item that would end in water washes up on
  the nearest walkable ground. It always ends as one ordinary item on the ground, keeping its uses
  and age. Nothing may vanish or double, also when the thrower leaves in mid-flight.
- A thrown shell of water puts out the campfire or burning build it lands on, and is used up. A
  burning torch lies there and keeps its remaining time. It does not set builds on fire.
- Send a flight once as start, direction, speed, kind and start time, and let clients draw it. Don't
  send positions 20 times a second.

TESTS
- A spear hits what stands ahead at 80 and misses someone 45 degrees to the side at 80.
- Knife quick hit from behind does 8-12.
- Throw: hits, is blocked, is parried without staggering the thrower, is dodged, is stopped by a
  wall, lands on shore, never doubles or loses the item.
- Spear fishing takes from the same fish stock.

DONE WHEN
- check.py passes, an old save loads, and two test windows show the same thing.
- docs/combat.md and docs/art-list.md are up to date.
- The pull request says what is a guess and what is unfinished.
- Tell Biscu in under ten plain lines what to try, best with a friend. Then stop.
