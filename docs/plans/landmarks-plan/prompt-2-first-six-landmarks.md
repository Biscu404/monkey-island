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

# Part 2 of 4: the first six landmarks

Model: Sonnet 5.6, medium effort. Status: waiting for Biscu's OK. Build after part 1.

Add six big landmarks to sector 1 in Monkey Island (repo Biscu404/monkey-island, Godot 4.8). Read `docs/working-rules.md` first. Work on a new branch from the newest joined playtest version (draft PR 60, `claude/project-thread-ml5gy4`, or whatever newer joined version exists by then). Open a draft PR; do not merge.

**Goal.** From every start point a survivor meets something strange within half a minute, so they can tell others where they are and have something worth drawing on the map.

Pictures: project files `landmarks-plan/art/` (drawn for this plan by `landmarks-plan/draw_landmarks.py`, 1 pixel = 2 world units; use them as they are). Map: `landmarks-plan/sector1-landmarks-map.png`. If you can't reach the project files, stop and say so; don't draw replacements.

## The six
| Picture | Position (plan units) | Clue pieces | What blocks |
|---|---|---|---|
| `stone_heads.png` | 5950, 10350 | c_chip | the front of all three heads |
| `giant_hand.png` | 3750, 11550 | c_finger | palm and thumb |
| `shoe_tree.png` | 11650, 12700 | c_shoe | the trunk only |
| `straw_man.png` | 8150, 14150 | c_ribbon | the pole |
| `sun_stones.png` | 9650, 10650 | c_marker | each stone by itself; you walk between them |
| `standing_boat.png` | 5150, 13150 | c_plank | the hull |

1. They work like the three landmarks there today: kinds in `objects.gd` (look `landmark`, `sector_only`), positions in `SECTOR_LANDMARKS` in `tune.gd`, pictures in `LANDMARK_ART` and `LANDMARK_FOOT` in `art.gd`.
2. Keep giant trees 260 units away (`clear`), so leaves don't cover them. If a position is on water, under leaves or on top of something usable in the version you build on, move it to the nearest free spot, at most 600 units away, and list what you moved. If the forest patches (project files `forest-plan/forest-patches.json`) are already in, put `stone_heads` at 5950, 10950 and `sun_stones` at 9300, 10880 from the start: their places in the table lie inside a patch.
3. **Blocking:** today a landmark can only block one circle (`_in_lone_tree`). Let a kind have several circles, `blocks: [[x, y, radius], ...]`, and set them by the last column above. Never trap anyone: someone already inside a circle can walk out, as with trunks.
4. A survivor standing behind one must stay findable: fade the picture to 45% for that player, as the lone tree does, for `giant_hand`, `shoe_tree` and `standing_boat`.
5. **Clue pieces.** The camera shows only 5 seconds of walking, so a big landmark is easy to miss. Around each of these six, and around the whale bones, lone tree, old camp and the three plane parts, lay 10 small pieces between 350 and 1,300 units out, spread evenly round it and closer together near it. Use the clue pictures named above; for the six older ones use pieces that already exist (shells and driftwood, flowers, scraps and leaf litter, plane scraps). They grow from the island's data like other scenery: nothing stored, nothing sent, nothing blocks, and they never lie on something usable. Draw `c_shoe.png` at half its size.
6. The Sun stones show their own position: E at them opens a sign "South 13   West 6", worked out with the sun board's function. That explains the numbers to anyone without a board.
7. The place name at the top of the screen ("Big Berry Meadow") shows only in admin mode from now on. Players name places themselves.
8. No text, marker or sound names a landmark in the game.

## Leave alone
Easter eggs (another thread plans them), food, water and material spots, start points, the big and small islands, the trees themselves.

## Tests to add
- Every landmark stands on walkable ground, at least 260 units from any giant trunk and clear of every spot with a use.
- From each start point there is at least one big landmark within 5,500 units.
- You can walk all the way round each one, and between the Sun stones.
- An old sector 1 save loads. List any of Biscu's builds that a landmark or its blocking now touches, and move the landmark, not his build.
- `tests/bench_perf.gd` shows no slower frames than before.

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
1. Start at each start point (J as admin) and walk in any direction. How long until you see something strange?
2. Find a clue piece, such as a shoe or a ribbon, and look for what it belongs to without help.
3. Describe a spot to a friend using only landmarks. Do they find you?
4. Draw three landmarks on your map (M). Can someone else read it?
5. Walk into and behind each one: does it block where it should, and can you still see yourself?
6. Which one feels out of place, and which one do you like most?
