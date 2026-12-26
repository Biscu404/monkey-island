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

# Part 3 of 4: six more landmarks and twelve oddities

Model: Sonnet 5.6, low effort. Status: waiting for Biscu's OK. Build after Biscu has played part 2.

Fill the gaps in sector 1 of Monkey Island (repo Biscu404/monkey-island, Godot 4.8). Read `docs/working-rules.md` first. Work on a new branch from the newest joined playtest version (draft PR 60, `claude/project-thread-ml5gy4`, or whatever newer joined version exists by then). Open a draft PR; do not merge.

**Goal.** Walking anywhere in sector 1, you meet a landmark, a clue or an oddity about once a minute, and no two look alike.

Pictures: project files `landmarks-plan/art/` (drawn for this plan by `landmarks-plan/draw_landmarks.py`, 1 pixel = 2 world units; use them as they are). Map: `landmarks-plan/sector1-landmarks-map.png`. If you can't reach the project files, stop and say so; don't draw replacements.

## Six more big ones
| Picture | Position (plan units) | Clue pieces | What blocks |
|---|---|---|---|
| `lonely_door.png` | 9900, 13550 | c_step, c_plank | frame and door, one thin line |
| `split_egg.png` | 11150, 10400 | c_step, c_chip | both halves; the gap is closed by the tree |
| `red_pool.png` | 7350, 9350 | c_redbush | the whole pool |
| `mushroom_ring.png` | 8750, 13050 | c_shroom | only the four tallest stems, so you can step inside |
| `shark_jaw.png` | 6350, 14850 | c_tooth | the two feet; you walk through |
| `stone_arch.png` | 12450, 11500 | c_chip | the two feet; you walk through |

1. Build them exactly like part 2: tree distance, blocking, and 10 clue pieces each. Fade for the player behind: `split_egg` and `stone_arch`.
2. The red pool can't be drunk from or fished in. If the lake and sea work has added swimming or fishing in any water, leave this pool out of it.
3. The mushrooms can't be picked.

## Twelve oddities, each of them only once
| Picture | Position (plan units) |
|---|---|
| `cairn.png` | 6650, 11300 |
| `propeller.png` | 10550, 13250 |
| `lone_seat.png` | 9900, 14900 |
| `umbrella.png` | 2500, 11700 |
| `hand_rock.png` | 8850, 9900 |
| `anchor.png` | 5150, 10250 |
| `stone_foot.png` | 4900, 12000 |
| `skull_pole.png` | 6250, 13700 |
| `eye_rock.png` | 9000, 11900 |
| `bathtub.png` | 12150, 13700 |
| `ladder.png` | 6500, 12200 |
| `bottle_stick.png` | 12050, 9500 |

4. Small things without clue pieces. They block a small circle at their foot, except `bottle_stick` and `skull_pole`, which don't block. Trees stay 90 units away.
5. The same moving rule as in part 2 if a position is no longer free. If the forest patches are in, put `cairn` at 6950, 11450.

## Leave alone
The same list as part 2.

## Tests to add
- The part 2 tests cover all twelve landmarks. Every oddity exists exactly once and stands on walkable ground.
- Straight walks across the sector meet something new every 75 seconds or less on average, at the current walking speed. `landmarks-plan/measure_landmarks.py` shows how this was measured (58 seconds in the plan).

## Rules
- `python tools/check.py` must show PASS before you say it is done. Don't wrap it in an outer timeout.
- Only ever update `D:\Monkey Island\build\MonkeyIsland.exe`. Never a new name or a second exe. **Ask Biscu before replacing it**: he may be playing.
- Open test windows with `--screen 0` or without a window; his main monitor is screen 1.
- No bot runs, no server update and no change to the public download unless Biscu asks. This part raises `PROTOCOL`: tell Biscu that nobody can join his online server with the new exe until the server is updated too.
- Biscu has a base in his sector 1 save: test on a copy, never on the real one.
- Colours and drawing style: `docs/art-direction.md`. 1 art pixel = 2 world units.
- Update `docs/decisions.md` and `docs/islands.md`.
- Finish with the list of things to test below, corrected to what was really built.

## Things to test (for Biscu)
1. Walk from West Bay to Crash Beach. Count what you see. Is it too much, too little or right?
2. Walk through the stone arch and the shark jaw, and step inside the mushroom ring.
3. Try to drink from the red pool: nothing happens.
4. Is any stretch still boring? Tell the thread the sun board numbers of that place.
5. Does the island still feel like one place, or like a theme park?
