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

# Part 1 of 4: the sun board (know where you are)

Model: Sonnet 5.6, medium effort. Status: waiting for Biscu's OK.

Build one small feature in Monkey Island (repo Biscu404/monkey-island, Godot 4.8). Read `docs/working-rules.md` first. Work on a new branch from the newest joined playtest version (draft PR 60, `claude/project-thread-ml5gy4`, or whatever newer joined version exists by then). Open a draft PR; do not merge.

**Goal.** Two survivors can agree on a place and meet there. A cheap wooden tool reads your position from the sky as two numbers, like latitude and longitude. It says where you are, never what is there, so landmarks and hand-drawn maps stay worth having.

## The numbers
1. Zero is the middle of the Central Lake: plan units 11195, 7364 (times `MAP_SCALE`). On the small test island, zero is its middle.
2. One step is 1,000 world units, about 6 seconds of walking. Round to the nearest step. Put both in `tune.gd` (`SUN_ZERO`, `SUN_STEP`).
3. Always words and numbers, south or north first: "South 14   West 27". Up on the screen is north. The whole island runs from North 40 to South 32 and West 40 to East 50, so there are never more than two digits.

## The tool
4. New item `sun_board`, label "Sun board", card text "Shows where you are, under open sky." Picture: `sun_board.png` in the project files' `landmarks-plan/art/`.
5. Recipe: 1 branch + 1 fibre, on the ground, 1 action point, in the Tools group of the wheel. It follows the normal rule: it appears once you have held a branch or fibre. Don't add it to `STARTERS`.
6. Use it the way food is eaten: select it and press its slot number again. The held prompt says "Look at the sky". It takes 2 seconds standing still, costs no action points, and moving or being hit cancels it. Others see the survivor hold the board up; they don't see the numbers.
7. The answer stands on a small wooden sign beside your survivor for 8 seconds, on your screen only (`Hud.draw_sign`, as in the picture `landmarks-plan/sun-board.png`).
8. The board remembers its last reading. While it is selected, the held prompt also shows "Last look: South 14, West 27". It does not update as you walk. The reading is saved with the item and travels with it when it is given, dropped or stolen.
9. Under a leaf roof (`map.decor.under_canopy`) it refuses at once: "You can't see the sky here." At night it works the same, by the stars.
10. It never wears out and takes a normal slot. That slot is its price.

## Leave alone
No position on the HUD, no compass, no arrow, no marks on the map, no names or dots of other players. The host's zoom-out map stays as it is. The place name at the top of the screen stays in this part.

## Tests to add
- Known spots give known numbers: Crash Beach start (12270.4, 14828.1) is South 30, East 4; West Bay (4430, 10860) is South 14, West 27.
- Under leaves: refused, nothing stored. Moving during the 2 seconds: cancelled.
- The last reading survives save and load, giving and dropping.
- A new survivor doesn't see the recipe until they have held a branch or fibre.

## Rules
- `python tools/check.py` must show PASS before you say it is done. Don't wrap it in an outer timeout.
- Only ever update `D:\Monkey Island\build\MonkeyIsland.exe`. Never a new name or a second exe. **Ask Biscu before replacing it**: he may be playing.
- Open test windows with `--screen 0` or without a window; his main monitor is screen 1.
- No bot runs, no server update and no change to the public download unless Biscu asks. This part raises `PROTOCOL`: tell Biscu that nobody can join his online server with the new exe until the server is updated too.
- Biscu has a base in his sector 1 save: test on a copy, never on the real one.
- Colours and drawing style: `docs/art-direction.md`. 1 art pixel = 2 world units.
- Update `docs/decisions.md` and `docs/materials-and-recipes.md`.
- Finish with the list of things to test below, corrected to what was really built.

## Things to test (for Biscu)
1. Pick up a branch, a vine and a leaf. Make fibre, then the sun board. How long did it take from the start?
2. Stand in the open and press the board's slot number again. Two numbers appear beside you.
3. Walk straight up the screen for 6 seconds and look again: South is one lower.
4. Try it under big trees: it refuses.
5. With a friend in different places: agree on two numbers and meet there. How long did it take, and did you see each other at once?
6. Is it annoying that the board takes a slot, or a fair price?
